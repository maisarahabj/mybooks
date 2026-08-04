-- MyBooks complete database rebuild script
-- Generated for the local MySQL Server on port 3306.
-- Run this script once in MySQL Workbench.

CREATE DATABASE IF NOT EXISTS mybooks_db
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE mybooks_db;

-- APP_USER must be created first because SAVED_BOOK, LOAN and NOTIFICATION reference it.
CREATE TABLE APP_USER (
    user_id VARCHAR(10) PRIMARY KEY,
    student_id VARCHAR(20) NOT NULL UNIQUE,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    account_status ENUM('active', 'inactive', 'suspended') NOT NULL DEFAULT 'active',
    profile_image_path VARCHAR(255) NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    password VARCHAR(255) NOT NULL
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;

INSERT INTO APP_USER (
    user_id, student_id, full_name, email, account_status,
    profile_image_path, created_at, password
) VALUES (
    'USR001',
    'M791',
    'Rayam Malik',
    'rayam.malik@student.unimy.edu.my',
    'active',
    'assets/images/profiles/rayam_malik.png',
    '2026-06-01 09:00:00',
    'Uni123!'
);


-- ============================================================
-- MyBooks_BOOK_and_SHELF.sql
-- ============================================================
-- MyBooks MVP: BOOK and SHELF setup
-- Select your MyBooks schema in Workbench before running this script.

CREATE TABLE BOOK (
    book_id VARCHAR(10) PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    author VARCHAR(255) NOT NULL,
    genre VARCHAR(50) NOT NULL,
    category VARCHAR(100) NOT NULL,
    isbn CHAR(13) NOT NULL UNIQUE,
    publisher VARCHAR(150) NOT NULL,
    publication_date DATE,
    binding_type VARCHAR(30) NOT NULL,
    language_code CHAR(2) NOT NULL DEFAULT 'en',
    description TEXT,
    average_rating DECIMAL(2,1) NOT NULL DEFAULT 0.0,
    cover_image_path VARCHAR(255),
    CONSTRAINT chk_book_average_rating
        CHECK (average_rating BETWEEN 0.0 AND 5.0),
    INDEX idx_book_title (title),
    INDEX idx_book_author (author),
    INDEX idx_book_genre_category (genre, category)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;

CREATE TABLE SHELF (
    shelf_id VARCHAR(10) PRIMARY KEY,
    shelf_code VARCHAR(20) NOT NULL UNIQUE,
    section_name VARCHAR(100) NOT NULL,
    floor_number TINYINT UNSIGNED NOT NULL,
    INDEX idx_shelf_section_name (section_name),
    INDEX idx_shelf_floor_number (floor_number)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;

START TRANSACTION;

INSERT INTO BOOK (
    book_id, title, author, genre, category, isbn, publisher,
    publication_date, binding_type, language_code, description,
    average_rating, cover_image_path
) VALUES
    ('BK001', 'The Architecture Reference & Specification Book Updated & Revised: Everything Architects Need to Know Every Day', 'Julia McMorrough', 'Arts', 'Architecture', '9781631593796', 'Rockport Publishers', '2018-01-09', 'Paperback', 'en', 'A compact professional reference that brings essential architectural standards, dimensions, materials, and planning information together for quick consultation.', 5.0, 'assets/images/book_covers/9781631593796_the_architecture_reference_and_specification_book_updated_and_revised_everything_architects_need_to_know_every_day.png'),
    ('BK002', 'Architecture Inside + Out: 50 Iconic Buildings in Detail', 'John Zukowsky; Robbie Polley', 'Arts', 'Architecture', '9780500343371', 'Thames & Hudson', '2018-02-01', 'Hardcover', 'en', 'Fifty notable buildings are examined through exterior views, cutaways, and concise explanations that reveal how their spaces and structures work.', 5.0, 'assets/images/book_covers/9780500343371_architecture_inside_out_50_iconic_buildings_in_detail.png'),
    ('BK003', 'An Introduction to the History of Architecture, Art & Design', 'George T. Gray', 'Arts', 'Architecture', '9789675492242', 'Sunway University Press', '2022-04-01', 'Paperback', 'en', 'An accessible survey connecting major architectural, artistic, and design movements to the historical settings that shaped them.', 5.0, 'assets/images/book_covers/9789675492242_an_introduction_to_the_history_of_architecture_art_and_design.png'),
    ('BK004', 'Malay Architecture Symbolism: From the Worldview of Islamic Intellectual Tradition', 'Hailane Salam; Nik Lukman Nik Ibrahim; Mohd Farid Mohamed', 'Arts', 'Architecture', '9786294860254', 'UKM Press', '2023-01-01', 'Paperback', 'en', 'A study of symbolic meaning in Malay architecture, interpreted through Islamic intellectual traditions and regional cultural ideas.', 5.0, 'assets/images/book_covers/9786294860254_malay_architecture_symbolism_from_the_worldview_of_islamic_intellectual_tradition.png'),
    ('BK005', 'The Fashion Design Course: Principles, Practice and Techniques', 'Steven Faerm', 'Arts', 'Fashion Design', '9780500296882', 'Thames & Hudson', '2022-08-18', 'Hardcover', 'en', 'A structured introduction to the fashion design process, from research and concept development to garments, portfolios, and professional practice.', 4.0, 'assets/images/book_covers/9780500296882_the_fashion_design_course_principles_practice_and_techniques.png'),
    ('BK006', 'The Fashion Business Manual: An Illustrated Guide to Building a Fashion Brand', 'Fashionary', 'Arts', 'Fashion Design', '9789887710974', 'Fashionary', '2017-11-23', 'Hardcover', 'en', 'An illustrated guide to launching and operating a fashion label, covering branding, product development, manufacturing, retail, and finance.', 2.0, 'assets/images/book_covers/9789887710974_the_fashion_business_manual_an_illustrated_guide_to_building_a_fashion_brand.png'),
    ('BK007', 'Fashionpedia: The Visual Dictionary of Fashion Design', 'Fashionary', 'Arts', 'Fashion Design', '9789881354761', 'Fashionary', '2016-04-22', 'Hardcover', 'en', 'A visual reference to fashion terminology, garment construction, textiles, accessories, and style details for students and practitioners.', 3.0, 'assets/images/book_covers/9789881354761_fashionpedia_the_visual_dictionary_of_fashion_design.png'),
    ('BK008', 'Patternmaking for Fashion Design', 'Helen Joseph-Armstrong', 'Arts', 'Fashion Design', '9780135018767', 'Pearson', '2009-10-16', 'Spiral-bound', 'en', 'A comprehensive patternmaking text that develops flat-pattern skills through measurements, blocks, fitting principles, and garment variations.', 4.0, 'assets/images/book_covers/9780135018767_patternmaking_for_fashion_design.png'),
    ('BK009', 'The Story of Art', 'E. H. Gombrich', 'Arts', 'Fine Arts', '9781838666583', 'Phaidon Press', '2023-05-03', 'Paperback', 'en', 'A clear chronological introduction to major works and movements, showing how artists responded to changing cultures, techniques, and ideas.', 5.0, 'assets/images/book_covers/9781838666583_the_story_of_art.png'),
    ('BK010', 'Ways of Seeing', 'John Berger', 'Arts', 'Fine Arts', '9780141035796', 'Penguin Books', '2008-09-25', 'Paperback', 'en', 'A series of visual essays that questions how reproduction, advertising, ownership, and social expectations influence the way art is seen.', 4.0, 'assets/images/book_covers/9780141035796_ways_of_seeing.png'),
    ('BK011', 'The Creative Act: A Way of Being', 'Rick Rubin', 'Arts', 'Fine Arts', '9781838858636', 'Canongate Books', '2023-01-17', 'Hardcover', 'en', 'Reflections on attention, experimentation, and artistic practice that frame creativity as an ongoing way of engaging with the world.', 5.0, 'assets/images/book_covers/9781838858636_the_creative_act_a_way_of_being.png'),
    ('BK012', 'The Artist''s Way: A Spiritual Path to Higher Creativity', 'Julia Cameron', 'Arts', 'Fine Arts', '9781788164290', 'Souvenir Press', '2020-11-05', 'Paperback', 'en', 'A twelve-week programme of exercises and habits designed to reduce creative blocks and restore a regular artistic practice.', 2.0, 'assets/images/book_covers/9781788164290_the_artists_way_a_spiritual_path_to_higher_creativity.png'),
    ('BK013', 'Educated: A Memoir', 'Tara Westover', 'Biography', 'Memoir and Autobiography', '9780399590528', 'Random House Trade Paperbacks', '2022-02-08', 'Paperback', 'en', 'A memoir about growing up in an isolated household and pursuing education as a path toward independence, knowledge, and self-definition.', 5.0, 'assets/images/book_covers/9780399590528_educated_a_memoir.png'),
    ('BK014', 'Becoming', 'Michelle Obama', 'Biography', 'Memoir and Autobiography', '9780241982976', 'Penguin Books', '2021-03-02', 'Paperback', 'en', 'Michelle Obama recounts her childhood, career, family life, and years in the White House while reflecting on identity and public service.', 4.0, 'assets/images/book_covers/9780241982976_becoming.png'),
    ('BK015', 'The Glass Castle', 'Jeannette Walls', 'Biography', 'Memoir and Autobiography', '9781844081820', 'Virago', '2006-01-01', 'Paperback', 'en', 'A candid account of an unconventional and unstable childhood shaped by resourceful children and deeply flawed yet charismatic parents.', 5.0, 'assets/images/book_covers/9781844081820_the_glass_castle.png'),
    ('BK016', 'When Breath Becomes Air', 'Paul Kalanithi', 'Biography', 'Memoir and Autobiography', '9781529110944', 'Vintage', '2018-12-31', 'Paperback', 'en', 'A neurosurgeon facing terminal illness considers medicine, mortality, family, and what gives a human life meaning.', 4.0, 'assets/images/book_covers/9781529110944_when_breath_becomes_air.png'),
    ('BK017', 'Cleopatra: A Life', 'Stacy Schiff', 'Biography', 'Historical Figures', '9780753539569', 'Virgin Books', '2011-01-01', 'Paperback', 'en', 'A biography that separates Cleopatra''s political skill and historical world from the myths created by later writers and rivals.', 3.0, 'assets/images/book_covers/9780753539569_cleopatra_a_life.png'),
    ('BK018', 'Alexander Hamilton', 'Ron Chernow', 'Biography', 'Historical Figures', '9781800244399', 'Apollo', '2021-10-07', 'Paperback', 'en', 'A detailed portrait of Hamilton''s rise, public achievements, personal conflicts, and central role in the founding of the United States.', 5.0, 'assets/images/book_covers/9781800244399_alexander_hamilton.png'),
    ('BK019', 'The Diary of a Young Girl: The Definitive Edition', 'Anne Frank', 'Biography', 'Historical Figures', '9780241952443', 'Penguin Books', '2011-06-02', 'Paperback', 'en', 'Anne Frank''s diary records daily life, fear, relationships, and hope while her family remained hidden during the Nazi occupation.', 5.0, 'assets/images/book_covers/9780241952443_the_diary_of_a_young_girl_the_definitive_edition.png'),
    ('BK020', 'Napoleon: A Life', 'Andrew Roberts', 'Biography', 'Historical Figures', '9780143127857', 'Penguin Books', '2015-10-20', 'Paperback', 'en', 'A full-scale biography of Napoleon that follows his military campaigns, political reforms, ambitions, and eventual defeat.', 2.0, 'assets/images/book_covers/9780143127857_napoleon_a_life.png'),
    ('BK021', 'Steve Jobs: The Exclusive Biography', 'Walter Isaacson', 'Biography', 'Leaders and Innovators', '9780349140438', 'Abacus', '2015-02-05', 'Paperback', 'en', 'A biography based on extensive interviews that examines Steve Jobs''s creativity, intensity, leadership, and influence on technology and design.', 4.0, 'assets/images/book_covers/9780349140438_steve_jobs_the_exclusive_biography.png'),
    ('BK022', 'Elon Musk', 'Walter Isaacson', 'Biography', 'Leaders and Innovators', '9781398527539', 'Simon & Schuster UK', '2025-02-13', 'Paperback', 'en', 'A close account of Elon Musk''s background, risk-taking, management style, and work across electric vehicles, spaceflight, and social media.', 4.0, 'assets/images/book_covers/9781398527539_elon_musk.png'),
    ('BK023', 'Shoe Dog: A Memoir by the Creator of Nike', 'Phil Knight', 'Biography', 'Leaders and Innovators', '9781471146725', 'Simon & Schuster UK', '2018-05-03', 'Paperback', 'en', 'Phil Knight describes the uncertain early years, partnerships, financial pressures, and bold decisions behind Nike''s growth.', 5.0, 'assets/images/book_covers/9781471146725_shoe_dog_a_memoir_by_the_creator_of_nike.png'),
    ('BK024', 'The Everything Store: Jeff Bezos and the Age of Amazon', 'Brad Stone', 'Biography', 'Leaders and Innovators', '9780316377553', 'Back Bay Books', '2014-07-15', 'Paperback', 'en', 'A business history of Amazon that traces its expansion, culture, strategic choices, and the demanding leadership of Jeff Bezos.', 3.0, 'assets/images/book_covers/9780316377553_the_everything_store_jeff_bezos_and_the_age_of_amazon.png'),
    ('BK025', 'A History of Malaysia', 'Barbara Watson Andaya; Leonard Y. Andaya', 'History', 'Malaysian History', '9780230293540', 'Bloomsbury Academic', '2017-01-30', 'Paperback', 'en', 'A broad history of the Malay Peninsula and Malaysia, linking trade, migration, colonialism, nationalism, and modern state formation.', 4.0, 'assets/images/book_covers/9780230293540_a_history_of_malaysia.png'),
    ('BK026', 'The Malayan Emergency: Revolution and Counterinsurgency at the End of Empire', 'Karl Hack', 'History', 'Malaysian History', '9781107439481', 'Cambridge University Press', '2021-12-16', 'Paperback', 'en', 'An analysis of insurgency, decolonisation, and counterinsurgency strategy during the Malayan Emergency and the final decades of empire.', 4.0, 'assets/images/book_covers/9781107439481_the_malayan_emergency_revolution_and_counterinsurgency_at_the_end_of_empire.png'),
    ('BK027', 'A People''s History of Malaysia: With Emphasis on the Development of Nationalism', 'Syed Husin Ali', 'History', 'Malaysian History', '9789672683421', 'Pusat Sejarah Rakyat', '2024-05-01', 'Paperback', 'en', 'A people-centred account of Malaysian history that foregrounds social movements, anti-colonial struggle, and the development of nationalism.', 4.0, 'assets/images/book_covers/9789672683421_a_peoples_history_of_malaysia_with_emphasis_on_the_development_of_nationalism.png'),
    ('BK028', 'A Brief History of Singapore and Malaysia: Multiculturalism and Prosperity', 'Christopher Hale', 'History', 'Malaysian History', '9780804854207', 'Tuttle Publishing', '2023-03-21', 'Paperback', 'en', 'A concise shared history of Singapore and Malaysia, with attention to trade, colonial rule, multicultural society, and economic transformation.', 2.0, 'assets/images/book_covers/9780804854207_a_brief_history_of_singapore_and_malaysia_multiculturalism_and_prosperity.png'),
    ('BK029', 'The Silk Roads: A New History of the World', 'Peter Frankopan', 'History', 'Asian History', '9781408839997', 'Bloomsbury Publishing', '2016-06-01', 'Paperback', 'en', 'A global history that places the networks across Asia at the centre of exchange, empire, religion, conflict, and economic change.', 5.0, 'assets/images/book_covers/9781408839997_the_silk_roads_a_new_history_of_the_world.png'),
    ('BK030', 'The Anarchy: The Relentless Rise of the East India Company', 'William Dalrymple', 'History', 'Asian History', '9781408864395', 'Bloomsbury Publishing', '2020-09-03', 'Paperback', 'en', 'The story of how a commercial corporation used military power, political instability, and financial influence to dominate large parts of India.', 4.0, 'assets/images/book_covers/9781408864395_the_anarchy_the_relentless_rise_of_the_east_india_company.png'),
    ('BK031', 'The Great Partition: The Making of India and Pakistan', 'Yasmin Khan', 'History', 'Asian History', '9780300230321', 'Yale University Press', '2017-08-29', 'Paperback', 'en', 'A history of the 1947 partition that focuses on political decisions, mass displacement, violence, and the experiences of ordinary people.', 3.0, 'assets/images/book_covers/9780300230321_the_great_partition_the_making_of_india_and_pakistan.png'),
    ('BK032', 'Empress Dowager Cixi: The Concubine Who Launched Modern China', 'Jung Chang', 'History', 'Asian History', '9780099532392', 'Vintage', '2014-07-03', 'Paperback', 'en', 'A reassessment of Cixi''s long political career and her role in navigating reform, foreign pressure, and the late Qing court.', 4.0, 'assets/images/book_covers/9780099532392_empress_dowager_cixi_the_concubine_who_launched_modern_china.png'),
    ('BK033', 'Sapiens: A Brief History of Humankind', 'Yuval Noah Harari', 'History', 'World History', '9780099590088', 'Vintage', '2015-04-30', 'Paperback', 'en', 'A wide-ranging account of human history that explores cognition, agriculture, empires, science, and the shared stories behind societies.', 3.0, 'assets/images/book_covers/9780099590088_sapiens_a_brief_history_of_humankind.png'),
    ('BK034', 'A Little History of the World', 'E. H. Gombrich', 'History', 'World History', '9780300283259', 'Yale University Press', '2025-05-13', 'Paperback', 'en', 'A lively overview of world history that presents major civilizations, conflicts, discoveries, and ideas in an approachable narrative.', 4.0, 'assets/images/book_covers/9780300283259_a_little_history_of_the_world.png'),
    ('BK035', 'Prisoners of Geography: Ten Maps That Tell You Everything You Need to Know About Global Politics', 'Tim Marshall', 'History', 'World History', '9781783968596', 'Elliott & Thompson', '2025-04-10', 'Paperback', 'en', 'An updated geopolitical introduction showing how mountains, rivers, coastlines, resources, and borders constrain national choices.', 2.0, 'assets/images/book_covers/9781783968596_prisoners_of_geography_ten_maps_that_tell_you_everything_you_need_to_know_about_global_politics.png'),
    ('BK036', 'The Dawn of Everything: A New History of Humanity', 'David Graeber; David Wengrow', 'History', 'World History', '9780141991061', 'Penguin Books', '2022-06-02', 'Paperback', 'en', 'A challenge to simple stories of social evolution, drawing on archaeology and anthropology to reconsider early cities, freedom, and inequality.', 5.0, 'assets/images/book_covers/9780141991061_the_dawn_of_everything_a_new_history_of_humanity.png'),
    ('BK037', 'Nineteen Eighty-Four', 'George Orwell', 'Literature', 'Western Literature', '9780141036144', 'Penguin Books', '2008-07-03', 'Paperback', 'en', 'A dystopian novel about surveillance, propaganda, language, and one individual''s attempt to resist an all-controlling state.', 4.0, 'assets/images/book_covers/9780141036144_nineteen_eighty_four.png'),
    ('BK038', 'Pride and Prejudice', 'Jane Austen', 'Literature', 'Western Literature', '9780141439518', 'Penguin Classics', '2002-12-31', 'Paperback', 'en', 'A sharp social comedy in which Elizabeth Bennet and Mr Darcy confront pride, misjudgment, class expectations, and changing affection.', 4.0, 'assets/images/book_covers/9780141439518_pride_and_prejudice.png'),
    ('BK039', 'The Great Gatsby', 'F. Scott Fitzgerald', 'Literature', 'Western Literature', '9780241341469', 'Penguin Books', '2018-06-07', 'Paperback', 'en', 'A concise tragedy of wealth, reinvention, longing, and moral emptiness in the glittering world of 1920s America.', 5.0, 'assets/images/book_covers/9780241341469_the_great_gatsby.png'),
    ('BK040', 'Crime and Punishment', 'Fyodor Dostoevsky', 'Literature', 'Western Literature', '9780140449136', 'Penguin Classics', '2003-01-30', 'Paperback', 'en', 'A psychological novel following a murderer''s rationalisations, guilt, isolation, and difficult movement toward confession and renewal.', 5.0, 'assets/images/book_covers/9780140449136_crime_and_punishment.png'),
    ('BK041', 'The Garden of Evening Mists', 'Tan Twan Eng', 'Literature', 'Southeast Asian Literature', '9781786893895', 'Canongate Books', '2019-04-04', 'Paperback', 'en', 'In post-war Malaya, a judge seeks to create a memorial garden while confronting memory, loss, occupation, and a mysterious Japanese gardener.', 4.0, 'assets/images/book_covers/9781786893895_the_garden_of_evening_mists.png'),
    ('BK042', 'The Gift of Rain', 'Tan Twan Eng', 'Literature', 'Southeast Asian Literature', '9781838858346', 'Canongate Books', '2022-07-07', 'Paperback', 'en', 'A Penang youth''s bond with a Japanese mentor becomes morally complex when war and occupation force choices between loyalty and survival.', 4.0, 'assets/images/book_covers/9781838858346_the_gift_of_rain.png'),
    ('BK043', 'The Sympathizer', 'Viet Thanh Nguyen', 'Literature', 'Southeast Asian Literature', '9781472151360', 'Corsair', '2016-04-21', 'Paperback', 'en', 'A conflicted double agent narrates revolution, exile, ideology, and identity through a darkly comic account of the Vietnam War''s aftermath.', 4.0, 'assets/images/book_covers/9781472151360_the_sympathizer.png'),
    ('BK044', 'This Earth of Mankind', 'Pramoedya Ananta Toer', 'Literature', 'Southeast Asian Literature', '9780140256352', 'Penguin Books', '1996-05-01', 'Paperback', 'en', 'In colonial Java, a gifted young man confronts racial hierarchy and injustice while his education and relationships reshape his political awareness.', 4.0, 'assets/images/book_covers/9780140256352_this_earth_of_mankind.png'),
    ('BK045', 'Norwegian Wood', 'Haruki Murakami', 'Literature', 'East Asian Literature', '9780099448822', 'Vintage', '2003-07-04', 'Paperback', 'en', 'A reflective coming-of-age novel about love, grief, memory, and emotional isolation among students in late-1960s Tokyo.', 4.0, 'assets/images/book_covers/9780099448822_norwegian_wood.png'),
    ('BK046', 'Convenience Store Woman', 'Sayaka Murata', 'Literature', 'East Asian Literature', '9781846276842', 'Granta Books', '2019-05-02', 'Paperback', 'en', 'A woman who finds order and belonging in convenience-store work resists the social script that others insist she must follow.', 2.0, 'assets/images/book_covers/9781846276842_convenience_store_woman.png'),
    ('BK047', 'Before the Coffee Gets Cold', 'Toshikazu Kawaguchi', 'Literature', 'East Asian Literature', '9781529029581', 'Picador', '2019-09-19', 'Paperback', 'en', 'Visitors to a Tokyo café may revisit the past under strict rules, gaining brief chances to express what was left unsaid.', 5.0, 'assets/images/book_covers/9781529029581_before_the_coffee_gets_cold.png'),
    ('BK048', 'The Vegetarian', 'Han Kang', 'Literature', 'East Asian Literature', '9781846276033', 'Granta Books', '2015-11-05', 'Paperback', 'en', 'A woman''s refusal to eat meat unsettles her family and exposes escalating conflicts over control, desire, identity, and bodily autonomy.', 3.0, 'assets/images/book_covers/9781846276033_the_vegetarian.png'),
    ('BK049', 'Justice: What''s the Right Thing to Do?', 'Michael J. Sandel', 'Philosophy', 'Ethics', '9780141041339', 'Penguin Books', '2010-02-25', 'Paperback', 'en', 'An introduction to moral and political reasoning through practical disputes about rights, welfare, markets, virtue, and the common good.', 5.0, 'assets/images/book_covers/9780141041339_justice_whats_the_right_thing_to_do.png'),
    ('BK050', 'Ethics in the Real World: 90 Essays on Things That Matter', 'Peter Singer', 'Philosophy', 'Ethics', '9780691237862', 'Princeton University Press', '2023-04-18', 'Paperback', 'en', 'Short essays apply ethical reasoning to animals, poverty, technology, politics, family, and other choices encountered in modern life.', 4.0, 'assets/images/book_covers/9780691237862_ethics_in_the_real_world_90_essays_on_things_that_matter.png'),
    ('BK051', 'How to Be Perfect: The Correct Answer to Every Moral Question', 'Michael Schur', 'Philosophy', 'Ethics', '9781529421323', 'Quercus', '2022-01-25', 'Hardcover', 'en', 'A humorous tour of major ethical theories that tests how philosophical principles might guide ordinary, imperfect decisions.', 3.0, 'assets/images/book_covers/9781529421323_how_to_be_perfect_the_correct_answer_to_every_moral_question.png'),
    ('BK052', 'What Money Can''t Buy: The Moral Limits of Markets', 'Michael J. Sandel', 'Philosophy', 'Ethics', '9780241954485', 'Penguin Books', '2013-05-02', 'Paperback', 'en', 'A critique of extending market logic into civic and personal life, asking when buying and selling can corrupt the goods being exchanged.', 4.0, 'assets/images/book_covers/9780241954485_what_money_cant_buy_the_moral_limits_of_markets.png'),
    ('BK053', 'Tao Te Ching', 'Lao Tzu', 'Philosophy', 'Eastern Philosophy', '9780140441314', 'Penguin Classics', '1964-05-30', 'Paperback', 'en', 'A foundational Taoist text of compact verses on the Way, effortless action, balance, leadership, humility, and living with natural change.', 3.0, 'assets/images/book_covers/9780140441314_tao_te_ching.png'),
    ('BK054', 'The Analects', 'Confucius', 'Philosophy', 'Eastern Philosophy', '9780140443486', 'Penguin Classics', '1979-09-27', 'Paperback', 'en', 'Collected sayings and dialogues that explore virtue, learning, ritual, responsibility, good government, and humane relationships.', 3.0, 'assets/images/book_covers/9780140443486_the_analects.png'),
    ('BK055', 'The Bhagavad Gita', 'Eknath Easwaran', 'Philosophy', 'Eastern Philosophy', '9781586380199', 'Nilgiri Press', '2007-06-28', 'Paperback', 'en', 'Eknath Easwaran''s translation and introduction present the dialogue on duty, action, devotion, knowledge, and the nature of the self.', 4.0, 'assets/images/book_covers/9781586380199_the_bhagavad_gita.png'),
    ('BK056', 'Zen Mind, Beginner''s Mind', 'Shunryu Suzuki', 'Philosophy', 'Eastern Philosophy', '9781590308493', 'Shambhala', '2011-06-28', 'Paperback', 'en', 'Informal teachings on Zen meditation and practice emphasise openness, discipline, direct experience, and the value of a beginner''s mind.', 4.0, 'assets/images/book_covers/9781590308493_zen_mind_beginners_mind.png'),
    ('BK057', 'Meditations', 'Marcus Aurelius', 'Philosophy', 'Western Philosophy', '9780140449334', 'Penguin Classics', '2006-10-31', 'Paperback', 'en', 'Private reflections by a Roman emperor on character, reason, duty, impermanence, and maintaining perspective under pressure.', 4.0, 'assets/images/book_covers/9780140449334_meditations.png'),
    ('BK058', 'The Republic', 'Plato', 'Philosophy', 'Western Philosophy', '9780140455113', 'Penguin Classics', '2007-05-31', 'Paperback', 'en', 'A philosophical dialogue examining justice, education, political order, knowledge, and the difficult relationship between power and wisdom.', 3.0, 'assets/images/book_covers/9780140455113_the_republic.png'),
    ('BK059', 'Beyond Good and Evil', 'Friedrich Nietzsche', 'Philosophy', 'Western Philosophy', '9780140449235', 'Penguin Classics', '2003-04-29', 'Paperback', 'en', 'Nietzsche challenges inherited morality and philosophical certainty while investigating values, truth, power, culture, and intellectual independence.', 4.0, 'assets/images/book_covers/9780140449235_beyond_good_and_evil.png'),
    ('BK060', 'Sophie''s World: 20th Anniversary Edition', 'Jostein Gaarder', 'Philosophy', 'Western Philosophy', '9781474602280', 'Weidenfeld & Nicolson', '2015-10-08', 'Paperback', 'en', 'A mystery novel and guided history of Western philosophy in which a teenager''s lessons become entangled with questions about her own reality.', 4.0, 'assets/images/book_covers/9781474602280_sophies_world_20th_anniversary_edition.png');

INSERT INTO SHELF (shelf_id, shelf_code, section_name, floor_number) VALUES
    ('SH001', 'ART-ARCH', 'Architecture', 1),
    ('SH002', 'ART-FASH', 'Fashion Design', 1),
    ('SH003', 'ART-FINE', 'Fine Arts', 1),
    ('SH004', 'BIO-MEM', 'Memoir and Autobiography', 2),
    ('SH005', 'BIO-HIST', 'Historical Figures', 2),
    ('SH006', 'BIO-LEAD', 'Leaders and Innovators', 2),
    ('SH007', 'HIS-MY', 'Malaysian History', 2),
    ('SH008', 'HIS-ASIA', 'Asian History', 2),
    ('SH009', 'HIS-WORLD', 'World History', 2),
    ('SH010', 'LIT-WEST', 'Western Literature', 3),
    ('SH011', 'LIT-SEA', 'Southeast Asian Literature', 3),
    ('SH012', 'LIT-EAST', 'East Asian Literature', 3),
    ('SH013', 'PHI-ETH', 'Ethics', 3),
    ('SH014', 'PHI-EAST', 'Eastern Philosophy', 3),
    ('SH015', 'PHI-WEST', 'Western Philosophy', 3);

COMMIT;


-- ============================================================
-- MyBooks_PHYSICAL_COPY.sql
-- ============================================================
-- MyBooks MVP: PHYSICAL_COPY table and dummy data
-- Prerequisites: BOOK and SHELF must already exist and contain their data.
-- Select your MyBooks schema before running this script.

CREATE TABLE PHYSICAL_COPY (
    physical_copy_id VARCHAR(10) PRIMARY KEY,
    book_id VARCHAR(10) NOT NULL,
    shelf_id VARCHAR(10) NOT NULL,
    qr_code VARCHAR(100) NOT NULL UNIQUE,
    copy_status ENUM('available', 'damaged', 'lost', 'maintenance', 'on_loan') NOT NULL DEFAULT 'available',
    acquired_date DATE NOT NULL,

    CONSTRAINT fk_physical_copy_book
        FOREIGN KEY (book_id)
        REFERENCES BOOK(book_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,

    CONSTRAINT fk_physical_copy_shelf
        FOREIGN KEY (shelf_id)
        REFERENCES SHELF(shelf_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,

    INDEX idx_physical_copy_book_id (book_id),
    INDEX idx_physical_copy_shelf_id (shelf_id),
    INDEX idx_physical_copy_status (copy_status)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;

START TRANSACTION;

INSERT INTO PHYSICAL_COPY (
    physical_copy_id,
    book_id,
    shelf_id,
    qr_code,
    copy_status,
    acquired_date
) VALUES
    ('CP001-01', 'BK001', 'SH001', 'MYBOOKS:CP001-01', 'available', '2025-11-21'),
    ('CP001-02', 'BK001', 'SH001', 'MYBOOKS:CP001-02', 'available', '2025-12-08'),
    ('CP001-03', 'BK001', 'SH001', 'MYBOOKS:CP001-03', 'available', '2025-12-25'),
    ('CP001-04', 'BK001', 'SH001', 'MYBOOKS:CP001-04', 'available', '2026-01-11'),
    ('CP002-01', 'BK002', 'SH001', 'MYBOOKS:CP002-01', 'available', '2025-11-24'),
    ('CP002-02', 'BK002', 'SH001', 'MYBOOKS:CP002-02', 'available', '2025-12-11'),
    ('CP002-03', 'BK002', 'SH001', 'MYBOOKS:CP002-03', 'available', '2025-12-28'),
    ('CP002-04', 'BK002', 'SH001', 'MYBOOKS:CP002-04', 'available', '2026-01-14'),
    ('CP003-01', 'BK003', 'SH001', 'MYBOOKS:CP003-01', 'available', '2025-11-27'),
    ('CP003-02', 'BK003', 'SH001', 'MYBOOKS:CP003-02', 'available', '2025-12-14'),
    ('CP003-03', 'BK003', 'SH001', 'MYBOOKS:CP003-03', 'available', '2025-12-31'),
    ('CP003-04', 'BK003', 'SH001', 'MYBOOKS:CP003-04', 'available', '2026-01-17'),
    ('CP004-01', 'BK004', 'SH001', 'MYBOOKS:CP004-01', 'available', '2025-11-30'),
    ('CP004-02', 'BK004', 'SH001', 'MYBOOKS:CP004-02', 'available', '2025-12-17'),
    ('CP004-03', 'BK004', 'SH001', 'MYBOOKS:CP004-03', 'available', '2026-01-03'),
    ('CP004-04', 'BK004', 'SH001', 'MYBOOKS:CP004-04', 'available', '2026-01-20'),
    ('CP005-01', 'BK005', 'SH002', 'MYBOOKS:CP005-01', 'available', '2025-12-03'),
    ('CP005-02', 'BK005', 'SH002', 'MYBOOKS:CP005-02', 'available', '2025-12-20'),
    ('CP005-03', 'BK005', 'SH002', 'MYBOOKS:CP005-03', 'available', '2026-01-06'),
    ('CP005-04', 'BK005', 'SH002', 'MYBOOKS:CP005-04', 'available', '2026-01-23'),
    ('CP006-01', 'BK006', 'SH002', 'MYBOOKS:CP006-01', 'available', '2025-12-06'),
    ('CP006-02', 'BK006', 'SH002', 'MYBOOKS:CP006-02', 'available', '2025-12-23'),
    ('CP006-03', 'BK006', 'SH002', 'MYBOOKS:CP006-03', 'available', '2026-01-09'),
    ('CP006-04', 'BK006', 'SH002', 'MYBOOKS:CP006-04', 'available', '2026-01-26'),
    ('CP007-01', 'BK007', 'SH002', 'MYBOOKS:CP007-01', 'available', '2025-12-09'),
    ('CP007-02', 'BK007', 'SH002', 'MYBOOKS:CP007-02', 'available', '2025-12-26'),
    ('CP007-03', 'BK007', 'SH002', 'MYBOOKS:CP007-03', 'available', '2026-01-12'),
    ('CP007-04', 'BK007', 'SH002', 'MYBOOKS:CP007-04', 'available', '2026-01-29'),
    ('CP008-01', 'BK008', 'SH002', 'MYBOOKS:CP008-01', 'available', '2025-12-12'),
    ('CP008-02', 'BK008', 'SH002', 'MYBOOKS:CP008-02', 'maintenance', '2025-12-29'),
    ('CP008-03', 'BK008', 'SH002', 'MYBOOKS:CP008-03', 'available', '2026-01-15'),
    ('CP008-04', 'BK008', 'SH002', 'MYBOOKS:CP008-04', 'available', '2026-02-01'),
    ('CP009-01', 'BK009', 'SH003', 'MYBOOKS:CP009-01', 'available', '2025-12-15'),
    ('CP009-02', 'BK009', 'SH003', 'MYBOOKS:CP009-02', 'available', '2026-01-01'),
    ('CP009-03', 'BK009', 'SH003', 'MYBOOKS:CP009-03', 'available', '2026-01-18'),
    ('CP009-04', 'BK009', 'SH003', 'MYBOOKS:CP009-04', 'available', '2026-02-04'),
    ('CP010-01', 'BK010', 'SH003', 'MYBOOKS:CP010-01', 'available', '2025-12-18'),
    ('CP010-02', 'BK010', 'SH003', 'MYBOOKS:CP010-02', 'available', '2026-01-04'),
    ('CP010-03', 'BK010', 'SH003', 'MYBOOKS:CP010-03', 'available', '2026-01-21'),
    ('CP010-04', 'BK010', 'SH003', 'MYBOOKS:CP010-04', 'available', '2026-02-07'),
    ('CP011-01', 'BK011', 'SH003', 'MYBOOKS:CP011-01', 'available', '2025-12-21'),
    ('CP011-02', 'BK011', 'SH003', 'MYBOOKS:CP011-02', 'available', '2026-01-07'),
    ('CP011-03', 'BK011', 'SH003', 'MYBOOKS:CP011-03', 'available', '2026-01-24'),
    ('CP011-04', 'BK011', 'SH003', 'MYBOOKS:CP011-04', 'available', '2026-02-10'),
    ('CP012-01', 'BK012', 'SH003', 'MYBOOKS:CP012-01', 'available', '2025-12-24'),
    ('CP012-02', 'BK012', 'SH003', 'MYBOOKS:CP012-02', 'available', '2026-01-10'),
    ('CP012-03', 'BK012', 'SH003', 'MYBOOKS:CP012-03', 'available', '2026-01-27'),
    ('CP012-04', 'BK012', 'SH003', 'MYBOOKS:CP012-04', 'available', '2026-02-13'),
    ('CP013-01', 'BK013', 'SH004', 'MYBOOKS:CP013-01', 'available', '2025-12-27'),
    ('CP013-02', 'BK013', 'SH004', 'MYBOOKS:CP013-02', 'available', '2026-01-13'),
    ('CP013-03', 'BK013', 'SH004', 'MYBOOKS:CP013-03', 'available', '2026-01-30'),
    ('CP013-04', 'BK013', 'SH004', 'MYBOOKS:CP013-04', 'available', '2026-02-16'),
    ('CP014-01', 'BK014', 'SH004', 'MYBOOKS:CP014-01', 'on_loan', '2025-12-30'),
    ('CP014-02', 'BK014', 'SH004', 'MYBOOKS:CP014-02', 'available', '2026-01-16'),
    ('CP014-03', 'BK014', 'SH004', 'MYBOOKS:CP014-03', 'available', '2026-02-02'),
    ('CP014-04', 'BK014', 'SH004', 'MYBOOKS:CP014-04', 'available', '2026-02-19'),
    ('CP015-01', 'BK015', 'SH004', 'MYBOOKS:CP015-01', 'available', '2026-01-02'),
    ('CP015-02', 'BK015', 'SH004', 'MYBOOKS:CP015-02', 'available', '2026-01-19'),
    ('CP015-03', 'BK015', 'SH004', 'MYBOOKS:CP015-03', 'available', '2026-02-05'),
    ('CP015-04', 'BK015', 'SH004', 'MYBOOKS:CP015-04', 'available', '2026-02-22'),
    ('CP016-01', 'BK016', 'SH004', 'MYBOOKS:CP016-01', 'available', '2026-01-05'),
    ('CP016-02', 'BK016', 'SH004', 'MYBOOKS:CP016-02', 'available', '2026-01-22'),
    ('CP016-03', 'BK016', 'SH004', 'MYBOOKS:CP016-03', 'available', '2026-02-08'),
    ('CP016-04', 'BK016', 'SH004', 'MYBOOKS:CP016-04', 'available', '2026-02-25'),
    ('CP017-01', 'BK017', 'SH005', 'MYBOOKS:CP017-01', 'available', '2026-01-08'),
    ('CP017-02', 'BK017', 'SH005', 'MYBOOKS:CP017-02', 'available', '2026-01-25'),
    ('CP017-03', 'BK017', 'SH005', 'MYBOOKS:CP017-03', 'available', '2026-02-11'),
    ('CP017-04', 'BK017', 'SH005', 'MYBOOKS:CP017-04', 'available', '2026-02-28'),
    ('CP018-01', 'BK018', 'SH005', 'MYBOOKS:CP018-01', 'available', '2026-01-11'),
    ('CP018-02', 'BK018', 'SH005', 'MYBOOKS:CP018-02', 'available', '2026-01-28'),
    ('CP018-03', 'BK018', 'SH005', 'MYBOOKS:CP018-03', 'available', '2026-02-14'),
    ('CP018-04', 'BK018', 'SH005', 'MYBOOKS:CP018-04', 'available', '2026-03-03'),
    ('CP019-01', 'BK019', 'SH005', 'MYBOOKS:CP019-01', 'available', '2026-01-14'),
    ('CP019-02', 'BK019', 'SH005', 'MYBOOKS:CP019-02', 'available', '2026-01-31'),
    ('CP019-03', 'BK019', 'SH005', 'MYBOOKS:CP019-03', 'available', '2026-02-17'),
    ('CP019-04', 'BK019', 'SH005', 'MYBOOKS:CP019-04', 'available', '2026-03-06'),
    ('CP020-01', 'BK020', 'SH005', 'MYBOOKS:CP020-01', 'available', '2026-01-17'),
    ('CP020-02', 'BK020', 'SH005', 'MYBOOKS:CP020-02', 'available', '2026-02-03'),
    ('CP020-03', 'BK020', 'SH005', 'MYBOOKS:CP020-03', 'available', '2026-02-20'),
    ('CP020-04', 'BK020', 'SH005', 'MYBOOKS:CP020-04', 'available', '2026-03-09'),
    ('CP021-01', 'BK021', 'SH006', 'MYBOOKS:CP021-01', 'available', '2026-01-20'),
    ('CP021-02', 'BK021', 'SH006', 'MYBOOKS:CP021-02', 'available', '2026-02-06'),
    ('CP021-03', 'BK021', 'SH006', 'MYBOOKS:CP021-03', 'available', '2026-02-23'),
    ('CP021-04', 'BK021', 'SH006', 'MYBOOKS:CP021-04', 'available', '2026-03-12'),
    ('CP022-01', 'BK022', 'SH006', 'MYBOOKS:CP022-01', 'available', '2026-01-23'),
    ('CP022-02', 'BK022', 'SH006', 'MYBOOKS:CP022-02', 'available', '2026-02-09'),
    ('CP022-03', 'BK022', 'SH006', 'MYBOOKS:CP022-03', 'available', '2026-02-26'),
    ('CP022-04', 'BK022', 'SH006', 'MYBOOKS:CP022-04', 'available', '2026-03-15'),
    ('CP023-01', 'BK023', 'SH006', 'MYBOOKS:CP023-01', 'on_loan', '2026-01-26'),
    ('CP023-02', 'BK023', 'SH006', 'MYBOOKS:CP023-02', 'available', '2026-02-12'),
    ('CP023-03', 'BK023', 'SH006', 'MYBOOKS:CP023-03', 'available', '2026-03-01'),
    ('CP023-04', 'BK023', 'SH006', 'MYBOOKS:CP023-04', 'available', '2026-03-18'),
    ('CP024-01', 'BK024', 'SH006', 'MYBOOKS:CP024-01', 'available', '2026-01-29'),
    ('CP024-02', 'BK024', 'SH006', 'MYBOOKS:CP024-02', 'available', '2026-02-15'),
    ('CP024-03', 'BK024', 'SH006', 'MYBOOKS:CP024-03', 'available', '2026-03-04'),
    ('CP024-04', 'BK024', 'SH006', 'MYBOOKS:CP024-04', 'available', '2026-03-21'),
    ('CP025-01', 'BK025', 'SH007', 'MYBOOKS:CP025-01', 'available', '2026-02-01'),
    ('CP025-02', 'BK025', 'SH007', 'MYBOOKS:CP025-02', 'available', '2026-02-18'),
    ('CP025-03', 'BK025', 'SH007', 'MYBOOKS:CP025-03', 'available', '2026-03-07'),
    ('CP025-04', 'BK025', 'SH007', 'MYBOOKS:CP025-04', 'available', '2026-03-24'),
    ('CP026-01', 'BK026', 'SH007', 'MYBOOKS:CP026-01', 'on_loan', '2026-02-04'),
    ('CP026-02', 'BK026', 'SH007', 'MYBOOKS:CP026-02', 'available', '2026-02-21'),
    ('CP026-03', 'BK026', 'SH007', 'MYBOOKS:CP026-03', 'available', '2026-03-10'),
    ('CP026-04', 'BK026', 'SH007', 'MYBOOKS:CP026-04', 'available', '2026-03-27'),
    ('CP027-01', 'BK027', 'SH007', 'MYBOOKS:CP027-01', 'available', '2026-02-07'),
    ('CP027-02', 'BK027', 'SH007', 'MYBOOKS:CP027-02', 'available', '2026-02-24'),
    ('CP027-03', 'BK027', 'SH007', 'MYBOOKS:CP027-03', 'available', '2026-03-13'),
    ('CP027-04', 'BK027', 'SH007', 'MYBOOKS:CP027-04', 'available', '2026-03-30'),
    ('CP028-01', 'BK028', 'SH007', 'MYBOOKS:CP028-01', 'available', '2026-02-10'),
    ('CP028-02', 'BK028', 'SH007', 'MYBOOKS:CP028-02', 'available', '2026-02-27'),
    ('CP028-03', 'BK028', 'SH007', 'MYBOOKS:CP028-03', 'available', '2026-03-16'),
    ('CP028-04', 'BK028', 'SH007', 'MYBOOKS:CP028-04', 'available', '2026-04-02'),
    ('CP029-01', 'BK029', 'SH008', 'MYBOOKS:CP029-01', 'available', '2026-02-13'),
    ('CP029-02', 'BK029', 'SH008', 'MYBOOKS:CP029-02', 'available', '2026-03-02'),
    ('CP029-03', 'BK029', 'SH008', 'MYBOOKS:CP029-03', 'available', '2026-03-19'),
    ('CP029-04', 'BK029', 'SH008', 'MYBOOKS:CP029-04', 'available', '2026-04-05'),
    ('CP030-01', 'BK030', 'SH008', 'MYBOOKS:CP030-01', 'available', '2026-02-16'),
    ('CP030-02', 'BK030', 'SH008', 'MYBOOKS:CP030-02', 'available', '2026-03-05'),
    ('CP030-03', 'BK030', 'SH008', 'MYBOOKS:CP030-03', 'available', '2026-03-22'),
    ('CP030-04', 'BK030', 'SH008', 'MYBOOKS:CP030-04', 'available', '2026-04-08'),
    ('CP031-01', 'BK031', 'SH008', 'MYBOOKS:CP031-01', 'available', '2026-02-19'),
    ('CP031-02', 'BK031', 'SH008', 'MYBOOKS:CP031-02', 'available', '2026-03-08'),
    ('CP031-03', 'BK031', 'SH008', 'MYBOOKS:CP031-03', 'available', '2026-03-25'),
    ('CP031-04', 'BK031', 'SH008', 'MYBOOKS:CP031-04', 'available', '2026-04-11'),
    ('CP032-01', 'BK032', 'SH008', 'MYBOOKS:CP032-01', 'available', '2026-02-22'),
    ('CP032-02', 'BK032', 'SH008', 'MYBOOKS:CP032-02', 'available', '2026-03-11'),
    ('CP032-03', 'BK032', 'SH008', 'MYBOOKS:CP032-03', 'available', '2026-03-28'),
    ('CP032-04', 'BK032', 'SH008', 'MYBOOKS:CP032-04', 'available', '2026-04-14'),
    ('CP033-01', 'BK033', 'SH009', 'MYBOOKS:CP033-01', 'available', '2026-02-25'),
    ('CP033-02', 'BK033', 'SH009', 'MYBOOKS:CP033-02', 'available', '2026-03-14'),
    ('CP033-03', 'BK033', 'SH009', 'MYBOOKS:CP033-03', 'available', '2026-03-31'),
    ('CP033-04', 'BK033', 'SH009', 'MYBOOKS:CP033-04', 'available', '2026-04-17'),
    ('CP034-01', 'BK034', 'SH009', 'MYBOOKS:CP034-01', 'available', '2026-02-28'),
    ('CP034-02', 'BK034', 'SH009', 'MYBOOKS:CP034-02', 'available', '2026-03-17'),
    ('CP034-03', 'BK034', 'SH009', 'MYBOOKS:CP034-03', 'available', '2026-04-03'),
    ('CP034-04', 'BK034', 'SH009', 'MYBOOKS:CP034-04', 'available', '2026-04-20'),
    ('CP035-01', 'BK035', 'SH009', 'MYBOOKS:CP035-01', 'available', '2026-03-03'),
    ('CP035-02', 'BK035', 'SH009', 'MYBOOKS:CP035-02', 'available', '2026-03-20'),
    ('CP035-03', 'BK035', 'SH009', 'MYBOOKS:CP035-03', 'available', '2026-04-06'),
    ('CP035-04', 'BK035', 'SH009', 'MYBOOKS:CP035-04', 'damaged', '2026-04-23'),
    ('CP036-01', 'BK036', 'SH009', 'MYBOOKS:CP036-01', 'available', '2026-03-06'),
    ('CP036-02', 'BK036', 'SH009', 'MYBOOKS:CP036-02', 'available', '2026-03-23'),
    ('CP036-03', 'BK036', 'SH009', 'MYBOOKS:CP036-03', 'available', '2026-04-09'),
    ('CP036-04', 'BK036', 'SH009', 'MYBOOKS:CP036-04', 'available', '2026-04-26'),
    ('CP037-01', 'BK037', 'SH010', 'MYBOOKS:CP037-01', 'available', '2026-03-09'),
    ('CP037-02', 'BK037', 'SH010', 'MYBOOKS:CP037-02', 'available', '2026-03-26'),
    ('CP037-03', 'BK037', 'SH010', 'MYBOOKS:CP037-03', 'available', '2026-04-12'),
    ('CP037-04', 'BK037', 'SH010', 'MYBOOKS:CP037-04', 'available', '2026-04-29'),
    ('CP038-01', 'BK038', 'SH010', 'MYBOOKS:CP038-01', 'available', '2026-03-12'),
    ('CP038-02', 'BK038', 'SH010', 'MYBOOKS:CP038-02', 'available', '2026-03-29'),
    ('CP038-03', 'BK038', 'SH010', 'MYBOOKS:CP038-03', 'available', '2026-04-15'),
    ('CP038-04', 'BK038', 'SH010', 'MYBOOKS:CP038-04', 'available', '2025-11-03'),
    ('CP039-01', 'BK039', 'SH010', 'MYBOOKS:CP039-01', 'available', '2026-03-15'),
    ('CP039-02', 'BK039', 'SH010', 'MYBOOKS:CP039-02', 'available', '2026-04-01'),
    ('CP039-03', 'BK039', 'SH010', 'MYBOOKS:CP039-03', 'available', '2026-04-18'),
    ('CP039-04', 'BK039', 'SH010', 'MYBOOKS:CP039-04', 'available', '2025-11-06'),
    ('CP040-01', 'BK040', 'SH010', 'MYBOOKS:CP040-01', 'available', '2026-03-18'),
    ('CP040-02', 'BK040', 'SH010', 'MYBOOKS:CP040-02', 'available', '2026-04-04'),
    ('CP040-03', 'BK040', 'SH010', 'MYBOOKS:CP040-03', 'available', '2026-04-21'),
    ('CP040-04', 'BK040', 'SH010', 'MYBOOKS:CP040-04', 'available', '2025-11-09'),
    ('CP041-01', 'BK041', 'SH011', 'MYBOOKS:CP041-01', 'on_loan', '2026-03-21'),
    ('CP041-02', 'BK041', 'SH011', 'MYBOOKS:CP041-02', 'available', '2026-04-07'),
    ('CP041-03', 'BK041', 'SH011', 'MYBOOKS:CP041-03', 'available', '2026-04-24'),
    ('CP041-04', 'BK041', 'SH011', 'MYBOOKS:CP041-04', 'available', '2025-11-12'),
    ('CP042-01', 'BK042', 'SH011', 'MYBOOKS:CP042-01', 'available', '2026-03-24'),
    ('CP042-02', 'BK042', 'SH011', 'MYBOOKS:CP042-02', 'available', '2026-04-10'),
    ('CP042-03', 'BK042', 'SH011', 'MYBOOKS:CP042-03', 'available', '2026-04-27'),
    ('CP042-04', 'BK042', 'SH011', 'MYBOOKS:CP042-04', 'available', '2025-11-15'),
    ('CP043-01', 'BK043', 'SH011', 'MYBOOKS:CP043-01', 'available', '2026-03-27'),
    ('CP043-02', 'BK043', 'SH011', 'MYBOOKS:CP043-02', 'available', '2026-04-13'),
    ('CP043-03', 'BK043', 'SH011', 'MYBOOKS:CP043-03', 'available', '2025-11-01'),
    ('CP043-04', 'BK043', 'SH011', 'MYBOOKS:CP043-04', 'available', '2025-11-18'),
    ('CP044-01', 'BK044', 'SH011', 'MYBOOKS:CP044-01', 'available', '2026-03-30'),
    ('CP044-02', 'BK044', 'SH011', 'MYBOOKS:CP044-02', 'available', '2026-04-16'),
    ('CP044-03', 'BK044', 'SH011', 'MYBOOKS:CP044-03', 'available', '2025-11-04'),
    ('CP044-04', 'BK044', 'SH011', 'MYBOOKS:CP044-04', 'available', '2025-11-21'),
    ('CP045-01', 'BK045', 'SH012', 'MYBOOKS:CP045-01', 'available', '2026-04-02'),
    ('CP045-02', 'BK045', 'SH012', 'MYBOOKS:CP045-02', 'available', '2026-04-19'),
    ('CP045-03', 'BK045', 'SH012', 'MYBOOKS:CP045-03', 'available', '2025-11-07'),
    ('CP045-04', 'BK045', 'SH012', 'MYBOOKS:CP045-04', 'available', '2025-11-24'),
    ('CP046-01', 'BK046', 'SH012', 'MYBOOKS:CP046-01', 'available', '2026-04-05'),
    ('CP046-02', 'BK046', 'SH012', 'MYBOOKS:CP046-02', 'available', '2026-04-22'),
    ('CP046-03', 'BK046', 'SH012', 'MYBOOKS:CP046-03', 'available', '2025-11-10'),
    ('CP046-04', 'BK046', 'SH012', 'MYBOOKS:CP046-04', 'available', '2025-11-27'),
    ('CP047-01', 'BK047', 'SH012', 'MYBOOKS:CP047-01', 'available', '2026-04-08'),
    ('CP047-02', 'BK047', 'SH012', 'MYBOOKS:CP047-02', 'available', '2026-04-25'),
    ('CP047-03', 'BK047', 'SH012', 'MYBOOKS:CP047-03', 'available', '2025-11-13'),
    ('CP047-04', 'BK047', 'SH012', 'MYBOOKS:CP047-04', 'available', '2025-11-30'),
    ('CP048-01', 'BK048', 'SH012', 'MYBOOKS:CP048-01', 'available', '2026-04-11'),
    ('CP048-02', 'BK048', 'SH012', 'MYBOOKS:CP048-02', 'available', '2026-04-28'),
    ('CP048-03', 'BK048', 'SH012', 'MYBOOKS:CP048-03', 'available', '2025-11-16'),
    ('CP048-04', 'BK048', 'SH012', 'MYBOOKS:CP048-04', 'available', '2025-12-03'),
    ('CP049-01', 'BK049', 'SH013', 'MYBOOKS:CP049-01', 'available', '2026-04-14'),
    ('CP049-02', 'BK049', 'SH013', 'MYBOOKS:CP049-02', 'available', '2025-11-02'),
    ('CP049-03', 'BK049', 'SH013', 'MYBOOKS:CP049-03', 'available', '2025-11-19'),
    ('CP049-04', 'BK049', 'SH013', 'MYBOOKS:CP049-04', 'available', '2025-12-06'),
    ('CP050-01', 'BK050', 'SH013', 'MYBOOKS:CP050-01', 'available', '2026-04-17'),
    ('CP050-02', 'BK050', 'SH013', 'MYBOOKS:CP050-02', 'available', '2025-11-05'),
    ('CP050-03', 'BK050', 'SH013', 'MYBOOKS:CP050-03', 'available', '2025-11-22'),
    ('CP050-04', 'BK050', 'SH013', 'MYBOOKS:CP050-04', 'available', '2025-12-09'),
    ('CP051-01', 'BK051', 'SH013', 'MYBOOKS:CP051-01', 'available', '2026-04-20'),
    ('CP051-02', 'BK051', 'SH013', 'MYBOOKS:CP051-02', 'available', '2025-11-08'),
    ('CP051-03', 'BK051', 'SH013', 'MYBOOKS:CP051-03', 'available', '2025-11-25'),
    ('CP051-04', 'BK051', 'SH013', 'MYBOOKS:CP051-04', 'available', '2025-12-12'),
    ('CP052-01', 'BK052', 'SH013', 'MYBOOKS:CP052-01', 'available', '2026-04-23'),
    ('CP052-02', 'BK052', 'SH013', 'MYBOOKS:CP052-02', 'available', '2025-11-11'),
    ('CP052-03', 'BK052', 'SH013', 'MYBOOKS:CP052-03', 'lost', '2025-11-28'),
    ('CP052-04', 'BK052', 'SH013', 'MYBOOKS:CP052-04', 'available', '2025-12-15'),
    ('CP053-01', 'BK053', 'SH014', 'MYBOOKS:CP053-01', 'available', '2026-04-26'),
    ('CP053-02', 'BK053', 'SH014', 'MYBOOKS:CP053-02', 'available', '2025-11-14'),
    ('CP053-03', 'BK053', 'SH014', 'MYBOOKS:CP053-03', 'available', '2025-12-01'),
    ('CP053-04', 'BK053', 'SH014', 'MYBOOKS:CP053-04', 'available', '2025-12-18'),
    ('CP054-01', 'BK054', 'SH014', 'MYBOOKS:CP054-01', 'available', '2026-04-29'),
    ('CP054-02', 'BK054', 'SH014', 'MYBOOKS:CP054-02', 'available', '2025-11-17'),
    ('CP054-03', 'BK054', 'SH014', 'MYBOOKS:CP054-03', 'available', '2025-12-04'),
    ('CP054-04', 'BK054', 'SH014', 'MYBOOKS:CP054-04', 'available', '2025-12-21'),
    ('CP055-01', 'BK055', 'SH014', 'MYBOOKS:CP055-01', 'available', '2025-11-03'),
    ('CP055-02', 'BK055', 'SH014', 'MYBOOKS:CP055-02', 'available', '2025-11-20'),
    ('CP055-03', 'BK055', 'SH014', 'MYBOOKS:CP055-03', 'available', '2025-12-07'),
    ('CP055-04', 'BK055', 'SH014', 'MYBOOKS:CP055-04', 'available', '2025-12-24'),
    ('CP056-01', 'BK056', 'SH014', 'MYBOOKS:CP056-01', 'available', '2025-11-06'),
    ('CP056-02', 'BK056', 'SH014', 'MYBOOKS:CP056-02', 'available', '2025-11-23'),
    ('CP056-03', 'BK056', 'SH014', 'MYBOOKS:CP056-03', 'available', '2025-12-10'),
    ('CP056-04', 'BK056', 'SH014', 'MYBOOKS:CP056-04', 'available', '2025-12-27'),
    ('CP057-01', 'BK057', 'SH015', 'MYBOOKS:CP057-01', 'available', '2025-11-09'),
    ('CP057-02', 'BK057', 'SH015', 'MYBOOKS:CP057-02', 'available', '2025-11-26'),
    ('CP057-03', 'BK057', 'SH015', 'MYBOOKS:CP057-03', 'available', '2025-12-13'),
    ('CP057-04', 'BK057', 'SH015', 'MYBOOKS:CP057-04', 'available', '2025-12-30'),
    ('CP058-01', 'BK058', 'SH015', 'MYBOOKS:CP058-01', 'available', '2025-11-12'),
    ('CP058-02', 'BK058', 'SH015', 'MYBOOKS:CP058-02', 'available', '2025-11-29'),
    ('CP058-03', 'BK058', 'SH015', 'MYBOOKS:CP058-03', 'available', '2025-12-16'),
    ('CP058-04', 'BK058', 'SH015', 'MYBOOKS:CP058-04', 'available', '2026-01-02'),
    ('CP059-01', 'BK059', 'SH015', 'MYBOOKS:CP059-01', 'available', '2025-11-15'),
    ('CP059-02', 'BK059', 'SH015', 'MYBOOKS:CP059-02', 'available', '2025-12-02'),
    ('CP059-03', 'BK059', 'SH015', 'MYBOOKS:CP059-03', 'available', '2025-12-19'),
    ('CP059-04', 'BK059', 'SH015', 'MYBOOKS:CP059-04', 'available', '2026-01-05'),
    ('CP060-01', 'BK060', 'SH015', 'MYBOOKS:CP060-01', 'available', '2025-11-18'),
    ('CP060-02', 'BK060', 'SH015', 'MYBOOKS:CP060-02', 'available', '2025-12-05'),
    ('CP060-03', 'BK060', 'SH015', 'MYBOOKS:CP060-03', 'available', '2025-12-22'),
    ('CP060-04', 'BK060', 'SH015', 'MYBOOKS:CP060-04', 'available', '2026-01-08');

COMMIT;


-- ============================================================
-- MyBooks_DIGITAL_RESOURCE.sql
-- ============================================================
-- MyBooks MVP: DIGITAL_RESOURCE table and dummy data
-- Run this after BOOK has been created and populated.
-- Select your MyBooks schema before executing.

CREATE TABLE DIGITAL_RESOURCE (
    digital_resource_id VARCHAR(10) PRIMARY KEY,
    book_id VARCHAR(10) NOT NULL,
    resource_type ENUM('ebook') NOT NULL,
    file_format ENUM('EPUB') NOT NULL,
    resource_path VARCHAR(255) NOT NULL UNIQUE,
    licence_limit SMALLINT UNSIGNED NOT NULL DEFAULT 1,
    resource_status ENUM('active') NOT NULL DEFAULT 'active',

    CONSTRAINT chk_digital_resource_licence_limit
        CHECK (licence_limit >= 1),

    CONSTRAINT fk_digital_resource_book
        FOREIGN KEY (book_id)
        REFERENCES BOOK(book_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,

    INDEX idx_digital_resource_book_id (book_id),
    INDEX idx_digital_resource_status (resource_status),
    INDEX idx_digital_resource_type_format (resource_type, file_format)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;

START TRANSACTION;

INSERT INTO DIGITAL_RESOURCE (
    digital_resource_id,
    book_id,
    resource_type,
    file_format,
    resource_path,
    licence_limit,
    resource_status
) VALUES
    ('DR001', 'BK003', 'ebook', 'EPUB', 'assets/digital_resources/9789675492242.epub', 1, 'active'),
    ('DR002', 'BK006', 'ebook', 'EPUB', 'assets/digital_resources/9789887710974.epub', 1, 'active'),
    ('DR003', 'BK010', 'ebook', 'EPUB', 'assets/digital_resources/9780141035796.epub', 1, 'active'),
    ('DR004', 'BK013', 'ebook', 'EPUB', 'assets/digital_resources/9780399590528.epub', 1, 'active'),
    ('DR005', 'BK018', 'ebook', 'EPUB', 'assets/digital_resources/9781800244399.epub', 1, 'active'),
    ('DR006', 'BK022', 'ebook', 'EPUB', 'assets/digital_resources/9781398527539.epub', 1, 'active'),
    ('DR007', 'BK025', 'ebook', 'EPUB', 'assets/digital_resources/9780230293540.epub', 1, 'active'),
    ('DR008', 'BK030', 'ebook', 'EPUB', 'assets/digital_resources/9781408864395.epub', 1, 'active'),
    ('DR009', 'BK034', 'ebook', 'EPUB', 'assets/digital_resources/9780300283259.epub', 1, 'active'),
    ('DR010', 'BK037', 'ebook', 'EPUB', 'assets/digital_resources/9780141036144.epub', 1, 'active'),
    ('DR011', 'BK042', 'ebook', 'EPUB', 'assets/digital_resources/9781838858346.epub', 1, 'active'),
    ('DR012', 'BK046', 'ebook', 'EPUB', 'assets/digital_resources/9781846276842.epub', 1, 'active'),
    ('DR013', 'BK049', 'ebook', 'EPUB', 'assets/digital_resources/9780141041339.epub', 1, 'active'),
    ('DR014', 'BK054', 'ebook', 'EPUB', 'assets/digital_resources/9780140443486.epub', 1, 'active'),
    ('DR015', 'BK058', 'ebook', 'EPUB', 'assets/digital_resources/9780140455113.epub', 1, 'active');

COMMIT;


-- ============================================================
-- MyBooks_SAVED_BOOK.sql
-- ============================================================
-- MyBooks MVP: SAVED_BOOK table and dummy data
-- Run this after APP_USER and BOOK have been created and populated.
-- The Excel sheet is named USER, but this script references your MySQL APP_USER table.
-- Select your MyBooks schema before executing.

CREATE TABLE SAVED_BOOK (
    user_id VARCHAR(10) NOT NULL,
    book_id VARCHAR(10) NOT NULL,
    saved_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    PRIMARY KEY (user_id, book_id),

    CONSTRAINT fk_saved_book_user
        FOREIGN KEY (user_id)
        REFERENCES APP_USER(user_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,

    CONSTRAINT fk_saved_book_book
        FOREIGN KEY (book_id)
        REFERENCES BOOK(book_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,

    INDEX idx_saved_book_book_id (book_id),
    INDEX idx_saved_book_saved_at (saved_at)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;

START TRANSACTION;

INSERT INTO SAVED_BOOK (
    user_id,
    book_id,
    saved_at
) VALUES
    ('USR001', 'BK001', '2026-07-03 09:15:00'),
    ('USR001', 'BK013', '2026-07-06 10:15:00'),
    ('USR001', 'BK025', '2026-07-09 11:15:00'),
    ('USR001', 'BK031', '2026-07-12 12:15:00'),
    ('USR001', 'BK041', '2026-07-15 13:15:00'),
    ('USR001', 'BK045', '2026-07-18 09:15:00'),
    ('USR001', 'BK049', '2026-07-21 10:15:00'),
    ('USR001', 'BK057', '2026-07-24 11:15:00');

COMMIT;


-- ============================================================
-- MyBooks_LOAN_FIXED.sql
-- ============================================================
-- MyBooks MVP: LOAN table and dummy data (MySQL CHECK/FK compatible)
-- Prerequisites: APP_USER, PHYSICAL_COPY, and DIGITAL_RESOURCE
-- must already exist and contain their dummy data.
-- Select your MyBooks schema in MySQL Workbench before running.

CREATE TABLE LOAN (
    loan_id VARCHAR(10) PRIMARY KEY,
    user_id VARCHAR(10) NOT NULL,
    physical_copy_id VARCHAR(10) NULL,
    digital_resource_id VARCHAR(10) NULL,
    loan_type ENUM('digital', 'physical') NOT NULL,
    borrowed_at DATETIME NOT NULL,
    due_at DATETIME NOT NULL,
    returned_at DATETIME NULL,
    loan_status ENUM('active', 'overdue', 'returned') NOT NULL DEFAULT 'active',
    renewal_count TINYINT UNSIGNED NOT NULL DEFAULT 0,

    CONSTRAINT chk_loan_exactly_one_resource
        CHECK (
            (loan_type = 'physical'
             AND physical_copy_id IS NOT NULL
             AND digital_resource_id IS NULL)
            OR
            (loan_type = 'digital'
             AND physical_copy_id IS NULL
             AND digital_resource_id IS NOT NULL)
        ),

    CONSTRAINT chk_loan_due_after_borrowed
        CHECK (due_at > borrowed_at),

    CONSTRAINT chk_loan_returned_after_borrowed
        CHECK (returned_at IS NULL OR returned_at >= borrowed_at),

    CONSTRAINT chk_loan_status_returned_at
        CHECK (
            (loan_status = 'returned' AND returned_at IS NOT NULL)
            OR
            (loan_status IN ('active', 'overdue') AND returned_at IS NULL)
        ),

    CONSTRAINT fk_loan_user
        FOREIGN KEY (user_id)
        REFERENCES APP_USER(user_id),

    CONSTRAINT fk_loan_physical_copy
        FOREIGN KEY (physical_copy_id)
        REFERENCES PHYSICAL_COPY(physical_copy_id),

    CONSTRAINT fk_loan_digital_resource
        FOREIGN KEY (digital_resource_id)
        REFERENCES DIGITAL_RESOURCE(digital_resource_id),

    INDEX idx_loan_user_id (user_id),
    INDEX idx_loan_physical_copy_id (physical_copy_id),
    INDEX idx_loan_digital_resource_id (digital_resource_id),
    INDEX idx_loan_status_due_at (loan_status, due_at),
    INDEX idx_loan_borrowed_at (borrowed_at)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;

START TRANSACTION;

INSERT INTO LOAN (
    loan_id,
    user_id,
    physical_copy_id,
    digital_resource_id,
    loan_type,
    borrowed_at,
    due_at,
    returned_at,
    loan_status,
    renewal_count
) VALUES
    ('LN001', 'USR001', 'CP041-01', NULL, 'physical', '2026-07-25 10:00:00', '2026-08-08 10:00:00', NULL, 'active', 0),
    ('LN002', 'USR001', 'CP014-01', NULL, 'physical', '2026-07-10 14:00:00', '2026-07-24 14:00:00', NULL, 'overdue', 0),
    ('LN003', 'USR001', 'CP037-01', NULL, 'physical', '2026-06-01 11:30:00', '2026-06-15 11:30:00', '2026-06-12 16:20:00', 'returned', 0),
    ('LN004', 'USR001', 'CP023-01', NULL, 'physical', '2026-07-28 09:20:00', '2026-08-11 09:20:00', NULL, 'active', 0),
    ('LN005', 'USR001', NULL, 'DR012', 'digital', '2026-07-30 19:00:00', '2026-08-13 19:00:00', NULL, 'active', 0),
    ('LN006', 'USR001', NULL, 'DR014', 'digital', '2026-07-27 20:15:00', '2026-08-10 20:15:00', NULL, 'active', 0),
    ('LN007', 'USR001', NULL, 'DR010', 'digital', '2026-06-10 08:00:00', '2026-06-24 08:00:00', '2026-06-20 17:45:00', 'returned', 0),
    ('LN008', 'USR001', 'CP026-01', NULL, 'physical', '2026-07-05 13:10:00', '2026-07-19 13:10:00', NULL, 'overdue', 0);

COMMIT;


-- ============================================================
-- MyBooks_READING_PROGRESS.sql
-- ============================================================
-- MyBooks MVP: READING_PROGRESS table and dummy data
-- Prerequisite: LOAN must already exist and contain its dummy data.
-- Select your MyBooks schema before executing.

CREATE TABLE READING_PROGRESS (
    progress_id VARCHAR(10) PRIMARY KEY,
    loan_id VARCHAR(10) NOT NULL UNIQUE,
    progress_percentage DECIMAL(5,2) NOT NULL DEFAULT 0.00,
    last_position VARCHAR(100),
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT chk_reading_progress_percentage
        CHECK (progress_percentage BETWEEN 0.00 AND 100.00),

    CONSTRAINT fk_reading_progress_loan
        FOREIGN KEY (loan_id)
        REFERENCES LOAN(loan_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,

    INDEX idx_reading_progress_updated_at (updated_at)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;

START TRANSACTION;

INSERT INTO READING_PROGRESS (
    progress_id, loan_id, progress_percentage, last_position, updated_at
) VALUES
    ('RP001', 'LN005', 42.50, 'Chapter 6', '2026-08-01 21:10:00'),
    ('RP002', 'LN006', 68.00, 'Book 12', '2026-08-02 08:30:00'),
    ('RP003', 'LN007', 100.00, 'Completed', '2026-06-20 17:40:00');

COMMIT;


-- ============================================================
-- MyBooks_FINE.sql
-- ============================================================
-- MyBooks MVP: FINE table and dummy data
-- Prerequisite: LOAN must already exist and contain its dummy data.
-- Select your MyBooks schema before executing.

CREATE TABLE FINE (
    fine_id VARCHAR(10) PRIMARY KEY,
    loan_id VARCHAR(10) NOT NULL,
    amount DECIMAL(8,2) NOT NULL,
    fine_reason VARCHAR(255) NOT NULL,
    fine_status ENUM('pending', 'paid', 'waived')
        NOT NULL DEFAULT 'pending',
    issued_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    paid_at DATETIME NULL,

    CONSTRAINT chk_fine_amount
        CHECK (amount >= 0.00),

    CONSTRAINT chk_fine_paid_at
        CHECK (
            (fine_status = 'paid' AND paid_at IS NOT NULL)
            OR
            (fine_status IN ('pending', 'waived'))
        ),

    CONSTRAINT fk_fine_loan
        FOREIGN KEY (loan_id)
        REFERENCES LOAN(loan_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,

    INDEX idx_fine_loan_id (loan_id),
    INDEX idx_fine_status (fine_status),
    INDEX idx_fine_issued_at (issued_at)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;

START TRANSACTION;

INSERT INTO FINE (
    fine_id, loan_id, amount, fine_reason,
    fine_status, issued_at, paid_at
) VALUES
    ('FI001', 'LN002', 9.00, 'Book overdue by 9 days', 'pending', '2026-08-02 14:05:00', NULL),
    ('FI002', 'LN008', 14.00, 'Book overdue by 14 days', 'pending', '2026-08-02 13:15:00', NULL);

COMMIT;


-- ============================================================
-- MyBooks_NOTIFICATION.sql
-- ============================================================
-- MyBooks MVP: NOTIFICATION table and dummy data
-- Prerequisites: APP_USER and LOAN must already exist and contain data.
-- loan_id is nullable so future general notifications can exist without a loan.
-- Select your MyBooks schema before executing.

CREATE TABLE NOTIFICATION (
    notification_id VARCHAR(10) PRIMARY KEY,
    user_id VARCHAR(10) NOT NULL,
    loan_id VARCHAR(10) NULL,
    notification_type VARCHAR(30) NOT NULL,
    title VARCHAR(150) NOT NULL,
    message TEXT NOT NULL,
    is_read BOOLEAN NOT NULL DEFAULT FALSE,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_notification_user
        FOREIGN KEY (user_id)
        REFERENCES APP_USER(user_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,

    CONSTRAINT fk_notification_loan
        FOREIGN KEY (loan_id)
        REFERENCES LOAN(loan_id)
        ON UPDATE CASCADE
        ON DELETE SET NULL,

    INDEX idx_notification_user_read (user_id, is_read),
    INDEX idx_notification_loan_id (loan_id),
    INDEX idx_notification_type (notification_type),
    INDEX idx_notification_created_at (created_at)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;

START TRANSACTION;

INSERT INTO NOTIFICATION (
    notification_id, user_id, loan_id, notification_type,
    title, message, is_read, created_at
) VALUES
    ('NT001', 'USR001', 'LN001', 'due_reminder', 'Book due soon', 'The Garden of Evening Mists is due on 8 August 2026.', FALSE, '2026-08-01 09:00:00'),
    ('NT002', 'USR001', 'LN002', 'overdue', 'Book overdue', 'Becoming is overdue. Please return it to stop additional fines.', FALSE, '2026-07-25 09:05:00'),
    ('NT003', 'USR001', 'LN002', 'fine_issued', 'Fine issued', 'A RM9.00 fine was issued for an overdue physical copy.', FALSE, '2026-08-02 14:10:00'),
    ('NT004', 'USR001', 'LN005', 'digital_access', 'Digital loan ready', 'Convenience Store Woman is ready to read in My Library.', TRUE, '2026-07-30 19:01:00'),
    ('NT005', 'USR001', 'LN006', 'progress', 'Continue reading', 'You are 68% through The Analects.', TRUE, '2026-08-02 08:35:00'),
    ('NT006', 'USR001', 'LN008', 'overdue', 'Return required', 'The Malayan Emergency is overdue and has an outstanding fine.', FALSE, '2026-08-02 13:20:00');

COMMIT;


-- ============================================================
-- Final verification
-- ============================================================

SHOW TABLES;

SELECT 'APP_USER' AS table_name, COUNT(*) AS total_rows FROM APP_USER
UNION ALL SELECT 'BOOK', COUNT(*) FROM BOOK
UNION ALL SELECT 'SHELF', COUNT(*) FROM SHELF
UNION ALL SELECT 'PHYSICAL_COPY', COUNT(*) FROM PHYSICAL_COPY
UNION ALL SELECT 'DIGITAL_RESOURCE', COUNT(*) FROM DIGITAL_RESOURCE
UNION ALL SELECT 'SAVED_BOOK', COUNT(*) FROM SAVED_BOOK
UNION ALL SELECT 'LOAN', COUNT(*) FROM LOAN
UNION ALL SELECT 'READING_PROGRESS', COUNT(*) FROM READING_PROGRESS
UNION ALL SELECT 'FINE', COUNT(*) FROM FINE
UNION ALL SELECT 'NOTIFICATION', COUNT(*) FROM NOTIFICATION;

SELECT
    user_id, student_id, full_name, email, account_status, created_at
FROM APP_USER;
