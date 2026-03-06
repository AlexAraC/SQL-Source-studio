/* =========================================================
   1️⃣ CREACIÓN DE BASE DE DATOS
   ========================================================= */

-- CREATE DATABASE → crea una nueva base de datos
CREATE DATABASE EjerciciosDeEntrenamiento;
GO  -- GO separa bloques en SQL Server

-- USE → indica qué base de datos vamos a utilizar
USE EjerciciosDeEntrenamiento;
GO


/* =========================================================
   2️⃣ CREACIÓN DE TABLAS
   ========================================================= */

-- CREATE TABLE → crea una tabla
CREATE TABLE Clientes (

    -- IDENTITY(1,1) → autonumérico
    -- PRIMARY KEY → clave principal (identificador único)
    id_cliente INT IDENTITY(1,1) PRIMARY KEY,

    -- NOT NULL → campo obligatorio
    nombre VARCHAR(50) NOT NULL,
    correo VARCHAR(100) NOT NULL,
    direccion VARCHAR(100),
    telefono VARCHAR(20)
);


CREATE TABLE Productos (

    id_producto INT IDENTITY(1,1) PRIMARY KEY,

    nombre VARCHAR(50) NOT NULL,
    descripcion VARCHAR(150),

    -- DECIMAL(10,2) → número con 2 decimales
    precio DECIMAL(10,2) NOT NULL,

    stock INT NOT NULL
);


CREATE TABLE Ventas (

    id_venta INT IDENTITY(1,1) PRIMARY KEY,

    id_cliente INT NOT NULL,

    -- DEFAULT GETDATE() → coloca fecha automática
    fecha DATETIME NOT NULL DEFAULT GETDATE(),

    total DECIMAL(10,2),

    -- FOREIGN KEY → clave foránea
    -- REFERENCES → indica a qué tabla se conecta
    FOREIGN KEY (id_cliente)
        REFERENCES Clientes(id_cliente)
);


CREATE TABLE Detalle_Venta (

    id_detalle INT IDENTITY(1,1) PRIMARY KEY,

    id_venta INT NOT NULL,
    id_producto INT NOT NULL,

    cantidad INT NOT NULL,
    precio DECIMAL(10,2) NOT NULL,

    FOREIGN KEY (id_venta)
        REFERENCES Ventas(id_venta),

    FOREIGN KEY (id_producto)
        REFERENCES Productos(id_producto)
);


/* =========================================================
   3️⃣ INSERCIÓN DE DATOS
   ========================================================= */

-- INSERT INTO → insertar registros
-- VALUES → valores que se insertan
INSERT INTO Clientes (nombre, correo, direccion, telefono)
VALUES
('Carlos Mendoza','carlos@email.com','CDMX','555-1001'),
('Ana Torres','ana@email.com','Monterrey','555-1002'),
('Luis Ramirez','luis@email.com','Guadalajara','555-1003'),
('Maria Lopez','maria@email.com','Puebla','555-1004'),
('Jorge Castillo','jorge@email.com','CDMX','555-1005'),
('Sofia Martinez','sofia@email.com','Merida','555-1006'),
('Daniel Gomez','daniel@email.com','Tijuana','555-1007'),
('Laura Sanchez','laura@email.com','Leon','555-1008'),
('Pedro Cruz','pedro@email.com','CDMX','555-1009'),
('Elena Vargas','elena@email.com','Cancun','555-1010');


INSERT INTO Productos (nombre, descripcion, precio, stock)
VALUES
('Laptop HP','15 pulgadas',8500,10),
('Mouse Logitech','Inalambrico',350,50),
('Teclado Mecanico','RGB',1200,25),
('Monitor Samsung','24 pulgadas',3200,15),
('USB 64GB','USB 3.0',180,100),
('Impresora Epson','Multifuncional',4200,8),
('Tablet Lenovo','10 pulgadas',5000,12),
('Disco SSD 1TB','Alta velocidad',2500,20),
('Audifonos Sony','Bluetooth',900,40),
('Webcam HD','1080p',750,30);


INSERT INTO Ventas (id_cliente, total)
VALUES
(1,0),(2,0),(3,0),(4,0),(5,0),
(6,0),(7,0),(8,0),(9,0),(10,0);



INSERT INTO Detalle_Venta (id_venta, id_producto, cantidad, precio)
VALUES
(1,1,1,8500),
(2,2,2,350),
(3,3,1,1200),
(4,4,1,3200),
(5,5,3,180),
(6,6,1,4200),
(7,7,1,5000),
(8,8,2,2500),
(9,9,1,900),
(10,10,1,750);


/* =========================================================
   4️⃣ ACTUALIZAR TOTALES AUTOMÁTICAMENTE
   ========================================================= */

