CREATE DATABASE IF NOT EXISTS RealEstateDB;
USE RealEstateDB;

DROP TABLE IF EXISTS appointments;
DROP TABLE IF EXISTS properties;
DROP TABLE IF EXISTS districts;
DROP TABLE IF EXISTS cities;
DROP TABLE IF EXISTS categories;
DROP TABLE IF EXISTS users;

CREATE TABLE users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    email VARCHAR(100) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    phone VARCHAR(20),
    role VARCHAR(20) NOT NULL DEFAULT 'User',
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    last_login TIMESTAMP NULL,
    CONSTRAINT chk_user_role CHECK (role IN ('Admin', 'User')),
    CONSTRAINT chk_email_format CHECK (email REGEXP '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$'),
    CONSTRAINT chk_phone_format CHECK (phone IS NULL OR phone REGEXP '^[0-9\\+\\(\\)\\-\\s]+$')
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX idx_users_username ON users(username);
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_role ON users(role);

CREATE TABLE categories (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(50) NOT NULL UNIQUE,
    description TEXT,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_category_name UNIQUE(category_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX idx_categories_name ON categories(category_name);

CREATE TABLE cities (
    city_id INT AUTO_INCREMENT PRIMARY KEY,
    city_name VARCHAR(50) NOT NULL UNIQUE,
    plate_code INT NOT NULL UNIQUE,
    region VARCHAR(50),
    CONSTRAINT chk_plate_code CHECK (plate_code BETWEEN 1 AND 81)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX idx_cities_name ON cities(city_name);
CREATE INDEX idx_cities_plate ON cities(plate_code);

CREATE TABLE districts (
    district_id INT AUTO_INCREMENT PRIMARY KEY,
    district_name VARCHAR(50) NOT NULL,
    city_id INT NOT NULL,
    population INT,
    CONSTRAINT fk_district_city 
        FOREIGN KEY (city_id) 
        REFERENCES cities(city_id) 
        ON DELETE CASCADE 
        ON UPDATE CASCADE,
    CONSTRAINT uq_district_city UNIQUE(city_id, district_name),
    CONSTRAINT chk_population CHECK (population IS NULL OR population >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX idx_districts_name ON districts(district_name);
CREATE INDEX idx_districts_city ON districts(city_id);

CREATE TABLE properties (
    property_id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(200) NOT NULL,
    description TEXT,
    category_id INT NOT NULL,
    city_id INT NOT NULL,
    district_id INT NOT NULL,
    address TEXT,
    price DECIMAL(15,2) NOT NULL,
    area_sqm DECIMAL(10,2),
    room_count INT,
    bathroom_count INT,
    floor_number INT,
    building_age INT,
    has_parking BOOLEAN DEFAULT FALSE,
    has_elevator BOOLEAN DEFAULT FALSE,
    status VARCHAR(20) NOT NULL DEFAULT 'Active',
    owner_id INT NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    view_count INT NOT NULL DEFAULT 0,
    region VARCHAR(100),
    residential_units FLOAT,
    total_units FLOAT,
    age FLOAT,
    bina_kategorisi VARCHAR(50),
    vergi_sinifi VARCHAR(50),
    CONSTRAINT fk_property_category 
        FOREIGN KEY (category_id) 
        REFERENCES categories(category_id) 
        ON DELETE RESTRICT 
        ON UPDATE CASCADE,
    CONSTRAINT fk_property_city 
        FOREIGN KEY (city_id) 
        REFERENCES cities(city_id) 
        ON DELETE RESTRICT 
        ON UPDATE CASCADE,
    CONSTRAINT fk_property_district 
        FOREIGN KEY (district_id) 
        REFERENCES districts(district_id) 
        ON DELETE RESTRICT 
        ON UPDATE CASCADE,
    CONSTRAINT fk_property_owner 
        FOREIGN KEY (owner_id) 
        REFERENCES users(user_id) 
        ON DELETE CASCADE 
        ON UPDATE CASCADE,
    CONSTRAINT chk_price CHECK (price > 0),
    CONSTRAINT chk_area CHECK (area_sqm IS NULL OR area_sqm > 0),
    CONSTRAINT chk_room_count CHECK (room_count IS NULL OR room_count > 0),
    CONSTRAINT chk_building_age CHECK (building_age IS NULL OR building_age >= 0),
    CONSTRAINT chk_property_status CHECK (status IN ('Active', 'Sold', 'Rented', 'Inactive'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX idx_properties_category ON properties(category_id);
CREATE INDEX idx_properties_city ON properties(city_id);
CREATE INDEX idx_properties_district ON properties(district_id);
CREATE INDEX idx_properties_price ON properties(price);
CREATE INDEX idx_properties_status ON properties(status);
CREATE INDEX idx_properties_owner ON properties(owner_id);
CREATE INDEX idx_properties_created ON properties(created_at DESC);
CREATE INDEX idx_properties_location_category ON properties(city_id, district_id, category_id);
CREATE FULLTEXT INDEX idx_properties_title_search ON properties(title);
CREATE FULLTEXT INDEX idx_properties_desc_search ON properties(description);

CREATE TABLE appointments (
    appointment_id INT AUTO_INCREMENT PRIMARY KEY,
    property_id INT NOT NULL,
    user_id INT NOT NULL,
    appointment_date TIMESTAMP NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'Pending',
    notes TEXT,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_appointment_property 
        FOREIGN KEY (property_id) 
        REFERENCES properties(property_id) 
        ON DELETE CASCADE 
        ON UPDATE CASCADE,
    CONSTRAINT fk_appointment_user 
        FOREIGN KEY (user_id) 
        REFERENCES users(user_id) 
        ON DELETE CASCADE 
        ON UPDATE CASCADE,
    CONSTRAINT chk_appointment_date CHECK (appointment_date > created_at),
    CONSTRAINT chk_appointment_status CHECK (status IN ('Pending', 'Confirmed', 'Cancelled', 'Completed'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX idx_appointments_property ON appointments(property_id);
CREATE INDEX idx_appointments_user ON appointments(user_id);
CREATE INDEX idx_appointments_date ON appointments(appointment_date);
CREATE INDEX idx_appointments_status ON appointments(status);

DELIMITER //

DROP PROCEDURE IF EXISTS sp_add_property//
DROP PROCEDURE IF EXISTS sp_update_appointment_status//

CREATE PROCEDURE sp_add_property(
    IN p_title VARCHAR(200),
    IN p_description TEXT,
    IN p_category_id INT,
    IN p_city_id INT,
    IN p_district_id INT,
    IN p_address TEXT,
    IN p_price DECIMAL(15,2),
    IN p_area_sqm DECIMAL(10,2),
    IN p_room_count INT,
    IN p_bathroom_count INT,
    IN p_floor_number INT,
    IN p_building_age INT,
    IN p_has_parking BOOLEAN,
    IN p_has_elevator BOOLEAN,
    IN p_owner_id INT,
    OUT new_property_id INT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;
    
    START TRANSACTION;
    
    IF NOT EXISTS (SELECT 1 FROM users WHERE user_id = p_owner_id) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Kullanıcı bulunamadı';
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM categories WHERE category_id = p_category_id) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Kategori bulunamadı';
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM cities WHERE city_id = p_city_id) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Şehir bulunamadı';
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM districts WHERE district_id = p_district_id AND city_id = p_city_id) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'İlçe bulunamadı veya şehir ile eşleşmiyor';
    END IF;
    
    INSERT INTO properties (
        title, description, category_id, city_id, district_id, 
        address, price, area_sqm, room_count, bathroom_count,
        floor_number, building_age, has_parking, has_elevator, 
        owner_id, status
    ) VALUES (
        p_title, p_description, p_category_id, p_city_id, p_district_id,
        p_address, p_price, p_area_sqm, p_room_count, p_bathroom_count,
        p_floor_number, p_building_age, p_has_parking, p_has_elevator,
        p_owner_id, 'Active'
    );
    
    SET new_property_id = LAST_INSERT_ID();
    
    COMMIT;
END//

CREATE PROCEDURE sp_update_appointment_status(
    IN p_appointment_id INT,
    IN p_new_status VARCHAR(20),
    IN p_notes TEXT
)
BEGIN
    DECLARE v_old_status VARCHAR(20);
    DECLARE v_property_title VARCHAR(200);
    DECLARE v_user_email VARCHAR(100);
    
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;
    
    START TRANSACTION;
    
    SELECT 
        a.status,
        p.title,
        u.email
    INTO 
        v_old_status,
        v_property_title,
        v_user_email
    FROM 
        appointments a
        INNER JOIN properties p ON a.property_id = p.property_id
        INNER JOIN users u ON a.user_id = u.user_id
    WHERE 
        a.appointment_id = p_appointment_id;
    
    IF v_old_status IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Randevu bulunamadı';
    END IF;
    
    IF p_new_status NOT IN ('Pending', 'Confirmed', 'Cancelled', 'Completed') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Geçersiz randevu durumu';
    END IF;
    
    IF v_old_status = 'Completed' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tamamlanmış randevu değiştirilemez';
    END IF;
    
    UPDATE appointments
    SET 
        status = p_new_status,
        notes = COALESCE(p_notes, notes)
    WHERE 
        appointment_id = p_appointment_id;
    
    COMMIT;
END//

DELIMITER ;

DROP VIEW IF EXISTS vw_active_properties_detailed;
DROP VIEW IF EXISTS vw_property_statistics_by_city;
DROP VIEW IF EXISTS vw_property_statistics_by_category;
DROP VIEW IF EXISTS vw_appointments_detailed;
DROP VIEW IF EXISTS vw_user_activity_summary;

CREATE OR REPLACE VIEW vw_active_properties_detailed AS
SELECT 
    p.property_id,
    p.title,
    p.description,
    p.price,
    p.area_sqm,
    p.room_count,
    p.bathroom_count,
    p.floor_number,
    p.building_age,
    p.has_parking,
    p.has_elevator,
    p.status,
    p.view_count,
    c.category_name,
    ct.city_name,
    ct.plate_code,
    d.district_name,
    p.address,
    u.user_id as owner_id,
    u.username as owner_username,
    u.full_name as owner_name,
    u.phone as owner_phone,
    u.email as owner_email,
    u.role as owner_role,
    p.created_at,
    p.updated_at,
    ROUND(p.price / p.area_sqm, 2) as price_per_sqm,
    TIMESTAMPDIFF(YEAR, p.created_at, CURRENT_TIMESTAMP) as listing_age_years,
    TIMESTAMPDIFF(DAY, p.created_at, CURRENT_TIMESTAMP) as listing_age_days
FROM 
    properties p
    INNER JOIN categories c ON p.category_id = c.category_id
    INNER JOIN cities ct ON p.city_id = ct.city_id
    INNER JOIN districts d ON p.district_id = d.district_id
    INNER JOIN users u ON p.owner_id = u.user_id
WHERE 
    p.status = 'Active'
    AND c.is_active = TRUE
    AND u.is_active = TRUE
ORDER BY 
    p.created_at DESC;

CREATE OR REPLACE VIEW vw_property_statistics_by_city AS
SELECT 
    ct.city_id,
    ct.city_name,
    ct.plate_code,
    COUNT(p.property_id) as total_properties,
    COUNT(CASE WHEN p.status = 'Active' THEN 1 END) as active_properties,
    COUNT(CASE WHEN p.status = 'Sold' THEN 1 END) as sold_properties,
    COUNT(CASE WHEN p.status = 'Rented' THEN 1 END) as rented_properties,
    ROUND(AVG(p.price), 2) as avg_price,
    MIN(p.price) as min_price,
    MAX(p.price) as max_price,
    ROUND(AVG(p.area_sqm), 2) as avg_area_sqm,
    ROUND(AVG(p.room_count), 1) as avg_room_count,
    SUM(p.view_count) as total_views,
    (
        SELECT c.category_name 
        FROM properties p2 
        INNER JOIN categories c ON p2.category_id = c.category_id
        WHERE p2.city_id = ct.city_id
        GROUP BY c.category_name
        ORDER BY COUNT(*) DESC
        LIMIT 1
    ) as most_popular_category
FROM 
    cities ct
    LEFT JOIN properties p ON ct.city_id = p.city_id
GROUP BY 
    ct.city_id, ct.city_name, ct.plate_code
HAVING 
    COUNT(p.property_id) > 0
ORDER BY 
    total_properties DESC;

CREATE OR REPLACE VIEW vw_property_statistics_by_category AS
SELECT 
    c.category_id,
    c.category_name,
    COUNT(p.property_id) as total_properties,
    COUNT(CASE WHEN p.status = 'Active' THEN 1 END) as active_properties,
    ROUND(AVG(p.price), 2) as avg_price,
    MIN(p.price) as min_price,
    MAX(p.price) as max_price,
    ROUND(AVG(p.area_sqm), 2) as avg_area_sqm,
    ROUND(AVG(p.price / NULLIF(p.area_sqm, 0)), 2) as avg_price_per_sqm,
    SUM(p.view_count) as total_views,
    ROUND(AVG(p.view_count), 2) as avg_views_per_property
FROM 
    categories c
    LEFT JOIN properties p ON c.category_id = p.category_id
WHERE 
    c.is_active = TRUE
GROUP BY 
    c.category_id, c.category_name
ORDER BY 
    total_properties DESC;

CREATE OR REPLACE VIEW vw_appointments_detailed AS
SELECT 
    a.appointment_id,
    a.appointment_date,
    a.status as appointment_status,
    a.notes,
    a.created_at as requested_at,
    a.updated_at as last_updated,
    u.user_id,
    u.username,
    u.full_name as user_full_name,
    u.email as user_email,
    u.phone as user_phone,
    p.property_id,
    p.title as property_title,
    p.price as property_price,
    c.category_name,
    ct.city_name,
    d.district_name,
    p.address as property_address,
    owner.user_id as owner_id,
    owner.username as owner_username,
    owner.full_name as owner_full_name,
    owner.email as owner_email,
    owner.phone as owner_phone,
    CASE 
        WHEN a.appointment_date < CURRENT_TIMESTAMP THEN 'Past'
        WHEN DATE(a.appointment_date) = CURDATE() THEN 'Today'
        WHEN DATE(a.appointment_date) = DATE_ADD(CURDATE(), INTERVAL 1 DAY) THEN 'Tomorrow'
        ELSE 'Future'
    END as appointment_timing,
    TIMESTAMPDIFF(DAY, CURRENT_TIMESTAMP, a.appointment_date) as days_until_appointment,
    TIMESTAMPDIFF(HOUR, CURRENT_TIMESTAMP, a.appointment_date) as hours_until_appointment
FROM 
    appointments a
    INNER JOIN users u ON a.user_id = u.user_id
    INNER JOIN properties p ON a.property_id = p.property_id
    INNER JOIN categories c ON p.category_id = c.category_id
    INNER JOIN cities ct ON p.city_id = ct.city_id
    INNER JOIN districts d ON p.district_id = d.district_id
    INNER JOIN users owner ON p.owner_id = owner.user_id
WHERE 
    u.is_active = TRUE
ORDER BY 
    a.appointment_date DESC;

CREATE OR REPLACE VIEW vw_user_activity_summary AS
SELECT 
    u.user_id,
    u.username,
    u.full_name,
    u.email,
    u.role,
    u.is_active,
    u.created_at as registration_date,
    u.last_login,
    TIMESTAMPDIFF(DAY, u.created_at, CURRENT_TIMESTAMP) as member_for_days,
    COUNT(DISTINCT p.property_id) as total_properties_listed,
    COUNT(DISTINCT CASE WHEN p.status = 'Active' THEN p.property_id END) as active_listings,
    COUNT(DISTINCT CASE WHEN p.status = 'Sold' THEN p.property_id END) as sold_listings,
    COUNT(DISTINCT a.appointment_id) as total_appointments,
    COUNT(DISTINCT CASE WHEN a.status = 'Pending' THEN a.appointment_id END) as pending_appointments,
    COUNT(DISTINCT CASE WHEN a.status = 'Confirmed' THEN a.appointment_id END) as confirmed_appointments,
    COUNT(DISTINCT CASE WHEN a.status = 'Completed' THEN a.appointment_id END) as completed_appointments,
    COALESCE(SUM(p.view_count), 0) as total_listing_views
FROM 
    users u
    LEFT JOIN properties p ON u.user_id = p.owner_id
    LEFT JOIN appointments a ON u.user_id = a.user_id
GROUP BY 
    u.user_id, u.username, u.full_name, u.email, u.role, 
    u.is_active, u.created_at, u.last_login
ORDER BY 
    u.created_at DESC;

DELIMITER //

DROP FUNCTION IF EXISTS fn_calculate_price_per_sqm//
DROP FUNCTION IF EXISTS fn_get_average_price_by_city//

CREATE FUNCTION fn_calculate_price_per_sqm(
    p_property_id INT
)
RETURNS DECIMAL(10,2)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_price DECIMAL(15,2);
    DECLARE v_area DECIMAL(10,2);
    DECLARE v_price_per_sqm DECIMAL(10,2);
    
    SELECT price, area_sqm
    INTO v_price, v_area
    FROM properties
    WHERE property_id = p_property_id;
    
    IF v_price IS NULL OR v_area IS NULL OR v_area = 0 THEN
        RETURN NULL;
    END IF;
    
    SET v_price_per_sqm = ROUND(v_price / v_area, 2);
    RETURN v_price_per_sqm;
END//

CREATE FUNCTION fn_get_average_price_by_city(
    p_city_id INT,
    p_category_id INT
)
RETURNS DECIMAL(15,2)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_avg_price DECIMAL(15,2);
    
    SELECT ROUND(AVG(price), 2)
    INTO v_avg_price
    FROM properties
    WHERE 
        city_id = p_city_id
        AND status = 'Active'
        AND (p_category_id IS NULL OR category_id = p_category_id);
    
    RETURN COALESCE(v_avg_price, 0);
END//

DELIMITER ;

CREATE USER IF NOT EXISTS 'app_admin'@'localhost' IDENTIFIED BY 'Admin@2024!';
CREATE USER IF NOT EXISTS 'app_user'@'localhost' IDENTIFIED BY 'User@2024!';
CREATE USER IF NOT EXISTS 'app_readonly'@'localhost' IDENTIFIED BY 'ReadOnly@2024!';

GRANT ALL PRIVILEGES ON RealEstateDB.* TO 'app_admin'@'localhost';
GRANT ALL PRIVILEGES ON RealEstateDB.* TO 'app_admin'@'localhost' WITH GRANT OPTION;

GRANT SELECT ON RealEstateDB.users TO 'app_user'@'localhost';
GRANT SELECT ON RealEstateDB.properties TO 'app_user'@'localhost';
GRANT SELECT ON RealEstateDB.categories TO 'app_user'@'localhost';
GRANT SELECT ON RealEstateDB.cities TO 'app_user'@'localhost';
GRANT SELECT ON RealEstateDB.districts TO 'app_user'@'localhost';
GRANT INSERT ON RealEstateDB.appointments TO 'app_user'@'localhost';
GRANT UPDATE (status, notes) ON RealEstateDB.appointments TO 'app_user'@'localhost';
GRANT EXECUTE ON FUNCTION RealEstateDB.fn_calculate_price_per_sqm TO 'app_user'@'localhost';
GRANT EXECUTE ON FUNCTION RealEstateDB.fn_get_average_price_by_city TO 'app_user'@'localhost';

GRANT SELECT ON RealEstateDB.* TO 'app_readonly'@'localhost';
GRANT EXECUTE ON FUNCTION RealEstateDB.fn_calculate_price_per_sqm TO 'app_readonly'@'localhost';
GRANT EXECUTE ON FUNCTION RealEstateDB.fn_get_average_price_by_city TO 'app_readonly'@'localhost';

GRANT SELECT ON RealEstateDB.vw_active_properties_detailed TO 'app_user'@'localhost';
GRANT SELECT ON RealEstateDB.vw_appointments_detailed TO 'app_user'@'localhost';
GRANT SELECT ON RealEstateDB.vw_active_properties_detailed TO 'app_readonly'@'localhost';
GRANT SELECT ON RealEstateDB.vw_appointments_detailed TO 'app_readonly'@'localhost';
GRANT SELECT ON RealEstateDB.vw_property_statistics_by_city TO 'app_readonly'@'localhost';
GRANT SELECT ON RealEstateDB.vw_property_statistics_by_category TO 'app_readonly'@'localhost';
GRANT SELECT ON RealEstateDB.vw_user_activity_summary TO 'app_readonly'@'localhost';

FLUSH PRIVILEGES;

DROP VIEW IF EXISTS vw_users_masked;
DROP VIEW IF EXISTS vw_properties_owner_masked;

CREATE OR REPLACE VIEW vw_users_masked AS
SELECT 
    user_id,
    username,
    CASE 
        WHEN USER() IN ('app_admin@localhost', 'root@localhost') THEN email
        ELSE 
            CONCAT(
                SUBSTRING(email, 1, 3),
                '****@',
                REPEAT('*', GREATEST(0, LENGTH(SUBSTRING_INDEX(email, '@', -1)) - 4)),
                SUBSTRING(SUBSTRING_INDEX(email, '@', -1), LENGTH(SUBSTRING_INDEX(email, '@', -1)) - 3)
            )
    END as email,
    full_name,
    CASE 
        WHEN USER() IN ('app_admin@localhost', 'root@localhost') THEN phone
        WHEN phone IS NULL THEN NULL
        ELSE 
            CONCAT(
                SUBSTRING(phone, 1, 3),
                '-***-**',
                SUBSTRING(phone, LENGTH(phone) - 1)
            )
    END as phone,
    role,
    is_active,
    created_at,
    last_login
FROM users;

CREATE OR REPLACE VIEW vw_properties_owner_masked AS
SELECT 
    p.property_id,
    p.title,
    p.description,
    p.price,
    p.area_sqm,
    p.room_count,
    c.category_name,
    ct.city_name,
    d.district_name,
    p.status,
    CASE 
        WHEN USER() IN ('app_admin@localhost', 'root@localhost') THEN u.email
        ELSE '***@***.com'
    END as owner_email,
    CASE 
        WHEN USER() IN ('app_admin@localhost', 'root@localhost') THEN u.phone
        ELSE '***-***-****'
    END as owner_phone,
    CASE 
        WHEN USER() IN ('app_admin@localhost', 'root@localhost') THEN u.full_name
        ELSE 'İletişim için üye olun'
    END as owner_name
FROM 
    properties p
    INNER JOIN categories c ON p.category_id = c.category_id
    INNER JOIN cities ct ON p.city_id = ct.city_id
    INNER JOIN districts d ON p.district_id = d.district_id
    INNER JOIN users u ON p.owner_id = u.user_id
WHERE 
    p.status = 'Active';

CREATE TABLE IF NOT EXISTS audit_log (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    table_name VARCHAR(50) NOT NULL,
    operation VARCHAR(10) NOT NULL,
    record_id INT NOT NULL,
    old_values JSON,
    new_values JSON,
    changed_by VARCHAR(50) NOT NULL,
    changed_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

DELIMITER //

DROP TRIGGER IF EXISTS trg_properties_audit_insert//
DROP TRIGGER IF EXISTS trg_properties_audit_update//
DROP TRIGGER IF EXISTS trg_properties_audit_delete//

CREATE TRIGGER trg_properties_audit_insert
    AFTER INSERT ON properties
    FOR EACH ROW
BEGIN
    INSERT INTO audit_log (table_name, operation, record_id, new_values, changed_by)
    VALUES ('properties', 'INSERT', NEW.property_id, JSON_OBJECT(
        'property_id', NEW.property_id,
        'title', NEW.title,
        'price', NEW.price,
        'status', NEW.status
    ), USER());
END//

CREATE TRIGGER trg_properties_audit_update
    AFTER UPDATE ON properties
    FOR EACH ROW
BEGIN
    INSERT INTO audit_log (table_name, operation, record_id, old_values, new_values, changed_by)
    VALUES ('properties', 'UPDATE', NEW.property_id, JSON_OBJECT(
        'property_id', OLD.property_id,
        'title', OLD.title,
        'price', OLD.price,
        'status', OLD.status
    ), JSON_OBJECT(
        'property_id', NEW.property_id,
        'title', NEW.title,
        'price', NEW.price,
        'status', NEW.status
    ), USER());
END//

CREATE TRIGGER trg_properties_audit_delete
    AFTER DELETE ON properties
    FOR EACH ROW
BEGIN
    INSERT INTO audit_log (table_name, operation, record_id, old_values, changed_by)
    VALUES ('properties', 'DELETE', OLD.property_id, JSON_OBJECT(
        'property_id', OLD.property_id,
        'title', OLD.title,
        'price', OLD.price,
        'status', OLD.status
    ), USER());
END//

DELIMITER ;

ALTER USER 'app_user'@'localhost' WITH MAX_CONNECTIONS_PER_HOUR 50;
ALTER USER 'app_readonly'@'localhost' WITH MAX_CONNECTIONS_PER_HOUR 20;

SET SQL_SAFE_UPDATES = 0;

DELETE FROM appointments;
DELETE FROM properties;
DELETE FROM districts;
DELETE FROM cities;
DELETE FROM categories;
DELETE FROM users;

SET SQL_SAFE_UPDATES = 1;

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
