PRUEVA-DATA-BASE
📊 Order Management & Logistics System - Riwi
📝 Project Description
This project focuses on the design, normalization, and implementation of a relational database tailored to optimize an organization's operational, logistical, and service workflows. The system allows tracking and auditing of Work Orders (WorkOrders), linking critical operational variables such as clients, branches/warehouses, inventory equipment, specialized technicians, total hours logged, and financial costs associated with each operation.

🛠️ Technologies Used
·	SQL (Structured Query Language): For database definition, manipulation, and data querying.
·	Markdown: For clear and structured repository documentation.
·	Data Modeling Tools: MySQL Workbench / Dbdiagram.io for Entity-Relationship diagram design.

🗄️ Database Engine Used
·	MySQL Server (v8.0+): Chosen as the relational database engine due to its fast read execution speeds, robust ACID transaction support, and strict referential integrity handling via Foreign Keys.

📐 Explanation of Normalization Process
The database architecture was normalized up to the Third Normal Form (3NF) to ensure transactional data integrity and eliminate data redundancy:
1.	First Normal Form (1FN): Ensured all columns contain atomic (indivisible) values and that each record is uniquely identifiable through Primary Keys (id_*). Duplicate data groups were completely removed.
2.	Second Normal Form (2FN): Building upon 1FN, we guaranteed that all non-key attributes fully depend on the primary key. For example, text data like client names (Client) or cities (City) were extracted into separate dimension tables to prevent duplicating strings on every single work order.
3.	Third Normal Form (3FN): Building upon 2FN, transitive dependencies were eliminated. Non-key attributes no longer depend on other non-key attributes. While riwi_branches references its city via id_city, the core work order table only points to the specific branch ID, cleanly resolving indirect dependency paths.

🧱 Database Structure
The system is built using the following relational tables and functional scopes:
·	riwi_cities: Master catalog of operational geographical locations.
·	riwi_branches: Physical branches or warehouses managed by the organization.
·	riwi_clients: Registry of customers requesting services or equipment.
·	riwi_services: Available service categories (e.g., Corrective Maintenance, Setup).
·	riwi_categories: High-level classifications for equipment and products.
·	riwi_equipments: Specific product inventory and hardware equipment tracking.
·	riwi_technicians: Qualified staff members assigned to execute operations.
·	riwi_orders: Central fact table unifying all logistics metrics (Hours, Cost).

🗺️ Entity Relationship Model (ERM)
The data schema follows a Modified Star / Snowflake Architecture where the central fact table (riwi_orders) acts as the core hub connecting to multiple dimension tables:
·	riwi_cities(1:N) ➡️ riwi_branches
·	riwi_branches(1:N) ➡️ riwi_orders
·	riwi_clients(1:N) ➡️ riwi_orders
·	riwi_services(1:N) ➡️ riwi_orders
·	riwi_categories(1:N) ➡️ riwi_orders
·	riwi_equipments(1:N) ➡️ riwi_orders
·	riwi_technicians(1:N) ➡️ riwi_orders

🚀 Instructions to Create the Database
To deploy the full relational database structure, execute the following script inside your MySQL client environment:
CREATE DATABASE IF NOT EXISTS riwi_logistics;
USE riwi_logistics;

CREATE TABLE riwi_cities (
    id_city INT AUTO_INCREMENT PRIMARY KEY,
    City VARCHAR(100) NOT NULL
);

CREATE TABLE riwi_branches (
    id_branch INT AUTO_INCREMENT PRIMARY KEY,
    Branch VARCHAR(100) NOT NULL,
    id_city INT,
    FOREIGN KEY (id_city) REFERENCES riwi_cities(id_city)
);

CREATE TABLE riwi_clients (
    id_client INT AUTO_INCREMENT PRIMARY KEY,
    Client VARCHAR(100) NOT NULL
);

CREATE TABLE riwi_services (
    id_service INT AUTO_INCREMENT PRIMARY KEY,
    ServiceType VARCHAR(100) NOT NULL
);

CREATE TABLE riwi_categories (
    id_categories INT AUTO_INCREMENT PRIMARY KEY,
    EquipmentCategory VARCHAR(100) NOT NULL
);

CREATE TABLE riwi_equipments (
    id_equipment INT AUTO_INCREMENT PRIMARY KEY,
    Equipment VARCHAR(100) NOT NULL
);

CREATE TABLE riwi_technicians (
    id_technician INT AUTO_INCREMENT PRIMARY KEY,
    Technician VARCHAR(100) NOT NULL
);

