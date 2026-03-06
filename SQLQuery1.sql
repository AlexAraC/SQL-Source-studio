CREATE DATABASE practica;

SELECT name FROM sys.databases

USE practica;

CREATE TABLE Clientes (
    id_cliente INT IDENTITY(1,1) PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL,
    correo VARCHAR(100) NOT NULL,
    direccion VARCHAR(100),
    telefono VARCHAR(20)
);

CREATE TABLE Productos (
    id_producto INT IDENTITY(1,1) PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL,
    descripcion VARCHAR(150),
    precio DECIMAL(10,2) NOT NULL,
    stock INT NOT NULL
);

CREATE TABLE Ventas (
    id_venta INT IDENTITY(1,1) PRIMARY KEY,
    id_cliente INT NOT NULL,
    fecha DATETIME NOT NULL DEFAULT GETDATE(),
    total DECIMAL(10,2),
    
    CONSTRAINT FK_Ventas_Clientes
    FOREIGN KEY (id_cliente)
    REFERENCES Clientes(id_cliente)
);

CREATE TABLE Detalle_Venta (
    id_detalle INT IDENTITY(1,1) PRIMARY KEY,
    id_venta INT NOT NULL,
    id_producto INT NOT NULL,
    cantidad INT NOT NULL,
    precio DECIMAL(10,2) NOT NULL,

    CONSTRAINT FK_DetalleVenta_Ventas
    FOREIGN KEY (id_venta)
    REFERENCES Ventas(id_venta),

    CONSTRAINT FK_DetalleVenta_Productos
    FOREIGN KEY (id_producto)
    REFERENCES Productos(id_producto)
);

INSERT INTO Clientes (nombre, correo, direccion, telefono) VALUES
('Carlos Mendoza', 'carlos.mendoza@email.com', 'Av. Central 123', '555-1001'),
('Ana Torres', 'ana.torres@email.com', 'Calle Norte 456', '555-1002'),
('Luis Ramirez', 'luis.ramirez@email.com', 'Boulevard Sur 789', '555-1003'),
('Maria Lopez', 'maria.lopez@email.com', 'Colonia Vista 321', '555-1004'),
('Jorge Castillo', 'jorge.castillo@email.com', 'Zona Centro 654', '555-1005');

INSERT INTO Productos (nombre, descripcion, precio, stock) VALUES
('Laptop HP', 'Laptop 15 pulgadas, 8GB RAM', 8500.00, 10),
('Mouse Logitech', 'Mouse inalámbrico', 350.00, 50),
('Teclado Mecánico', 'Teclado RGB switch azul', 1200.00, 25),
('Monitor Samsung', 'Monitor 24 pulgadas Full HD', 3200.00, 15),
('USB 64GB', 'Memoria USB 3.0', 180.00, 100);

SELECT * FROM Clientes;
SELECT * FROM Productos;


INSERT INTO Ventas (id_cliente, fecha, total)
VALUES (1, GETDATE(), 0);
SELECT * FROM Ventas;

INSERT INTO Detalle_Venta (id_venta, id_producto, cantidad, precio)
VALUES (1, 1, 1, 8500.00);

INSERT INTO Detalle_Venta (id_venta, id_producto, cantidad, precio)
VALUES (1, 2, 2, 350.00);

UPDATE Ventas
SET total = (
    SELECT SUM(cantidad * precio)
    FROM Detalle_Venta
    Where id_venta = 1
)
WHERE id_venta = 1;

-------
--JOINs--
---------
SELECT 
    v.id_venta,
    v.id_cliente,
    v.total,
    dv.id_detalle,
    dv.id_venta,
    dv.precio,
    dv.cantidad,
    c.nombre,
    c.id_cliente
FROM 
    Ventas v
INNER JOIN
    Detalle_Venta dv ON v.id_venta = dv.id_venta
INNER JOIN 
    Clientes c ON c.id_cliente = v.id_cliente
 -------------------
 ----------subconsultas-------
SELECT 
    nombre,
    precio,
    (SELECT AVG(precio) FROM Productos) AS promedio
FROM Productos
----------------------------------------------------------------
Select * 
FROM Clientes
WHERE id_cliente IN (SELECT id_cliente FROM Clientes WHERE nombre LIKE 'A%');
--------------------------------------------------------------------
SELECT *
FROM Productos
WHERE EXISTS (SELECT nombre FROM Productos WHERE nombre LIKE 'L%');
-------------------------------------------------------------------------------
SELECT 
    id_venta,
    (SELECT nombre FROM Clientes WHERE Clientes.id_cliente = Ventas.id_cliente) AS NombreCLiente
FROM Ventas
----------------------------------------------------------
SELECT 
    c.nombre,
    VentasTotales.TotalVentas
FROM Clientes c
JOIN (
        SELECT 
            id_cliente,
            SUM(total) AS TotalVentas
        FROM Ventas
        GROUP BY id_cliente
     ) AS VentasTotales
ON c.id_cliente = VentasTotales.id_cliente;
-----------------------------------------------------------
SELECT 
    nombre,
    precio
FROM 
    Productos
WHERE id_producto IN (SELECT id_producto FROM Detalle_Venta);
---------------------------------------------------------------
-----------Funciones Agregadas------SUM, AVG COUNT, MIN y MAX--
---------------------------------------------------------------
SELECT 
    SUM(total) AS TotalIngresos
FROM Ventas;
SELECT 
    AVG(precio) AS PrecioPromedio
FROM Productos;
SELECT 
    COUNT(*) AS total
FROM Clientes;

SELECT 
    MIN(total) AS minimo
FROM Ventas;

SELECT 
    MAX(total) AS maximo
FROM Ventas;

SELECT
    p.nombre,
    SUM(dv.cantidad) as cantidad
FROM 
    Productos p
JOIN 
    Detalle_Venta dv on p.id_producto = dv.id_producto
GROUP BY 
    p.nombre
HAVING 
    SUM(dv.cantidad) > 4;


------------------------------------------------------------