-- UPDATE → modifica registros
-- SET → asigna nuevo valor
-- Subconsulta → SELECT dentro de UPDATE
-- SUM() → función agregada que suma valores
UPDATE Ventas
SET total = (
        SELECT SUM(cantidad * precio)
        FROM Detalle_Venta dv
        WHERE dv.id_venta = Ventas.id_venta
);


/* =========================================================
   5️⃣ CONSULTAS CON JOIN
   ========================================================= */

-- SELECT → consultar datos
-- JOIN → unir tablas
-- ON → condición de unión
-- Alias (v, c) → abreviación de tabla
SELECT 
    v.id_venta,
    c.nombre,
    v.fecha,
    v.total
FROM Ventas v
JOIN Clientes c
    ON v.id_cliente = c.id_cliente;


/* =========================================================
   6️⃣ FUNCIONES DE AGREGACIÓN
   ========================================================= */

-- SUM() → suma valores
-- AS → alias para columna
SELECT 
    SUM(total) AS IngresosTotales
FROM Ventas;


-- GROUP BY → agrupa registros
SELECT 
    c.nombre,
    SUM(v.total) AS TotalGastado
FROM Clientes c
JOIN Ventas v
    ON c.id_cliente = v.id_cliente
GROUP BY c.nombre;


-- HAVING → filtra después del GROUP BY
SELECT 
    c.nombre,
    SUM(v.total) AS TotalGastado
FROM Clientes c
JOIN Ventas v
    ON c.id_cliente = v.id_cliente
GROUP BY c.nombre
HAVING SUM(v.total) > 5000;


/* =========================================================
   7️⃣ ORDENAMIENTO Y FILTROS AVANZADOS
   ========================================================= */

-- TOP → limita resultados
-- ORDER BY → ordena resultados
-- DESC → descendente
SELECT TOP 1
    p.nombre,
    SUM(dv.cantidad) AS TotalVendido
FROM Productos p
JOIN Detalle_Venta dv
    ON p.id_producto = dv.id_producto
GROUP BY p.nombre
ORDER BY TotalVendido DESC;


-- LEFT JOIN → trae todos los registros de la izquierda
-- IS NULL → detecta valores nulos
SELECT 
    p.nombre
FROM Productos p
LEFT JOIN Detalle_Venta dv
    ON p.id_producto = dv.id_producto
WHERE dv.id_producto IS NULL;


/* =========================================================
   8️⃣ OTRAS FUNCIONES
   ========================================================= */

-- AVG() → promedio
SELECT 
    AVG(precio) AS PrecioPromedio
FROM Productos;


-- MAX() → valor máximo
SELECT 
    MAX(total) AS VentaMasAlta
FROM Ventas;


SELECT 
    c.nombre
FROM Clientes c
LEFT JOIN Ventas v
    ON c.id_cliente = v.id_cliente
WHERE v.id_cliente IS NULL;


SELECT 
    p.nombre,
    SUM(dv.cantidad * dv.precio) AS TotalGenerado
FROM Productos p
JOIN Detalle_Venta dv
    ON p.id_producto = dv.id_producto
GROUP BY p.nombre;


/* =========================================================
   Tecnicas avazadas de seleccion de datos
   ========================================================= */

   SELECT nombre, LEN(nombre) AS LoNGITUD FROM Clientes;

   SELECT nombre, SUBSTRING(nombre,1, 3) AS Prefijo FROM Clientes;

   SELECT nombre, UPPER(nombre) AS MAYUSCULAS, LOWER(nombre) AS minusculas FROM Clientes;

   SELECT CONCAT(nombre, ' - ', correo) AS correonombre FROM Clientes;

   SELECT precio, ABS(precio - 100) As diferenciaabsoluta FROM Productos;

   SELECT precio,  ROUND(precio, 1) AS rendodeado FROM Productos;

   SELECT CEILING(5.46);
   SELECT FLOOR(5.90);

   SELECT precio, POWER(precio, 2) AS alcuadrado FROM Productos;

   SELECT GETDATE() AS FechaActual

   SELECT fecha, DATEADD(day, 30, fecha) AS FechaMas30Dias From Ventas;

   SELECT fecha, DATEDIFF(day, fecha, GETDATE()) AS Diasdesdelaventa FROM Ventas;

   SELECT DISTINCT c.nombre, c.correo
   FROM Clientes c
   Join Ventas v on c.id_cliente = v.id_cliente
   WHERE v.fecha > '2024-01-10';

   
/* =========================================================
   Common table expressions (CTE)
   ========================================================= */
WITH ProductosCTE AS (
    SELECT * FROM Productos
    WHERE precio > 1000
)
SELECT * FROM ProductosCTE;


