CREATE DATABASE IF NOT EXISTS paquexpress_db CHARACTER SET utf8mb4 COLLATE utf8mb4_spanish_ci;
USE paquexpress_db;

CREATE TABLE IF NOT EXISTS usuarios (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre_usuario VARCHAR(100) NOT NULL UNIQUE,
    nombre_completo VARCHAR(150),
    contrasena_hash VARCHAR(255) NOT NULL
);

CREATE TABLE IF NOT EXISTS paquetes (
    id INT AUTO_INCREMENT PRIMARY KEY,
    codigo VARCHAR(50) NOT NULL,
    direccion VARCHAR(255) NOT NULL,
    destinatario VARCHAR(150) NOT NULL,
    latitud DECIMAL(10,7) NOT NULL,
    longitud DECIMAL(10,7) NOT NULL,
    agente_id INT NOT NULL,
    FOREIGN KEY (agente_id) REFERENCES usuarios(id)
);

CREATE TABLE IF NOT EXISTS entregas (
    id INT AUTO_INCREMENT PRIMARY KEY,
    paquete_id INT NOT NULL,
    agente_id INT NOT NULL,
    ruta_foto VARCHAR(255),
    latitud DECIMAL(10,7),
    longitud DECIMAL(10,7),
    entregado_en TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (paquete_id) REFERENCES paquetes(id),
    FOREIGN KEY (agente_id) REFERENCES usuarios(id)
);

INSERT INTO usuarios (nombre_usuario, nombre_completo, contrasena_hash)
VALUES ('tomas', 'Tomás Cárdenas', '$2b$12$8O38yDqynY7VO74G0wbYueCxhMxE2fPpTVb4TYKRiO0nyBnDphNYe')
ON DUPLICATE KEY UPDATE nombre_completo = VALUES(nombre_completo);

INSERT INTO paquetes (codigo, direccion, destinatario, latitud, longitud, agente_id) VALUES
('PKG-001', 'Av. Universidad 123, Querétaro, Qro.', 'Juan Pérez', 20.5887930, -100.3898880, 1),
('PKG-002', 'Blvd. Bernardo Quintana 456, Querétaro, Qro.', 'María López', 20.6089000, -100.3950000, 1),
('PKG-003', 'Centro Histórico, Querétaro, Qro.', 'Carlos Ruiz', 20.5931000, -100.3925000, 1);
