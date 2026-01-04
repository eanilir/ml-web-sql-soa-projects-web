USE RealEstateDB;

INSERT INTO categories (category_name, description) VALUES
('Residential', 'Konut amaçlı binalar'),
('Commercial', 'Ticari binalar'),
('Mixed Use', 'Karma kullanımlı binalar')
;

INSERT INTO cities (city_name, plate_code, region) VALUES
('New York', 1, 'Northeast')
;

INSERT INTO districts (district_name, city_id, population) VALUES
('MidtownWest', (SELECT city_id FROM cities WHERE city_name = 'New York'), 50000)
;

INSERT INTO users (username, email, password_hash, full_name, phone, role, is_active) VALUES
('admin', 'admin@realestate.com', '123', 'System Admin', '+1 555 111 1111', 'Admin', true),
('user', 'user@realestate.com', '123', 'Normal User', '+1 555 222 2222', 'User', true)
;

INSERT INTO properties (title, description, category_id, city_id, district_id, address, price, area_sqm, room_count, bathroom_count, floor_number, building_age, has_parking, has_elevator, status, owner_id, region, residential_units, total_units, age, bina_kategorisi, vergi_sinifi) VALUES
(
    'MidtownWest Residential Building',
    'Residential building in MidtownWest area',
    (SELECT category_id FROM categories WHERE category_name = 'Residential'),
    (SELECT city_id FROM cities WHERE city_name = 'New York'),
    (SELECT district_id FROM districts WHERE district_name = 'MidtownWest'),
    'MidtownWest, New York',
    500000,
    100,
    2,
    1,
    5,
    18,
    true,
    true,
    'Active',
    (SELECT user_id FROM users WHERE username = 'admin'),
    'MidtownWest',
    0.0,
    1.0,
    18.0,
    'H3',
    '4'
),
(
    'MidtownWest Commercial Property',
    'Commercial property in MidtownWest',
    (SELECT category_id FROM categories WHERE category_name = 'Commercial'),
    (SELECT city_id FROM cities WHERE city_name = 'New York'),
    (SELECT district_id FROM districts WHERE district_name = 'MidtownWest'),
    'MidtownWest, New York',
    3000000,
    200,
    NULL,
    2,
    10,
    62,
    true,
    true,
    'Active',
    (SELECT user_id FROM users WHERE username = 'admin'),
    'MidtownWest',
    0.0,
    1.0,
    62.0,
    'D4',
    '0'
);

INSERT INTO appointments (property_id, user_id, appointment_date, status, notes) VALUES
(1, (SELECT user_id FROM users WHERE username = 'user'), DATE_ADD(NOW(), INTERVAL 2 DAY), 'Confirmed', 'Meeting at 14:00'),
(2, (SELECT user_id FROM users WHERE username = 'user'), DATE_ADD(NOW(), INTERVAL 5 DAY), 'Pending', NULL);

UPDATE properties SET view_count = 45 WHERE property_id = 1;
UPDATE properties SET view_count = 28 WHERE property_id = 2;
