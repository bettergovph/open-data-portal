-- Migration 0006: add LTFRB public utility vehicle routes dataset
-- Adds the LTFRB PUV route snapshot (Parquet + GeoJSON) as a Transportation dataset.

INSERT OR IGNORE INTO publishers (name, website_url)
VALUES ('Land Transportation Franchising and Regulatory Board (LTFRB)', 'https://ltfrb.gov.ph/');

INSERT OR IGNORE INTO categories (name, description)
VALUES ('Transportation', 'Transportation infrastructure and traffic data');

INSERT INTO datasets (name, description, publisher_id, category_id, tags, size_bytes, latest_version_date, attribution, license, license_url)
SELECT
  'LTFRB Public Utility Vehicle Routes (Philippines)',
  'Snapshot of 6,502 public-utility-vehicle route records published by the Philippine Land Transportation Franchising and Regulatory Board (LTFRB): route name, region, PUV type (PUJ or UVX), regulatory status, consolidated-entity flags, parsed terminals, plus OpenStreetMap-derived endpoint coordinates and OSRM road geometry where available. Snapshot 2026-12-25. Convenience compilation, not an official LTFRB publication; LTFRB publishes route names and regulatory status only, with no stops, fares, schedules, or official alignments.',
  p.id,
  c.id,
  '["ltfrb","public-transit","puv","routes","transportation","philippines","geojson","parquet","geospatial","openstreetmap"]',
  21354663,
  '2026-12-25',
  '[{"authors": ["Land Transportation Franchising and Regulatory Board (LTFRB)"], "source_url": "https://ltfrb.gov.ph/routes-with-consolidated-entities/", "attribution_text": "Route records parsed from the LTFRB List of Routes with or without Consolidated Entities (PUJ/UVX, with and without consolidated entities; 17 regions). LTFRB publishes route names and regulatory status only. This dataset is a convenience compilation and is not endorsed by LTFRB.", "license": "Public Domain", "license_url": null}, {"authors": ["OpenStreetMap contributors"], "source_url": "https://www.openstreetmap.org/", "attribution_text": "Terminal coordinates geocoded via OpenStreetMap Nominatim and road geometry estimated with OSRM using OpenStreetMap data. OpenStreetMap data is (c) OpenStreetMap contributors and available under the Open Database License (ODbL) 1.0.", "license": "Open Database License (ODC-ODbL)", "license_url": "https://opendatacommons.org/licenses/odbl/1-0/"}, {"authors": ["kuyacarlo"], "source_url": "https://github.com/kuyacarlo/ltfrb-routes-map", "attribution_text": "Parsed, consolidated, geocoded, and published as a community compilation; pipeline code is MIT-licensed and the live map is at https://ltfrb.kuyacarlo.dev.", "license": "MIT", "license_url": "https://opensource.org/licenses/MIT"}]',
  'Open Database License (ODC-ODbL)',
  'https://opendatacommons.org/licenses/odbl/1-0/'
FROM publishers p, categories c
WHERE p.name = 'Land Transportation Franchising and Regulatory Board (LTFRB)' AND c.name = 'Transportation'
  AND NOT EXISTS (SELECT 1 FROM datasets WHERE name = 'LTFRB Public Utility Vehicle Routes (Philippines)');

INSERT INTO resources (dataset_id, name, description, mime_type, size_bytes, download_url, source_url)
SELECT d.id,
  'LTFRB PUV Routes Parquet (6,502 routes)',
  'One row per route flattened for analysis, with route metadata, parsed terminals, endpoint resolution status, resolved coordinates, and geometry flags.',
  'application/vnd.apache.parquet',
  365015,
  'https://huggingface.co/datasets/kuyacarlo/ltfrb-routes-map/resolve/main/data/routes.parquet',
  'https://huggingface.co/datasets/kuyacarlo/ltfrb-routes-map'
FROM datasets d WHERE d.name = 'LTFRB Public Utility Vehicle Routes (Philippines)'
  AND NOT EXISTS (SELECT 1 FROM resources r WHERE r.dataset_id = d.id AND r.name = 'LTFRB PUV Routes Parquet (6,502 routes)');

INSERT INTO resources (dataset_id, name, description, mime_type, size_bytes, download_url, source_url)
SELECT d.id,
  'LTFRB PUV Routes GeoJSON (6,502 features)',
  'One Feature per route; LineString geometry where OSRM road geometry exists (2,184 routes), null geometry otherwise. Straight-line fallbacks are never published.',
  'application/geo+json',
  16216671,
  'https://huggingface.co/datasets/kuyacarlo/ltfrb-routes-map/resolve/main/data/routes.geojson',
  'https://huggingface.co/datasets/kuyacarlo/ltfrb-routes-map'
FROM datasets d WHERE d.name = 'LTFRB Public Utility Vehicle Routes (Philippines)'
  AND NOT EXISTS (SELECT 1 FROM resources r WHERE r.dataset_id = d.id AND r.name = 'LTFRB PUV Routes GeoJSON (6,502 features)');

INSERT INTO resources (dataset_id, name, description, mime_type, size_bytes, download_url, source_url)
SELECT d.id,
  'LTFRB Route Endpoints GeoJSON (8,215 resolved points)',
  'One Point Feature per resolved origin or destination with status (7,146 geocoded, 1,069 city_estimate), confidence, OSM id, and override/alias provenance. Unresolved endpoints are omitted.',
  'application/geo+json',
  4772977,
  'https://huggingface.co/datasets/kuyacarlo/ltfrb-routes-map/resolve/main/data/endpoints.geojson',
  'https://huggingface.co/datasets/kuyacarlo/ltfrb-routes-map'
FROM datasets d WHERE d.name = 'LTFRB Public Utility Vehicle Routes (Philippines)'
  AND NOT EXISTS (SELECT 1 FROM resources r WHERE r.dataset_id = d.id AND r.name = 'LTFRB Route Endpoints GeoJSON (8,215 resolved points)');
