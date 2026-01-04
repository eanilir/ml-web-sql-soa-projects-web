USE RealEstateDB;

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

FLUSH PRIVILEGES;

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
