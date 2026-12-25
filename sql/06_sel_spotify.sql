-- 06 · sel_spotify: enllaços comprovats a Spotify
-- Wikidata no té enllaços a Spotify. Aquesta taula guarda els que s'han comprovat a mà, un per sardana.

CREATE OR REPLACE TABLE sel_spotify AS
SELECT * FROM VALUES
  ('Q3212717', 'https://open.spotify.com/track/7CjQ4VkMbQE5fuPsdCCDTI'),
  ('Q116023982', 'https://open.spotify.com/track/4DhrFnMKXiV7aM62BVSLKV'),
  ('Q29458851', 'https://open.spotify.com/track/7z1Fz65TThC7RIQ8HJeRoV'),
  ('Q115984999', 'https://open.spotify.com/track/0KElrcwQn2WVSHnTwtPlkG'),
  ('Q115989184', 'https://open.spotify.com/track/7xmpeoyy4h3H5BmNlD7bal'),
  ('Q116024019', 'https://open.spotify.com/track/36OAMJ1D7riEEZAsC0twxt'),
  ('Q115983309', 'https://open.spotify.com/track/1dpAOvqNxmcJLegrPGHzgK'),
  ('Q115988913', 'https://open.spotify.com/track/5zpfPpSyJh0IzYsVyOBT0m'),
  ('Q115988801', 'https://open.spotify.com/track/0QNgsuQnpfoN7z5dgoCycX'),
  ('Q116024013', 'https://open.spotify.com/track/2kEYasfcJblJBj4MgsLCaD'),
  ('Q116024005', 'https://open.spotify.com/track/0d1VJuGUjmvsVjGrHMXP6T'),
  ('Q115983565', 'https://open.spotify.com/track/0iI6O70jYl4xuRgkuZgvvz'),
  ('Q116024040', 'https://open.spotify.com/track/4yf0Ja8mV2CuEWjbgV3VRc'),
  ('Q141187532', 'https://open.spotify.com/track/1xY4rGjn8U03B3ivIBcNp3'),
  ('Q115989111', 'https://open.spotify.com/track/39o2BXx4z6lYrnVkBlv6Xr'),
  ('Q115983386', 'https://open.spotify.com/track/2b78NPedWv6BGTjURjwFlH'),
  ('Q20876218', 'https://open.spotify.com/track/30rRf4RlggfkxlngmFDb48'),
  ('Q115988862', 'https://open.spotify.com/track/6jQaF3kFsoihtB1SGezG32'),
  ('Q115988860', 'https://open.spotify.com/track/2c9ceHhhsHOyx1VvPOJsRD'),
  ('Q115985019', 'https://open.spotify.com/track/6V7xOLJtANdra4ftQfXnPV'),
  ('Q24084535', 'https://open.spotify.com/track/3LlThFe4dKQXJVNeODGQ0I'),
  ('Q116014602', 'https://open.spotify.com/track/2i2QyKFAEeH5M6HUrm1mHC'),
  ('Q46125652', 'https://open.spotify.com/track/2i2QyKFAEeH5M6HUrm1mHC'),
  ('Q116011870', 'https://open.spotify.com/track/0IagH7u0sru7lnxUuRnA3n')
AS t(sardana_id, url_spotify)
