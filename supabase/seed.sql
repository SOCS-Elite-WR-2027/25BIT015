-- Seed core categories and 14 Tamil festivals into Supabase.
-- Safe to re-run (uses ON CONFLICT DO NOTHING).

insert into public.festival_categories (id, slug, name_en, name_ta, description, icon, sort_order) values
  ('religious', 'religious', 'Religious', 'மதம்', 'Poojas, temple festivals and devotional observances.', 'temple', 1),
  ('harvest', 'harvest', 'Harvest', 'அறுவடை', 'Thanksgiving for the crop, the rain and the land.', 'agriculture', 2),
  ('traditional', 'traditional', 'Traditional', 'பாரம்பரியம்', 'Customs that mark the Tamil calendar and family life.', 'celebration', 3),
  ('seasonal', 'seasonal', 'Seasonal', 'பருவகாலம்', 'Observances tied to rivers, monsoon and the seasons.', 'season', 4),
  ('cultural', 'cultural', 'Cultural', 'கலாச்சாரம்', 'Arts, music, dance and community celebration.', 'palette', 5),
  ('regional', 'regional', 'Regional', 'பிராந்தியம்', 'Celebrations famous in a particular district or region.', 'map', 6)
on conflict (id) do nothing;

insert into public.festivals (id, category_id, slug, name_en, name_ta, short_description, region, is_featured, approx_month, approx_day, date_label) values
  ('pong', 'harvest', 'pongal', 'Pongal', 'பொங்கல்', 'The four-day Tamil harvest festival of thanksgiving to the Sun, the rain and the land.', 'Tamil Nadu', true, 1, 15, '14 - 17 January 2026'),
  ('thaipoosam', 'religious', 'thaipoosam', 'Thai Poosam', 'தைப்பூசம்', 'The day Lord Murugan received the divine spear from his parents.', 'Tamil Nadu', false, 1, 31, 'approx. 31 January 2026'),
  ('tamilnewyear', 'traditional', 'tamil-new-year', 'Tamil New Year', 'தமிழ்ப் புத்தாண்டு', 'Chithirai 1 marks the first day of the Tamil calendar year.', 'Tamil Nadu', true, 4, 14, '14 April 2026'),
  ('chithirai', 'cultural', 'chithirai-thiruvizha', 'Chithirai Thiruvizha', 'சித்திரைத் திருவிழா', 'Madurai ten-day temple festival featuring Meenakshi Thirukalyanam.', 'Madurai', false, 4, 14, 'mid-April 2026 (approx.)'),
  ('adiperukku', 'seasonal', 'aadi-perukku', 'Aadi Perukku', 'ஆடிப்பெருக்கு', 'River festival on Aadi 18 honouring life-giving monsoon waters.', 'Kaveri basin', false, 8, 2, 'Aadi 18 - approx. 2 August 2026'),
  ('adipooram', 'religious', 'aadi-pooram', 'Aadi Pooram', 'ஆடிப்பூரம்', 'The day of Goddess Andal, celebrated with flowers and bangles.', 'Tamil Nadu', false, 8, 4, 'Aadi 20 - approx. 4 August 2026'),
  ('vinayagar', 'religious', 'vinayagar-chaturthi', 'Vinayagar Chaturthi', 'விநாயகர் சதுர்த்தி', 'Birthday of Lord Ganesha observed with clay idols and kozhukattai.', 'Tamil Nadu', true, 8, 16, 'approx. 16 August 2026'),
  ('krishna', 'religious', 'krishna-jayanthi', 'Krishna Jayanthi', 'கிருஷ்ண ஜெயந்தி', 'Birthday of Lord Krishna marked with tiny footprints and seedai.', 'Tamil Nadu', false, 9, 4, 'approx. 4 September 2026'),
  ('navaratri', 'cultural', 'navaratri', 'Navaratri', 'நவராத்திரி', 'Nine nights honouring Durga, Lakshmi and Saraswati with Golu displays.', 'Tamil Nadu', true, 10, 11, 'approx. 11 - 19 October 2026'),
  ('saraswati', 'traditional', 'saraswati-pooja', 'Saraswati Pooja', 'சரஸ்வதி பூஜை', 'Ninth day of Navaratri honouring learning, books and tools.', 'Tamil Nadu', false, 10, 19, 'approx. 19 October 2026'),
  ('vijayadashami', 'traditional', 'vijayadashami', 'Vijayadashami', 'விஜயதசமி', 'Auspicious tenth day for victory and beginning new learning.', 'Tamil Nadu', false, 10, 20, 'approx. 20 October 2026'),
  ('deepavali', 'cultural', 'deepavali', 'Deepavali', 'தீபாவளி', 'Festival of lights with dawn oil baths, new clothes and sweets.', 'Tamil Nadu', true, 11, 8, 'approx. 8 November 2026'),
  ('karthigai', 'seasonal', 'karthigai-deepam', 'Karthigai Deepam', 'கார்த்திகை தீபம்', 'Ancient Tamil festival of lamps lit across homes and Thiruvannamalai.', 'Tamil Nadu', true, 11, 24, 'approx. 24 November 2026'),
  ('vaikunta', 'regional', 'vaikunta-ekadasi', 'Vaikunta Ekadasi', 'வைகுண்ட ஏகாதசி', 'Sacred Margazhi day opening the Paramapada Vasal at Vishnu temples.', 'Srirangam & Tamil Nadu', false, 12, 20, 'approx. 20 December 2026')
on conflict (id) do nothing;
