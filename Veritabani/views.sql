USE RealEstateDB;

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
        WHEN a.appointment_date = CURRENT_DATE THEN 'Today'
        WHEN a.appointment_date = CURRENT_DATE + INTERVAL '1 day' THEN 'Tomorrow'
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

GRANT SELECT ON RealEstateDB.vw_active_properties_detailed TO 'app_user'@'localhost';
GRANT SELECT ON RealEstateDB.vw_appointments_detailed TO 'app_user'@'localhost';
GRANT SELECT ON RealEstateDB.vw_active_properties_detailed TO 'app_readonly'@'localhost';
GRANT SELECT ON RealEstateDB.vw_appointments_detailed TO 'app_readonly'@'localhost';
GRANT SELECT ON RealEstateDB.vw_property_statistics_by_city TO 'app_readonly'@'localhost';
GRANT SELECT ON RealEstateDB.vw_property_statistics_by_category TO 'app_readonly'@'localhost';
GRANT SELECT ON RealEstateDB.vw_user_activity_summary TO 'app_readonly'@'localhost';

FLUSH PRIVILEGES;
