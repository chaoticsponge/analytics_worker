-- Long-term totals: page views per city per month. No IP, visitor, page or exact time.
CREATE TABLE IF NOT EXISTS city_views (
  month TEXT NOT NULL,               -- e.g. '2026-12'
  country TEXT NOT NULL,             -- two-letter country code
  region TEXT NOT NULL,              -- state or region, '' when unknown
  city TEXT NOT NULL,
  lat REAL,                          -- the city's position, rounded to 0.1 degree
  lon REAL,
  views INTEGER NOT NULL,
  PRIMARY KEY (month, country, region, city)
) WITHOUT ROWID;

-- Start from the cities already stored on older records, leaving out known bots.
INSERT INTO city_views (month, country, region, city, views)
SELECT strftime('%Y-%m', ts / 1000, 'unixepoch'), country, '', TRIM(city), COUNT(*)
FROM analytics
WHERE type = 'page_view' AND country GLOB '[A-Z][A-Z]' AND country <> 'XX'
  AND COALESCE(device_type, '') <> 'bot' AND bot_name IS NULL
  AND LOWER(COALESCE(user_agent, '')) NOT GLOB '*bot*'
  AND LOWER(COALESCE(user_agent, '')) NOT GLOB '*crawl*'
  AND LOWER(COALESCE(user_agent, '')) NOT GLOB '*spider*'
  AND LOWER(COALESCE(user_agent, '')) NOT GLOB '*headless*'
  AND TRIM(COALESCE(city, '')) <> '' AND LENGTH(city) <= 80
GROUP BY 1, 2, 4;