WITH VentaPorCliente AS (
    SELECT id_cliente, SUM(total) AS Totalcompras
    FROM Ventas
    GROUP BY id_cliente
),
ClientesFiltrados AS (
    SELECT c.id_cliente,
           c.nombre AS NombredeCliente,
           v.Totalcompras
    FROM Clientes c
    JOIN VentaPorCliente v
        ON c.id_cliente = v.id_cliente
    WHERE v.Totalcompras > 5000
)
SELECT *
FROM ClientesFiltrados;


-- Recursiva --
CREATE TABLE Categoria (
    ID INT,
    Nombre NVARCHAR(100),
    ID_Padre INT NULL
);
INSERT INTO Categoria (ID, Nombre, ID_Padre)
VALUES
    (1, 'Electrónica', NULL),
    (2, 'Computadoras', 1),
    (3, 'Teléfonos', 1),
    (4, 'Laptops', 2),
    (5, 'Escritorios', 2),
    (6, 'Smartphones', 3),
    (7, 'Accesorios', 3);

WITH CategoriaJerarquica AS (

    -- Parte ancla: categorías raíz (sin padre)
    SELECT ID, Nombre, ID_Padre, 1 AS Nivel
    FROM Categoria
    WHERE ID_Padre IS NULL

    UNION ALL

    -- Parte recursiva: subcategorías
    SELECT c.ID, c.Nombre, c.ID_Padre, cj.Nivel + 1
    FROM Categoria c
    JOIN CategoriaJerarquica cj 
        ON c.ID_Padre = cj.ID
)

-- Selección final
SELECT ID, Nombre, ID_Padre, Nivel
FROM CategoriaJerarquica
ORDER BY Nivel, ID;


/* =========================================================
   Herramientas de optimizacion de consultas
   ========================================================= */

   CREATE CLUSTERED INDEX idx_nombre_categoria;
   ON Categoria(nombre);

   CREATE NONCLUSTERED INDEX idx_fecha_venta
   ON Ventas(fecha);

   EXEC sp_rename 'Ventas.idx_fecha_venta', 'idx_fecha', 'INDEX';

   CREATE INDEX idx_fecha_total
   ON Ventas(fecha, total);

   DROP INDEX idx_fecha_total ON Ventas;


/* =========================================================
  Actividad 3. Aplicación de consultas avanzadas y funciones en el proyecto POS
   ========================================================= */

   --PASO 1--
   ALTER TABLE Productos
   ADD stock_minimo INT NOT NULL DEFAULT 10;

   UPDATE Productos
   SET stock = 5
   WHERE id_producto IN (1,6);

   SELECT * FROM Productos
   WHERE stock < (
        SELECT stock_minimo
        FROM Productos p
        WHERE p.id_producto = Productos.id_producto
   );

SELECT COUNT(*) AS TotalProductosBajoMinimo
FROM Productos
WHERE stock < stock_minimo;
--PASO 2--

SELECT 
    CAST(fecha AS DATE) AS Dia,
    SUM(total) AS TotalVentasDelDia
FROM Ventas
GROUP BY CAST(fecha AS DATE)
ORDER BY Dia;

SELECT *
FROM (
    SELECT 
        CAST(fecha AS DATE) AS Dia,
        SUM(total) AS TotalVentasDelDia
    FROM Ventas
    GROUP BY CAST(fecha AS DATE)
) AS VentasPorDia
WHERE TotalVentasDelDia = (
    SELECT MAX(TotalVentas)
    FROM (
        SELECT SUM(total) AS TotalVentas
        FROM Ventas
        GROUP BY CAST(fecha AS DATE)
    ) AS Sub
);

--PASO 3 -- 

WITH VentasPorCliente AS (
    SELECT 
        id_cliente,
        SUM(total) AS TotalCompardo
    FROM Ventas
    GROUP BY id_cliente
)
SELECT * FROM VentasPorCliente

--PASO 4 --

WITH VentasPorCliente AS (
    SELECT 
        id_cliente,
        SUM(total) AS TotalComprado
    FROM Ventas
    GROUP BY id_cliente
)
SELECT TOP 5
    c.nombre,
    v.TotalComprado
FROM VentasPorCliente v
JOIN Clientes c
    ON v.id_cliente = c.id_cliente
ORDER BY v.TotalComprado DESC;

-- PASO 5 --

CREATE VIEW Vista_Ultimas_100_Ventas AS
SELECT TOP 100
    v.id_venta,
    v.fecha,
    c.nombre AS Cliente,
    p.nombre AS Producto,
    dv.cantidad,
    dv.precio,
    (dv.cantidad * dv.precio) AS Subtotal
FROM Ventas v
JOIN Clientes c
    ON v.id_cliente = c.id_cliente
JOIN Detalle_Venta dv
    ON v.id_venta = dv.id_venta
