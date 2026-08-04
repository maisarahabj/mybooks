#!/usr/bin/env python3
"""
Download only the unresolved MyBooks cover images.

The input report is expected to contain:
    book_id, isbn, title, target_asset_path, status, error

Only rows whose status is "missing" or "error" are processed.
Existing files are always skipped.

Exact-ISBN source order:
1. Kinokuniya Malaysia product page for the exact ISBN.
2. Google Books Volumes API, accepted only if metadata contains the exact ISBN.
3. Internet Archive advanced search using the exact ISBN.

The script does not perform a broad image-search crawl. It uses the exact ISBN
and converts successful images to the filename already specified in
target_asset_path.
"""

from __future__ import annotations

import argparse
import csv
import email.utils
import html
import io
import json
import os
import random
import re
import ssl
import time
import urllib.error
import urllib.parse
import urllib.request
from html.parser import HTMLParser
from pathlib import Path
from typing import Iterable, Optional, Tuple

try:
    import certifi
    from PIL import Image
except ImportError as exc:
    raise SystemExit(
        "Install the required packages first:\n"
        "python3 -m pip install --upgrade pillow certifi"
    ) from exc


USER_AGENT = (
    "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) "
    "AppleWebKit/537.36 (KHTML, like Gecko) "
    "Chrome/126.0 Safari/537.36 "
    "MyBooks-University-MVP/1.0"
)
TIMEOUT_SECONDS = 35
MAX_RETRIES = 4
RETRYABLE_HTTP_CODES = {429, 500, 502, 503, 504}
SSL_CONTEXT = ssl.create_default_context(cafile=certifi.where())

# Conservative pacing by remote host.
HOST_INTERVALS = {
    "malaysia.kinokuniya.com": 8.0,
    "www.googleapis.com": 12.0,
    "books.google.com": 5.0,
    "books.googleusercontent.com": 5.0,
    "archive.org": 8.0,
}
DEFAULT_INTERVAL_SECONDS = 5.0
LAST_REQUEST_AT: dict[str, float] = {}

REJECT_URL_WORDS = {
    "logo",
    "spinner",
    "loading",
    "noimage",
    "no_image",
    "placeholder",
    "default-cover",
    "favicon",
    "icon",
}


def normalise_isbn(value: str) -> str:
    return "".join(
        character
        for character in str(value)
        if character.isdigit() or character.upper() == "X"
    ).upper()


def wait_for_host(url: str) -> None:
    hostname = urllib.parse.urlparse(url).hostname or ""
    interval = HOST_INTERVALS.get(hostname, DEFAULT_INTERVAL_SECONDS)
    previous = LAST_REQUEST_AT.get(hostname, 0.0)
    elapsed = time.monotonic() - previous
    remaining = interval - elapsed

    if remaining > 0:
        time.sleep(remaining)

    LAST_REQUEST_AT[hostname] = time.monotonic()


def retry_after_seconds(error: urllib.error.HTTPError) -> Optional[float]:
    value = error.headers.get("Retry-After")
    if not value:
        return None

    value = value.strip()
    if value.isdigit():
        return max(float(value), 0.0)

    try:
        retry_date = email.utils.parsedate_to_datetime(value)
        return max(retry_date.timestamp() - time.time(), 0.0)
    except (TypeError, ValueError, OverflowError):
        return None


def fetch_bytes(
    url: str,
    *,
    accept: str = "*/*",
    referer: Optional[str] = None,
    allow_not_found: bool = False,
) -> Optional[Tuple[bytes, str, str]]:
    headers = {
        "User-Agent": USER_AGENT,
        "Accept": accept,
        "Accept-Language": "en-MY,en;q=0.9",
    }
    if referer:
        headers["Referer"] = referer

    request = urllib.request.Request(url, headers=headers)

    for attempt in range(MAX_RETRIES + 1):
        wait_for_host(url)

        try:
            with urllib.request.urlopen(
                request,
                timeout=TIMEOUT_SECONDS,
                context=SSL_CONTEXT,
            ) as response:
                return (
                    response.read(),
                    response.headers.get_content_type(),
                    response.geturl(),
                )

        except urllib.error.HTTPError as error:
            if error.code == 404 and allow_not_found:
                return None

            if error.code not in RETRYABLE_HTTP_CODES or attempt >= MAX_RETRIES:
                raise

            supplied_delay = retry_after_seconds(error)
            backoff = min(
                60.0 * (attempt + 1) + random.uniform(0.0, 5.0),
                300.0,
            )
            delay = supplied_delay if supplied_delay is not None else backoff

            print(
                f"    HTTP {error.code}; waiting {delay:.0f} seconds "
                f"before retry {attempt + 1}/{MAX_RETRIES}"
            )
            time.sleep(delay)

        except (urllib.error.URLError, TimeoutError) as error:
            if attempt >= MAX_RETRIES:
                raise

            delay = min(
                20.0 * (attempt + 1) + random.uniform(0.0, 4.0),
                120.0,
            )
            print(
                f"    temporary network error; waiting {delay:.0f} seconds "
                f"before retry {attempt + 1}/{MAX_RETRIES}: {error}"
            )
            time.sleep(delay)

    return None


