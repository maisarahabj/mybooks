#!/usr/bin/env python3
from __future__ import annotations

import argparse
import csv
import io
import random
import ssl
import time
import urllib.error
import urllib.request
from pathlib import Path

try:
    import certifi
    from PIL import Image
except ImportError as exc:
    raise SystemExit(
        "Install dependencies first:\n"
        "python3 -m pip install --upgrade pillow certifi"
    ) from exc

USER_AGENT = "MyBooks-University-MVP/1.0 (educational coursework)"
TIMEOUT_SECONDS = 30
MIN_INTERVAL_SECONDS = 6.0
MAX_RETRIES = 4
SSL_CONTEXT = ssl.create_default_context(cafile=certifi.where())

_last_request_at = 0.0


def wait_for_slot() -> None:
    global _last_request_at
    elapsed = time.monotonic() - _last_request_at
    remaining = MIN_INTERVAL_SECONDS - elapsed
    if remaining > 0:
        time.sleep(remaining)
    _last_request_at = time.monotonic()


def fetch(url: str):
    request = urllib.request.Request(
        url,
        headers={"User-Agent": USER_AGENT, "Accept": "image/*"},
    )

    for attempt in range(MAX_RETRIES + 1):
        wait_for_slot()

        try:
            with urllib.request.urlopen(
                request,
                timeout=TIMEOUT_SECONDS,
                context=SSL_CONTEXT,
            ) as response:
                data = response.read()
                content_type = response.headers.get_content_type()
                return data, content_type

        except urllib.error.HTTPError as error:
            if error.code == 404:
                return None

            if error.code == 429 and attempt < MAX_RETRIES:
                delay = 60 * (attempt + 1) + random.uniform(0, 5)
                print(f"    HTTP 429. Waiting {delay:.0f} seconds before retry.")
                time.sleep(delay)
                continue

            raise

        except urllib.error.URLError:
            if attempt < MAX_RETRIES:
                delay = 20 * (attempt + 1)
                print(f"    Network issue. Waiting {delay} seconds before retry.")
                time.sleep(delay)
                continue
            raise

    return None


def save_png(data: bytes, destination: Path) -> None:
    destination.parent.mkdir(parents=True, exist_ok=True)
    with Image.open(io.BytesIO(data)) as image:
        image.load()
        if image.mode not in ("RGB", "RGBA"):
            image = image.convert("RGB")
        image.save(destination, format="PNG", optimize=True)


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument(
        "--project-root",
        type=Path,
        default=Path.cwd(),
        help="Root folder of mybooks_app.",
    )
    parser.add_argument(
        "--manifest",
        type=Path,
        default=Path(__file__).with_name("book_cover_manifest.csv"),
    )
    args = parser.parse_args()

    project_root = args.project_root.expanduser().resolve()
    manifest_path = args.manifest.expanduser().resolve()
    report_path = manifest_path.with_name("openlibrary_cover_report.csv")

    with manifest_path.open(newline="", encoding="utf-8") as file:
        rows = list(csv.DictReader(file))

    report_rows = []

    for index, row in enumerate(rows, start=1):
        isbn = row["isbn"].strip()
        title = row["title"].strip()
        destination = project_root / row["target_asset_path"]

        print(f"[{index:02d}/{len(rows):02d}] {isbn} — {title}")

        if destination.exists():
            print("  skipped: file already exists")
            status = "existing"
            error_text = ""
        else:
            try:
                result = fetch(row["open_library_cover_url"])
                if result is None:
                    print("  missing from Open Library")
                    status = "missing"
                    error_text = ""
                else:
                    data, content_type = result
                    if not content_type.startswith("image/") or len(data) < 1500:
                        print("  invalid image response")
                        status = "missing"
                        error_text = ""
                    else:
                        save_png(data, destination)
                        print(f"  saved: {destination}")
                        status = "downloaded"
                        error_text = ""
            except Exception as error:
                print(f"  error: {type(error).__name__}: {error}")
                status = "error"
                error_text = f"{type(error).__name__}: {error}"

        report_rows.append({
            "book_id": row["book_id"],
            "isbn": isbn,
            "title": title,
            "target_asset_path": row["target_asset_path"],
            "status": status,
            "error": error_text,
        })

    with report_path.open("w", newline="", encoding="utf-8") as file:
        writer = csv.DictWriter(file, fieldnames=report_rows[0].keys())
        writer.writeheader()
        writer.writerows(report_rows)

    downloaded = sum(r["status"] == "downloaded" for r in report_rows)
    existing = sum(r["status"] == "existing" for r in report_rows)
    missing = sum(r["status"] == "missing" for r in report_rows)
    errors = sum(r["status"] == "error" for r in report_rows)

    print("\nCompleted")
    print(f"Downloaded: {downloaded}")
    print(f"Existing:   {existing}")
    print(f"Missing:    {missing}")
    print(f"Errors:     {errors}")
    print(f"Report:     {report_path}")

    return 0 if errors == 0 else 1


if __name__ == "__main__":
    raise SystemExit(main())
