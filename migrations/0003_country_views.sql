-- Long-term totals: page views per country per month. No IP, visitor, page or exact time.
CREATE TABLE IF NOT EXISTS country_views (
  month TEXT NOT NULL,               -- e.g. '2026-12'
  country TEXT NOT NULL,             -- two-letter country code
  views INTEGER NOT NULL,
  PRIMARY KEY (month, country)
) WITHOUT ROWID;

-- Start from the country codes already stored on older records, leaving out known bots.
INSERT INTO country_views (month, country, views)
SELECT strftime('%Y-%m', ts / 1000, 'unixepoch'), country, COUNT(*)
FROM analytics
WHERE type = 'page_view' AND country GLOB '[A-Z][A-Z]' AND country <> 'XX'
  AND COALESCE(device_type, '') <> 'bot' AND bot_name IS NULL
  AND LOWER(COALESCE(user_agent, '')) NOT GLOB '*bot*'
  AND LOWER(COALESCE(user_agent, '')) NOT GLOB '*crawl*'
  AND LOWER(COALESCE(user_agent, '')) NOT GLOB '*spider*'
  AND LOWER(COALESCE(user_agent, '')) NOT GLOB '*headless*'
GROUP BY 1, 2;