class ProductImageParser(HTMLParser):
    def __init__(self) -> None:
        super().__init__()
        self.meta_images: list[str] = []
        self.img_candidates: list[str] = []
        self._in_json_ld = False
        self._json_chunks: list[str] = []
        self.json_ld_chunks: list[str] = []

    def handle_starttag(
        self,
        tag: str,
        attrs: list[tuple[str, Optional[str]]],
    ) -> None:
        values = {key.lower(): value or "" for key, value in attrs}
        lower_tag = tag.lower()

        if lower_tag == "meta":
            key = (
                values.get("property", "")
                or values.get("name", "")
                or values.get("itemprop", "")
            ).lower()
            content = values.get("content", "")
            if key in {
                "og:image",
                "og:image:url",
                "twitter:image",
                "twitter:image:src",
                "image",
            } and content:
                self.meta_images.append(content)

        elif lower_tag == "img":
            src = (
                values.get("data-zoom-image", "")
                or values.get("data-large-image", "")
                or values.get("data-src", "")
                or values.get("src", "")
            )
            descriptor = " ".join(
                [
                    values.get("id", ""),
                    values.get("class", ""),
                    values.get("alt", ""),
                    values.get("title", ""),
                ]
            ).lower()

            if src and any(
                word in descriptor
                for word in ("book", "cover", "product", "item", "main")
            ):
                self.img_candidates.append(src)

        elif lower_tag == "script":
            if values.get("type", "").lower() == "application/ld+json":
                self._in_json_ld = True
                self._json_chunks = []

    def handle_data(self, data: str) -> None:
        if self._in_json_ld:
            self._json_chunks.append(data)

    def handle_endtag(self, tag: str) -> None:
        if tag.lower() == "script" and self._in_json_ld:
            self._in_json_ld = False
            self.json_ld_chunks.append("".join(self._json_chunks))
            self._json_chunks = []


def find_json_images(value: object) -> Iterable[str]:
    if isinstance(value, dict):
        for key, item in value.items():
            if key.lower() == "image":
                if isinstance(item, str):
                    yield item
                elif isinstance(item, list):
                    for child in item:
                        if isinstance(child, str):
                            yield child
                        elif isinstance(child, dict):
                            yield from find_json_images(child)
                elif isinstance(item, dict):
                    yield from find_json_images(item)
            else:
                yield from find_json_images(item)

    elif isinstance(value, list):
        for item in value:
            yield from find_json_images(item)


def unique_urls(
    values: Iterable[str],
    *,
    base_url: str,
) -> list[str]:
    results: list[str] = []
    seen: set[str] = set()

    for value in values:
        if not value:
            continue

        value = html.unescape(value.strip())
        absolute = urllib.parse.urljoin(base_url, value)
        lowered = absolute.lower()

        if not absolute.startswith(("http://", "https://")):
            continue
        if any(word in lowered for word in REJECT_URL_WORDS):
            continue
        if absolute in seen:
            continue

        seen.add(absolute)
        results.append(absolute)

    return results


def image_is_plausible(image_bytes: bytes) -> bool:
    if len(image_bytes) < 3000:
        return False

    try:
        with Image.open(io.BytesIO(image_bytes)) as image:
            width, height = image.size
            if width < 100 or height < 140:
                return False

            ratio = height / max(width, 1)
            return ratio >= 1.05
    except Exception:
        return False


