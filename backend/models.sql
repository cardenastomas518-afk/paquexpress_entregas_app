-- Crear la base de datos con configuración UTF-8
CREATE DATABASE IF NOT EXISTS paquexpress_db 
CHARACTER SET utf8mb4 
COLLATE utf8mb4_unicode_ci;

USE paquexpress_db;

-- Tabla de usuarios
CREATE TABLE IF NOT EXISTS users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(100) NOT NULL UNIQUE,
    full_name VARCHAR(150),
    password_hash VARCHAR(255) NOT NULL
);

-- Tabla de paquetes
CREATE TABLE IF NOT EXISTS packages (
    id INT AUTO_INCREMENT PRIMARY KEY,
    code VARCHAR(50) NOT NULL,
    address VARCHAR(255) NOT NULL,
    recipient VARCHAR(150) NOT NULL,
    lat DECIMAL(10,7) NOT NULL,
    lng DECIMAL(10,7) NOT NULL,
    agent_id INT NOT NULL,
    FOREIGN KEY (agent_id) REFERENCES users(id)
);

-- Tabla de entregas
CREATE TABLE IF NOT EXISTS deliveries (
    id INT AUTO_INCREMENT PRIMARY KEY,
    package_id INT NOT NULL,
    agent_id INT NOT NULL,
    photo_path VARCHAR(255),
    latitude DECIMAL(10,7),
    longitude DECIMAL(10,7),
    delivered_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (package_id) REFERENCES packages(id),
    FOREIGN KEY (agent_id) REFERENCES users(id)
);

-- Insertar usuario inicial (user: tomas / pass: 1234)
INSERT INTO users (username, full_name, password_hash)
VALUES ('tomas', 'Tomas Cardenas', '$2b$12$8O38yDqynY7VO74G0wbYueCxhMxE2fPpTVb4TYKRiO0nyBnDphNYe')
ON DUPLICATE KEY UPDATE full_name = VALUES(full_name);

-- Insertar paquetes iniciales
INSERT INTO packages (code, address, recipient, lat, lng, agent_id) VALUES
('PKG-001', 'Av. Universidad 123, Querétaro, Qro.', 'Juan Pérez', 20.5887930, -100.3898880, 1),
('PKG-002', 'Blvd. Bernardo Quintana 456, Querétaro, Qro.', 'María López', 20.6089000, -100.3950000, 1),
('PKG-003', 'Centro Histórico, Querétaro, Qro.', 'Carlos Ruiz', 20.5931000, -100.3925000, 1);
