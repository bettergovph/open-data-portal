-- Migration 0005: add CHED Memorandum Orders corpus dataset
-- Adds the public full-text CHED CMO corpus as an Education dataset.

INSERT OR IGNORE INTO publishers (name, website_url) VALUES ('Commission on Higher Education', 'https://ched.gov.ph/');
INSERT OR IGNORE INTO categories (name, description) VALUES ('Education', 'Education statistics and school data');

INSERT INTO datasets (name, description, publisher_id, category_id, tags, size_bytes, latest_version_date, attribution, license, license_url)
SELECT
  'CHED Memorandum Orders Corpus (2000–2026)',
  'Full-text OCR and structured Markdown corpus of 969 Commission on Higher Education (CHED) Memorandum Orders from 2000 to 2026. Includes CMO metadata, official PDF links, rich Markdown, plain text, and Parquet export. PDF binaries are not redistributed; original memoranda remain CHED publications.',
  p.id,
  c.id,
  '["ched", "cmo", "higher-education", "memorandum-orders", "philippines", "legal", "ocr", "markdown"]',
  29874906,
  '2026-12-25',
  '[{"authors": ["Commission on Higher Education (CHED)"], "source_url": "https://legacy.ched.gov.ph/", "attribution_text": "Original CHED Memorandum Orders are publications of the Commission on Higher Education, Republic of the Philippines. Metadata and OCR/Markdown compilation are released under CC0 1.0; source PDFs are not redistributed by this dataset.", "license": "CC0 1.0", "license_url": "https://creativecommons.org/publicdomain/zero/1.0/"}]',
  'CC0 1.0',
  'https://creativecommons.org/publicdomain/zero/1.0/'
FROM publishers p, categories c
WHERE p.name = 'Commission on Higher Education' AND c.name = 'Education'
  AND NOT EXISTS (SELECT 1 FROM datasets WHERE name = 'CHED Memorandum Orders Corpus (2000–2026)');

INSERT INTO resources (dataset_id, name, description, mime_type, size_bytes, download_url, source_url)
SELECT d.id,
  'CHED CMO Corpus Parquet (969 CMOs)',
  'Parquet export with one row per CMO and columns for metadata, Markdown content, and plain text.',
  'application/vnd.apache.parquet',
  19828900,
  'https://forge.kuyacarlo.dev/kuyacarlo/ched-cmo-search/raw/branch/dataset-export/dataset/ched_cmos.parquet',
  'https://forge.kuyacarlo.dev/kuyacarlo/ched-cmo-search/src/branch/dataset-export/dataset'
FROM datasets d WHERE d.name = 'CHED Memorandum Orders Corpus (2000–2026)'
  AND NOT EXISTS (SELECT 1 FROM resources r WHERE r.dataset_id = d.id AND r.name = 'CHED CMO Corpus Parquet (969 CMOs)');

INSERT INTO resources (dataset_id, name, description, mime_type, size_bytes, download_url, source_url)
SELECT d.id,
  'CHED CMO Corpus Markdown archive (969 files)',
  'Compressed archive of all 969 rich Markdown CMO documents under downloads/<year>/ paths.',
  'application/gzip',
  9313099,
  'https://forge.kuyacarlo.dev/kuyacarlo/ched-cmo-search/raw/branch/dataset-export/dataset/markdown.tar.gz',
  'https://forge.kuyacarlo.dev/kuyacarlo/ched-cmo-search/src/branch/dataset-export/dataset'
FROM datasets d WHERE d.name = 'CHED Memorandum Orders Corpus (2000–2026)'
  AND NOT EXISTS (SELECT 1 FROM resources r WHERE r.dataset_id = d.id AND r.name = 'CHED CMO Corpus Markdown archive (969 files)');

INSERT INTO resources (dataset_id, name, description, mime_type, size_bytes, download_url, source_url)
SELECT d.id,
  'CHED CMO metadata CSV',
  'CMO metadata index in CSV format with year, CMO number, title, category, URL, page count, and download flags.',
  'text/csv',
  289315,
  'https://forge.kuyacarlo.dev/kuyacarlo/ched-cmo-search/raw/branch/dataset-export/dataset/metadata/cmo_index.csv',
  'https://forge.kuyacarlo.dev/kuyacarlo/ched-cmo-search/src/branch/dataset-export/dataset'
FROM datasets d WHERE d.name = 'CHED Memorandum Orders Corpus (2000–2026)'
  AND NOT EXISTS (SELECT 1 FROM resources r WHERE r.dataset_id = d.id AND r.name = 'CHED CMO metadata CSV');

INSERT INTO resources (dataset_id, name, description, mime_type, size_bytes, download_url, source_url)
SELECT d.id,
  'CHED CMO metadata JSONL',
  'CMO metadata index in JSON Lines format with the same fields as the CSV.',
  'application/x-ndjson',
  443592,
  'https://forge.kuyacarlo.dev/kuyacarlo/ched-cmo-search/raw/branch/dataset-export/dataset/metadata/cmo_index.jsonl',
  'https://forge.kuyacarlo.dev/kuyacarlo/ched-cmo-search/src/branch/dataset-export/dataset'
FROM datasets d WHERE d.name = 'CHED Memorandum Orders Corpus (2000–2026)'
  AND NOT EXISTS (SELECT 1 FROM resources r WHERE r.dataset_id = d.id AND r.name = 'CHED CMO metadata JSONL');
