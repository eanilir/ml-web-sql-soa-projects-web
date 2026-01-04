USE RealEstateDB;

DELIMITER //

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