CREATE TABLE riwi_orders (
    WorkOrder VARCHAR(50) PRIMARY KEY,
    ServiceDate DATE NOT NULL,
    Hours INT NOT NULL,
    Cost DECIMAL(10,2) NOT NULL,
    id_client INT,
    id_service INT,
    id_category INT,
    id_city INT,
    id_branch INT,
    id_equipment INT,
    id_technician INT,
    FOREIGN KEY (id_client) REFERENCES riwi_clients(id_client),
    FOREIGN KEY (id_service) REFERENCES riwi_services(id_service),
    FOREIGN KEY (id_category) REFERENCES riwi_categories(id_categories),
    FOREIGN KEY (id_city) REFERENCES riwi_cities(id_city),
    FOREIGN KEY (id_branch) REFERENCES riwi_branches(id_branch),
    FOREIGN KEY (id_equipment) REFERENCES riwi_equipments(id_equipment),
    FOREIGN KEY (id_technician) REFERENCES riwi_technicians(id_technician)
);


📥 Instructions to Load Data
Due to Foreign Key referential constraints, seed data must be loaded in a strict sequential order: Master dimension tables must be populated first, followed by the core orders fact table.
-- 1. Insert preliminary master dimension data
INSERT INTO riwi_cities (City) VALUES ('Bogotá'), ('Medellín');
INSERT INTO riwi_branches (Branch, id_city) VALUES ('North Warehouse', 1), ('South Warehouse', 2);
INSERT INTO riwi_clients (Client) VALUES ('Alpha Client Corp'), ('Beta Distribution');
INSERT INTO riwi_services (ServiceType) VALUES ('Corrective Maintenance'), ('Installation');
INSERT INTO riwi_categories (EquipmentCategory) VALUES ('Computing'), ('Networking');
INSERT INTO riwi_equipments (Equipment) VALUES ('PowerEdge Server'), ('24-Port Switch');
INSERT INTO riwi_technicians (Technician) VALUES ('Carlos Gómez'), ('Ana Martínez');

-- 2. Insert work orders linking the generated relational IDs
INSERT INTO riwi_orders (WorkOrder, ServiceDate, Hours, Cost, id_client, id_service, id_category, id_city, id_branch, id_equipment, id_technician)
VALUES 
('WO-001', '2026-03-15', 5, 250.00, 1, 1, 1, 1, 1, 1, 1),
('WO-002', '2026-03-16', 3, 120.00, 2, 2, 2, 2, 2, 2, 2);


🔍 Explanation of Each SQL Query
The project features 4 optimized, high-utility queries designed for administrative and executive decision-making:
1. Total Billable Costs per Client
Calculates the absolute cumulative financial footprint generated by all operations, segmented individually per client.
SELECT rc.Client, SUM(ro.Cost) AS TotalCost
FROM riwi_clients rc
INNER JOIN riwi_orders ro ON rc.id_client = ro.id_client
GROUP BY rc.id_client, rc.Client
ORDER BY TotalCost DESC;

2. Activity Level per Branch / Warehouse
Measures transaction volumes by counting individual work orders (COUNT). It uses a LEFT JOIN to ensure that even newly created warehouses with zero movements are safely tracked and listed.
SELECT b.Branch, COUNT(ro.WorkOrder) AS TotalMovements, SUM(ro.Hours) AS TotalHours, SUM(ro.Cost) AS CostoTotal
FROM riwi_branches b
LEFT JOIN riwi_orders ro ON b.id_branch = ro.id_branch
GROUP BY b.id_branch, b.Branch
ORDER BY TotalMovements DESC;

3. Equipment Turnover and Rotation
Identifies which warehouse items face the highest workflow demand based on usage frequencies (Usos) and total accumulated operational hours.
SELECT e.Equipment, COUNT(ro.WorkOrder) AS Usos, SUM(ro.Hours) AS TotalHours, SUM(ro.Cost) AS CostoTotal
FROM riwi_equipments e
INNER JOIN riwi_orders ro ON e.id_equipment = ro.id_equipment
GROUP BY e.id_equipment, e.Equipment
ORDER BY Usos DESC;

4. Total Financial Asset Value per Warehouse
Provides an immediate, high-level operational view regarding the distribution of total financial costs and capital asset values allocated across the warehouse network.
SELECT b.Branch, SUM(ro.Cost) AS ValorTotal
FROM riwi_branches b
INNER JOIN riwi_orders ro ON b.id_branch = ro.id_branch
GROUP BY b.id_branch, b.Branch
ORDER BY ValorTotal DESC;


🧑‍💻 Developer Information
·	Full Name: Isaias Cañate