def save_png(image_bytes: bytes, destination: Path) -> None:
    destination.parent.mkdir(parents=True, exist_ok=True)

    with Image.open(io.BytesIO(image_bytes)) as image:
        image.load()

        if image.mode not in ("RGB", "RGBA"):
            image = image.convert("RGB")

        image.save(
            destination,
            format="PNG",
            optimize=True,
        )


def try_image_candidates(
    candidates: Iterable[str],
    *,
    referer: Optional[str] = None,
) -> Optional[Tuple[bytes, str]]:
    for image_url in candidates:
        try:
            response = fetch_bytes(
                image_url,
                accept="image/*,*/*;q=0.8",
                referer=referer,
                allow_not_found=True,
            )
        except Exception:
            continue

        if response is None:
            continue

        image_bytes, content_type, final_url = response
        if not content_type.startswith("image/"):
            continue
        if not image_is_plausible(image_bytes):
            continue

        return image_bytes, final_url

    return None


def kinokuniya_cover(isbn: str) -> Optional[Tuple[bytes, str]]:
    page_url = f"https://malaysia.kinokuniya.com/bw/{isbn}"
    response = fetch_bytes(
        page_url,
        accept="text/html,application/xhtml+xml,*/*;q=0.8",
        allow_not_found=True,
    )
    if response is None:
        return None

    page_bytes, content_type, final_page_url = response
    if "html" not in content_type:
        return None

    html_text = page_bytes.decode("utf-8", errors="replace")
    parser = ProductImageParser()
    parser.feed(html_text)

    json_images: list[str] = []
    for chunk in parser.json_ld_chunks:
        try:
            payload = json.loads(chunk)
            json_images.extend(find_json_images(payload))
        except json.JSONDecodeError:
            # Some pages contain malformed JSON-LD. Extract simple image keys.
            json_images.extend(
                re.findall(
                    r'"image"\s*:\s*"([^"]+)"',
                    chunk,
                    flags=re.IGNORECASE,
                )
            )

    candidates = unique_urls(
        [
            *parser.meta_images,
            *json_images,
            *parser.img_candidates,
        ],
        base_url=final_page_url,
    )

    return try_image_candidates(
        candidates,
        referer=final_page_url,
    )


def google_books_cover(
    isbn: str,
) -> Optional[Tuple[bytes, str]]:
    query = urllib.parse.urlencode(
        {
            "q": f"isbn:{isbn}",
            "maxResults": 10,
            "printType": "books",
        }
    )
    api_url = f"https://www.googleapis.com/books/v1/volumes?{query}"

    api_key = os.environ.get("GOOGLE_BOOKS_API_KEY", "").strip()
    if api_key:
        api_url += "&key=" + urllib.parse.quote(api_key)

    response = fetch_bytes(
        api_url,
        accept="application/json,*/*;q=0.8",
    )
    if response is None:
        return None

    data, _, _ = response
    payload = json.loads(data.decode("utf-8"))
    exact_isbn = normalise_isbn(isbn)

    for item in payload.get("items", []):
        volume_info = item.get("volumeInfo", {})
        identifiers = {
            normalise_isbn(identifier.get("identifier", ""))
            for identifier in volume_info.get("industryIdentifiers", [])
        }
        if exact_isbn not in identifiers:
            continue

        links = volume_info.get("imageLinks", {})
        candidates = [
            links.get("extraLarge", ""),
            links.get("large", ""),
            links.get("medium", ""),
            links.get("thumbnail", ""),
            links.get("smallThumbnail", ""),
        ]
        candidates = [
            candidate.replace("http://", "https://").replace("&edge=curl", "")
            for candidate in candidates
            if candidate
        ]

        result = try_image_candidates(candidates)
        if result is not None:
            return result

        volume_id = item.get("id")
        if volume_id:
            direct_candidates = [
                (
                    "https://books.google.com/books/content?"
                    + urllib.parse.urlencode(
                        {
                            "id": volume_id,
                            "printsec": "frontcover",
                            "img": "1",
                            "zoom": zoom,
                            "source": "gbs_api",
                        }
                    )
                )
                for zoom in ("3", "2", "1")
            ]
            result = try_image_candidates(direct_candidates)
            if result is not None:
                return result

    return None


