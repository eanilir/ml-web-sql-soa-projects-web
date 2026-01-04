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
