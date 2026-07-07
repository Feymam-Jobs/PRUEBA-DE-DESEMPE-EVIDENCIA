CREATE DATABASE IF NOT EXISTS bd_isaias_canate_puertadeoro
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;
    
USE bd_isaias_canate_puertadeoro;

-- =========================================================================
-- 1. ELIMINACIÓN DE TABLAS EN ORDEN INVERSO (Evita Error Code: 1451)
-- =========================================================================
DROP TABLE IF EXISTS eco_inventories;
DROP TABLE IF EXISTS eco_orders;
DROP TABLE IF EXISTS eco_products;
DROP TABLE IF EXISTS eco_category;
DROP TABLE IF EXISTS eco_customers;
DROP TABLE IF EXISTS eco_distribution_centers;
DROP TABLE IF EXISTS eco_cities;

-- =========================================================================
-- 2. CREATE OF TABLES (In English, with eco_ and restrintions)
-- =========================================================================

-- Table of Citys
CREATE TABLE eco_cities (
    eco_city_id INT AUTO_INCREMENT PRIMARY KEY,
    eco_city_name VARCHAR(50) NOT NULL UNIQUE
);

INSERT INTO eco_cities (eco_city_name)
VALUES 
    ('Bucaramanga'),
    ('Cali'),
    ('Medellín');


select * from eco_cities;

-- Table of Centers of Distributions (Requers In Contexts of Bussines)
CREATE TABLE eco_distribution_centers (
    eco_center_id INT AUTO_INCREMENT PRIMARY KEY,
    eco_center_name VARCHAR(50) NOT NULL UNIQUE
);

INSERT INTO eco_distribution_centers (eco_center_name)
VALUES 
    ('Distribuidora ABC SAS'),
    ('Lacteos del Valle Ltda'),
    ('BEBIDAS EL MANANTIAL SAS'),
    ('Snacks Nacionales SAS'),
    ('Aseo Total SAS'),
    ('Granos y Cereales del País SAS'),
    ('Enlatados Andinos SAS');

-- Tabla de Clientes (Conectada a ciudades)
CREATE TABLE eco_customers (
    eco_customer_id INT AUTO_INCREMENT PRIMARY KEY,
    eco_client_name VARCHAR(100) NOT NULL,
    eco_city_id INT NOT NULL,
    FOREIGN KEY (eco_city_id) REFERENCES eco_cities(eco_city_id)
);



-- Tabla de Categorías
CREATE TABLE eco_category (
   eco_category_id INT AUTO_INCREMENT PRIMARY KEY,
   eco_category_name VARCHAR(100) NOT NULL UNIQUE
);

-- Tabla de Productos (Conectada a categorías)
CREATE TABLE eco_products (
    eco_product_id INT AUTO_INCREMENT PRIMARY KEY,
    eco_product_name VARCHAR(100) NOT NULL,
    eco_category_id INT NOT NULL,
    eco_unit_price DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY (eco_category_id) REFERENCES eco_category(eco_category_id)
);

INSERT INTO eco_category (eco_category_id, eco_category_name) -- Ajusta los nombres de columna si varían
VALUES 
    ('Agua Sin Gas 600ml', 2, 1500.00),
    ('Arroz Blanco 1kg', 1, 4500.00),
    ('Atún en Lata 170g', 1, 6500.00),
    ('Cloro 1L', 3, 3200.00),
    ('Detergente 2kg', 3, 12000.00),
    ('Fríjol Rojo 500g', 1, 5000.00),
    ('Galletas Saladas 200g', 1, 2800.00),
    ('Jabón Líquido 1L', 3, 8500.00),
    ('Jugo de Naranja 1L', 2, 4000.00),
    ('Leche Deslactosada 1L', 1, 4200.00),
    ('Leche Entera 1L', 1, 3900.00),
    ('Mantequilla 250g', 1, 5500.00),
    ('Papas Fritas 150g', 1, 3500.00),
    ('Queso Campesino 500g', 1, 9800.00),
    ('Sardinas en Lata 155g', 1, 5200.00),
    ('Yogurt Fresa 200g', 1, 2500.00),
    ('Yogurt Mora 200g', 1, 2500.00);

-- Tabla de Órdenes o Pedidos (Conectada a Clientes, Productos y Centros)
CREATE TABLE eco_orders (
    eco_order_id VARCHAR(20) PRIMARY KEY, -- Soporta formatos como 'O1001'
    eco_customer_id INT NOT NULL,
    eco_product_id INT NOT NULL,
    eco_center_id INT NOT NULL,
    eco_order_date DATE NOT NULL,
    eco_quantity INT NOT NULL,
    FOREIGN KEY (eco_customer_id) REFERENCES eco_customers(eco_customer_id),
    FOREIGN KEY (eco_product_id) REFERENCES eco_products(eco_product_id),
    FOREIGN KEY (eco_center_id) REFERENCES eco_distribution_centers(eco_center_id)
);

-- Tabla de Inventario (Requerida para las consultas logísticas y financieras)
CREATE TABLE eco_inventories (
    eco_inventory_id INT AUTO_INCREMENT PRIMARY KEY,
    eco_product_id INT NOT NULL,
    eco_center_id INT NOT NULL,
    eco_stock_quantity INT NOT NULL DEFAULT 0,
    FOREIGN KEY (eco_product_id) REFERENCES eco_products(eco_product_id),
    FOREIGN KEY (eco_center_id) REFERENCES eco_distribution_centers(eco_center_id),
    UNIQUE (eco_product_id, eco_center_id) -- Un producto solo tiene un registro de stock por centro
);

