JOIN Productos p
    ON dv.id_producto = p.id_producto
ORDER BY v.fecha DESC;
SELECT * FROM Vista_Ultimas_100_Ventas;


CREATE PROCEDURE ObtenerVentasPorCliente
    @IdCliente INT
AS
BEGIN
    SELECT 
        c.nombre,
        SUM(v.total) AS TotalGastado
    FROM Clientes c
    JOIN Ventas v
        ON c.id_cliente = v.id_cliente
    WHERE c.id_cliente = @IdCliente
    GROUP BY c.nombre;
END;
EXEC ObtenerVentasPorCliente 3;

/* =========================================================
  Creacion de vistas en SQL Server
   ========================================================= */

   CREATE VIEW vistaVentasPorCliente 
   AS
   SELECT
        c.nombre AS NombreDelCliente,
        p.nombre as NombreDelProducto,
        SUM(d.cantidad) AS TotalCantidad,
        SUM(d.cantidad * d.precio) AS TotalVentas
   FROM
       Ventas v
       INNER JOIN Clientes c ON v.id_cliente = c.id_cliente
       INNER JOIN Detalle_Venta d ON d.id_detalle = v.id_venta
       INNER JOIN Productos p ON d.id_producto = p.id_producto
   GROUP BY
           c.nombre, p.nombre;
        
    
    SELECT * FROM
    vistaVentasPorCliente
    WHERE TotalVentas > 500;


    
/* =========================================================
  Creacion y uso de procesos almacenados
   ========================================================= */

   CREATE PROC procedimientoAlmacenado
   AS
   BEGIN
        SELECT * 
        FROM Productos
        WHERE stock > 10;
   END;
   EXEC procedimientoAlmacenado;


   ----------------------------------------------
   
    CREATE PROCEDURE ObtenerVentasPorCliente
        @IdCliente INT
    AS
    BEGIN
        SELECT 
            c.nombre,
            SUM(v.total) AS TotalGastado
        FROM Clientes c
        JOIN Ventas v
            ON c.id_cliente = v.id_cliente
        WHERE c.id_cliente = @IdCliente
        GROUP BY c.nombre;
    END;
    EXEC ObtenerVentasPorCliente 3;
    ------------------------------------------


     
/* =========================================================
  Manipulacion de procesos almacenados
   ========================================================= */
   CREATE PROC aGREGARcLIENTES
   @nombre VARCHAR(50),
   @direccion VARCHAR(50),
   @telefono VARCHAR(20),
   @correo VARCHAR(100)
   AS
   BEGIN
        INSERT INTO Clientes (nombre, direccion, telefono, correo)
        VALUES (@nombre, @direccion, @telefono, @correo);
    END;
   
   EXEC aGREGARcLIENTES 'User', 'ASA', 'F', 'peulo@gmail.com';
   SELECT * FROM Clientes;

   /* =========================================================
  Trigers
   ========================================================= */
   
    CREATE TRIGGER trg_ActualizarStock
    ON Detalle_Venta
    AFTER INSERT
    AS
    BEGIN

        UPDATE p
        SET p.stock = p.stock - i.cantidad
        FROM Productos p
        JOIN inserted i
            ON p.id_producto = i.id_producto;

    END;

   INSERT INTO Detalle_Venta (id_venta, id_producto, cantidad, precio)
VALUES (10, 3, 1, 1200);

SELECT * FROM Ventas; 



CREATE TRIGGER trg_validar_stock
ON Detalle_Venta
INSTEAD OF INSERT
AS
BEGIN

    -- Verifica si hay stock suficiente
    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN Productos p
        ON i.id_producto = p.id_producto
        WHERE i.cantidad > p.stock
    )
    BEGIN
        PRINT 'Error: No hay suficiente stock para realizar la venta';
        RETURN;
    END

    -- Si el stock es suficiente, se inserta la venta
    INSERT INTO Detalle_Venta (id_venta, id_producto, cantidad, precio)
    SELECT id_venta, id_producto, cantidad, precio
    FROM inserted;

    -- Luego actualiza el stock
    UPDATE p
    SET p.stock = p.stock - i.cantidad
    FROM Productos p
    JOIN inserted i
    ON p.id_producto = i.id_producto;

END;
INSERT INTO Detalle_Venta (id_venta, id_producto, cantidad, precio)
VALUES (1, 1, 50, 8500);


CREATE TRIGGER trg_actualizar_stock_update
ON Detalle_Venta
AFTER UPDATE
AS
BEGIN

UPDATE p
SET p.stock = p.stock - i.cantidad + d.cantidad
FROM Productos p
JOIN inserted i ON p.id_producto = i.id_producto
JOIN deleted d ON d.id_producto = p.id_producto

END;


 /* =========================================================
  Actividad 4
   ========================================================= */
