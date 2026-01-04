USE RealEstateDB;

DELIMITER //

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
