INSERT INTO translations (language_code, translation_key, translation_value) VALUES 
('th', 'form_duration', 'ระยะเวลา'),
('en', 'form_duration', 'Duration'),
('zh', 'form_duration', '时长'),
('ko', 'form_duration', '소요 시간'),
('ja', 'form_duration', '所要時間'),

('th', 'opt_duration', 'เลือกระยะเวลา...'),
('en', 'opt_duration', 'Select duration...'),
('zh', 'opt_duration', '选择时长...'),
('ko', 'opt_duration', '시간 선택...'),
('ja', 'opt_duration', '時間を選択...'),

('th', 'opt_30min', '30 นาที'),
('en', 'opt_30min', '30 minutes'),
('zh', 'opt_30min', '30 分钟'),
('ko', 'opt_30min', '30분'),
('ja', 'opt_30min', '30分'),

('th', 'opt_1hr', '1 ชั่วโมง'),
('en', 'opt_1hr', '1 hour'),
('zh', 'opt_1hr', '1 小时'),
('ko', 'opt_1hr', '1시간'),
('ja', 'opt_1hr', '1時間'),

('th', 'opt_1hr30min', '1 ชั่วโมง 30 นาที'),
('en', 'opt_1hr30min', '1 hour 30 mins'),
('zh', 'opt_1hr30min', '1.5 小时'),
('ko', 'opt_1hr30min', '1시간 30분'),
('ja', 'opt_1hr30min', '1時間30分'),

('th', 'opt_2hr', '2 ชั่วโมง'),
('en', 'opt_2hr', '2 hours'),
('zh', 'opt_2hr', '2 小时'),
('ko', 'opt_2hr', '2시간'),
('ja', 'opt_2hr', '2時間'),

('th', 'form_pax', 'จำนวนคน'),
('en', 'form_pax', 'Number of people'),
('zh', 'form_pax', '人数'),
('ko', 'form_pax', '인원수'),
('ja', 'form_pax', '人数'),

('th', 'opt_pax', 'เลือกจำนวนคน...'),
('en', 'opt_pax', 'Select number of people...'),
('zh', 'opt_pax', '选择人数...'),
('ko', 'opt_pax', '인원 선택...'),
('ja', 'opt_pax', '人数を選択...'),

('th', 'opt_pax_1', '1 ท่าน'),
('en', 'opt_pax_1', '1 person'),
('zh', 'opt_pax_1', '1 人'),
('ko', 'opt_pax_1', '1명'),
('ja', 'opt_pax_1', '1名'),

('th', 'opt_pax_2', '2 ท่าน'),
('en', 'opt_pax_2', '2 people'),
('zh', 'opt_pax_2', '2 人'),
('ko', 'opt_pax_2', '2명'),
('ja', 'opt_pax_2', '2名'),

('th', 'opt_pax_3', '3 ท่าน'),
('en', 'opt_pax_3', '3 people'),
('zh', 'opt_pax_3', '3 人'),
('ko', 'opt_pax_3', '3명'),
('ja', 'opt_pax_3', '3名'),

('th', 'opt_pax_4', '4 ท่าน'),
('en', 'opt_pax_4', '4 people'),
('zh', 'opt_pax_4', '4 人'),
('ko', 'opt_pax_4', '4명'),
('ja', 'opt_pax_4', '4名'),

('th', 'opt_pax_5', '5 ท่านขึ้นไป'),
('en', 'opt_pax_5', '5 or more people'),
('zh', 'opt_pax_5', '5 人或以上'),
('ko', 'opt_pax_5', '5명 이상'),
('ja', 'opt_pax_5', '5名以上'),

('th', 'opt_time', 'เลือกเวลา...'),
('en', 'opt_time', 'Select time...'),
('zh', 'opt_time', '选择时间...'),
('ko', 'opt_time', '시간 선택...'),
('ja', 'opt_time', '時間を選択...')
ON CONFLICT (language_code, translation_key) 
DO UPDATE SET translation_value = EXCLUDED.translation_value;