def internet_archive_cover(
    isbn: str,
) -> Optional[Tuple[bytes, str]]:
    query = urllib.parse.urlencode(
        {
            "q": f'isbn:"{isbn}"',
            "fl[]": ["identifier", "title"],
            "rows": 10,
            "page": 1,
            "output": "json",
        },
        doseq=True,
    )
    search_url = f"https://archive.org/advancedsearch.php?{query}"

    response = fetch_bytes(
        search_url,
        accept="application/json,*/*;q=0.8",
    )
    if response is None:
        return None

    data, _, _ = response
    payload = json.loads(data.decode("utf-8"))

    candidates = []
    for document in payload.get("response", {}).get("docs", []):
        identifier = document.get("identifier")
        if identifier:
            candidates.append(
                "https://archive.org/services/img/"
                + urllib.parse.quote(str(identifier), safe="")
            )

    return try_image_candidates(candidates)


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument(
        "--project-root",
        type=Path,
        default=Path.cwd(),
        help="Root directory of mybooks_app. Defaults to the current directory.",
    )
    parser.add_argument(
        "--report",
        type=Path,
        default=Path(__file__).with_name("openlibrary_cover_report.csv"),
        help="Path to openlibrary_cover_report.csv.",
    )
    parser.add_argument(
        "--overwrite",
        action="store_true",
        help="Redownload a target file even if it already exists.",
    )
    args = parser.parse_args()

    project_root = args.project_root.expanduser().resolve()
    report_path = args.report.expanduser().resolve()
    output_report_path = report_path.with_name(
        "missing_cover_multisource_report.csv"
    )

    if not report_path.exists():
        raise SystemExit(f"Missing report file: {report_path}")

    with report_path.open(newline="", encoding="utf-8") as file:
        all_rows = list(csv.DictReader(file))

    unresolved_rows = [
        row
        for row in all_rows
        if row.get("status", "").strip().lower() in {"missing", "error"}
    ]

    print(
        f"Loaded {len(all_rows)} records. "
        f"Processing {len(unresolved_rows)} unresolved covers only."
    )

    result_rows = []

    for index, row in enumerate(unresolved_rows, start=1):
        isbn = normalise_isbn(row.get("isbn", ""))
        title = row.get("title", "").strip()
        destination = project_root / row["target_asset_path"]

        print(
            f"\n[{index:02d}/{len(unresolved_rows):02d}] "
            f"{isbn} — {title}"
        )

        if destination.exists() and not args.overwrite:
            print("  skipped: target file already exists")
            result_rows.append({
                **row,
                "final_status": "existing",
                "source": "",
                "source_url": "",
                "provider_errors": "",
            })
            continue

        final_status = "missing"
        source_name = ""
        source_url = ""
        provider_errors: list[str] = []

        providers = [
            ("kinokuniya", lambda: kinokuniya_cover(isbn)),
            ("google_books", lambda: google_books_cover(isbn)),
            ("internet_archive", lambda: internet_archive_cover(isbn)),
        ]

        for provider_name, provider in providers:
            print(f"  checking {provider_name.replace('_', ' ')}...")

            try:
                result = provider()
            except Exception as error:
                message = f"{provider_name}: {type(error).__name__}: {error}"
                provider_errors.append(message)
                print(f"    provider error: {message}")
                continue

            if result is None:
                print("    no exact-ISBN cover found")
                continue

            image_bytes, source_url = result
            save_png(image_bytes, destination)
            source_name = provider_name
            final_status = "downloaded"
            print(f"    saved: {destination}")
            break

        if final_status == "missing":
            print("  unresolved after all exact-ISBN sources")

        result_rows.append({
            **row,
            "final_status": final_status,
            "source": source_name,
            "source_url": source_url,
            "provider_errors": " | ".join(provider_errors),
        })

    if result_rows:
        fieldnames = list(result_rows[0].keys())
        with output_report_path.open(
            "w",
            newline="",
            encoding="utf-8",
        ) as file:
            writer = csv.DictWriter(file, fieldnames=fieldnames)
            writer.writeheader()
            writer.writerows(result_rows)

    downloaded = sum(
        row["final_status"] == "downloaded"
        for row in result_rows
    )
    existing = sum(
        row["final_status"] == "existing"
        for row in result_rows
    )
    missing = sum(
        row["final_status"] == "missing"
        for row in result_rows
    )

    print("\nCompleted")
    print(f"Downloaded: {downloaded}")
    print(f"Existing:   {existing}")
    print(f"Unresolved: {missing}")
    print(f"Report:     {output_report_path}")

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
