CREATE DATABASE db_tf
GO

USE db_tf
GO

-- Created by Vertabelo (http://vertabelo.com)
-- Last modification date: 2024-10-21 01:15:39.611

-- tables
-- Table: Boleta
CREATE TABLE Boleta (
    idBoleta int  NOT NULL IDENTITY,
    FechaEmision datetime  NOT NULL,
    Total decimal(4,2)  NOT NULL,
    Eliminado bit  NOT NULL,
    UsuarioCreadorId int  NOT NULL,
    FechaCreacion datetime  NOT NULL,
    UsuarioModificadorId int  NOT NULL,
    FechaModificacion datetime  NOT NULL,
    idSucursal int  NOT NULL,
    CONSTRAINT Boleta_pk PRIMARY KEY  (idBoleta)
);

-- Table: Categoria
CREATE TABLE Categoria (
    idCategoria int  NOT NULL IDENTITY,
    Nombre nvarchar(30)  NOT NULL,
    Eliminado bit  NOT NULL,
    UsuarioCreadorId int  NOT NULL,
    FechaCreacion datetime  NOT NULL,
    UsuarioModificadorId int  NOT NULL,
    FechaModificacion datetime  NOT NULL,
    CONSTRAINT Categoria_pk PRIMARY KEY  (idCategoria)
);

-- Table: DetalleBoleta
CREATE TABLE DetalleBoleta (
    idDetalleBoleta int  NOT NULL IDENTITY,
    idBoleta int  NOT NULL,
    idProducto int  NOT NULL,
    CantidadProducto int  NOT NULL,
    Subtotal decimal(4,2)  NOT NULL,
    UsuarioCreadorId int  NOT NULL,
    FechaCreacion datetime  NOT NULL,
    UsuarioModificadorId int  NOT NULL,
    FechaModificacion datetime  NOT NULL,
    CONSTRAINT DetalleBoleta_pk PRIMARY KEY  (idDetalleBoleta)
);

-- Table: Inventario
CREATE TABLE Inventario (
    idInventario int  NOT NULL IDENTITY,
    StockTotal int  NOT NULL,
    UsuarioCreadorId int  NOT NULL,
    FechaCreacion datetime  NOT NULL,
    UsuarioModificadorId int  NOT NULL,
    FechaModificacion datetime  NOT NULL,
    idSucursal int  NOT NULL,
    CONSTRAINT Inventario_pk PRIMARY KEY  (idInventario)
);

-- Table: Producto
CREATE TABLE Producto (
    idProducto int  NOT NULL IDENTITY,
    Nombre nvarchar(30)  NOT NULL,
    Descripcion nvarchar(500)  NOT NULL,
    CantidadTotal int  NOT NULL,
    PrecioProducto money  NOT NULL,
    Eliminado bit  NOT NULL,
    UsuarioCreadorId int  NOT NULL,
    FechaCreacion datetime  NOT NULL,
    UsuarioModificadorId int  NOT NULL,
    FechaModificacion datetime  NOT NULL,
    idCategoria int  NOT NULL,
    CONSTRAINT Producto_pk PRIMARY KEY  (idProducto)
);

-- Table: ProductoInventario
CREATE TABLE ProductoInventario (
    idProductoInventario int  NOT NULL IDENTITY,
    idProducto int  NOT NULL,
    idInventario int  NOT NULL,
    Stock int  NOT NULL,
    UsuarioCreadorId int  NOT NULL,
    FechaCreacion datetime  NOT NULL,
    UsuarioModificadorId int  NOT NULL,
    FechaModificacion datetime  NOT NULL,
    CONSTRAINT ProductoInventario_pk PRIMARY KEY  (idProductoInventario)
);

-- Table: Sucursal
CREATE TABLE Sucursal (
    idSucursal int  NOT NULL IDENTITY,
    Nombre nvarchar(50)  NOT NULL,
    Distrito nvarchar(50)  NOT NULL,
    Eliminado bit  NOT NULL,
    UsuarioCreadorId int  NOT NULL,
    FechaCreacion datetime  NOT NULL,
    UsuarioModificacdorId int  NOT NULL,
    FechaModificacion datetime  NOT NULL,
    CONSTRAINT Sucursal_pk PRIMARY KEY  (idSucursal)
);

-- Table: Vendedor
CREATE TABLE Trabajador (
    idTrabajador int  NOT NULL IDENTITY,
    Nombre nvarchar(50)  NOT NULL,
    Apellido nvarchar(50)  NOT NULL,
    NombreUsuario nvarchar(50)  NOT NULL,
    CorreoElectronico nvarchar(80)  NOT NULL,
    Contrasenia nvarchar(15)  NOT NULL,
    Eliminado bit  NOT NULL,
    UsuarioCreadorId int  NOT NULL,
    FechaCreacion datetime  NOT NULL,
    UsuarioModificacdorId int  NOT NULL,
    FechaModificacion datetime  NOT NULL,
    CONSTRAINT Trabajador_pk PRIMARY KEY  (idTrabajador)
);

-- foreign keys
-- Reference: Boleta_Sucursal (table: Boleta)
ALTER TABLE Boleta ADD CONSTRAINT Boleta_Sucursal
    FOREIGN KEY (idSucursal)
    REFERENCES Sucursal (idSucursal);

-- Reference: DetalleBoleta_Boletas (table: DetalleBoleta)
ALTER TABLE DetalleBoleta ADD CONSTRAINT DetalleBoleta_Boletas
    FOREIGN KEY (idBoleta)
    REFERENCES Boleta (idBoleta);

-- Reference: DetalleBoleta_Productos (table: DetalleBoleta)
ALTER TABLE DetalleBoleta ADD CONSTRAINT DetalleBoleta_Productos
    FOREIGN KEY (idProducto)
    REFERENCES Producto (idProducto);

-- Reference: Inventario_Sucursal (table: Inventario)
ALTER TABLE Inventario ADD CONSTRAINT Inventario_Sucursal
    FOREIGN KEY (idSucursal)
    REFERENCES Sucursal (idSucursal);

-- Reference: ProductoInventario_Inventario (table: ProductoInventario)
ALTER TABLE ProductoInventario ADD CONSTRAINT ProductoInventario_Inventario
    FOREIGN KEY (idInventario)
    REFERENCES Inventario (idInventario);

-- Reference: ProductoInventario_Producto (table: ProductoInventario)
ALTER TABLE ProductoInventario ADD CONSTRAINT ProductoInventario_Producto
    FOREIGN KEY (idProducto)
    REFERENCES Producto (idProducto);

-- Reference: Producto_Categoria (table: Producto)
ALTER TABLE Producto ADD CONSTRAINT Producto_Categoria
    FOREIGN KEY (idCategoria)
    REFERENCES Categoria (idCategoria);

-- End of file.

-- Procedimientos
CREATE PROCEDURE ObtenerProductosConMenosStock
    @idSucursal INT
AS
BEGIN
	SELECT	P.idProducto AS [idProducto],
			P.Nombre AS [Nombre],
			P.Descripcion AS [Descripcion],
			T.Stock AS [Stock],
			P.PrecioProducto AS [PrecioProducto]
	FROM Producto P
	INNER JOIN
	(
		SELECT	X.idProducto AS [idProducto], 
				X.Stock AS [Stock]
		FROM ProductoInventario X
		WHERE X.idInventario = 
		(
			SELECT I.idInventario FROM Inventario I
			WHERE I.idSucursal = @idSucursal
		) AND (X.Stock < 10)
	) T
	ON P.idProducto = T.idProducto
END



CREATE PROCEDURE ObtenerProductosMasVendidos
    @idSucursal INT
AS
BEGIN
	SELECT	P.idProducto AS [idProducto],
			P.Nombre AS [Nombre],
			P.Descripcion AS [Descripcion],
			W.nroVentas AS [NroVentas],
			P.PrecioProducto AS [PrecioProducto]
			FROM Producto P
	INNER JOIN
	(SELECT	AparicionesProducto.idProducto AS [idProducto],
		AparicionesProducto.Apariciones AS [nroVentas]
		FROM
		(
			SELECT	X.idProducto AS idProducto,
					COUNT(X.idProducto) AS [Apariciones]
			FROM DetalleBoleta X
			INNER JOIN Boleta B ON X.idBoleta = B.idBoleta
			WHERE B.idSucursal = @idSucursal
			GROUP BY X.idProducto
		) AS AparicionesProducto
		WHERE AparicionesProducto.Apariciones = 
		(
			SELECT MAX(T.Apariciones) FROM
			(
				SELECT	X.idProducto AS idProducto,
						COUNT(X.idProducto) AS [Apariciones]
				FROM DetalleBoleta X
				INNER JOIN Boleta B ON X.idBoleta = B.idBoleta
				WHERE B.idSucursal = @idSucursal
				GROUP BY X.idProducto
			) AS T
		)
	) AS W
	ON W.idProducto = P.idProducto
END


CREATE PROCEDURE ObtenerCategoriasMasVendidos
    @idSucursal INT
AS
BEGIN
	SELECT C.idCategoria AS [idCategoria],
		   C.Nombre AS [Nombre],
		   W.nroVentas AS [NroVentas]
	FROM Categoria C
	INNER JOIN
	(
		SELECT AparicionesCategoria.idCategoria AS [idCategoria],
			   AparicionesCategoria.Apariciones AS [nroVentas]
		FROM
		(
			SELECT P.idCategoria AS idCategoria,
				   COUNT(X.idProducto) AS [Apariciones]
			FROM DetalleBoleta X
			INNER JOIN Boleta B ON X.idBoleta = B.idBoleta
			INNER JOIN Producto P ON X.idProducto = P.idProducto
			WHERE B.idSucursal = @idSucursal
			GROUP BY P.idCategoria
		) AS AparicionesCategoria
		WHERE AparicionesCategoria.Apariciones = 
		(
			SELECT MAX(T.Apariciones) 
			FROM
			(
				SELECT P.idCategoria AS idCategoria,
					   COUNT(X.idProducto) AS [Apariciones]
				FROM DetalleBoleta X
				INNER JOIN Boleta B ON X.idBoleta = B.idBoleta
				INNER JOIN Producto P ON X.idProducto = P.idProducto
				WHERE B.idSucursal = @idSucursal
				GROUP BY P.idCategoria
			) AS T
		)
	) AS W
	ON W.idCategoria = C.idCategoria
END

CREATE PROCEDURE ObtenerSucursalesConMasVentas
AS
BEGIN
	SELECT	S.idSucursal AS [idSucursal],
		S.Nombre AS [Nombre],
		S.Distrito AS [Distrito],
		W.cantidadVentas AS [CantidadVentas]
FROM Sucursal S
INNER JOIN 
(
	SELECT	T.idSucursal,
			T.cantidadVentas
	FROM
	(
		SELECT	S.idSucursal AS [idSucursal],
				COUNT(S.idSucursal) AS [cantidadVentas]
		FROM Boleta B
		INNER JOIN Sucursal S ON B.idSucursal = S.idSucursal
		GROUP BY S.idSucursal
	) AS T
	WHERE T.cantidadVentas =
	(
		SELECT MAX(T.cantidadVentas) 
		FROM
		(
			SELECT	S.idSucursal AS [idSucursal],
					COUNT(S.idSucursal) AS [cantidadVentas]
			FROM Boleta B
			INNER JOIN Sucursal S ON B.idSucursal = S.idSucursal
			GROUP BY S.idSucursal
		) AS T
	)

) AS W
ON W.idSucursal = S.idSucursal
END

------------------------------

INSERT INTO [Sucursal] ("Nombre", "Distrito", "Eliminado", "UsuarioCreadorId", "FechaCreacion", "UsuarioModificacdorId", "FechaModificacion")
VALUES ('Tambo Arenales', 'Lince', 0, 1, GETUTCDATE(), 1, GETUTCDATE()),
       ('Tambo Venezuela', 'Breña', 0, 1, GETUTCDATE(), 1, GETUTCDATE()),
       ('Tambo Quechuas', 'Ate', 0, 1, GETUTCDATE(), 1, GETUTCDATE()),
       ('Tambo Garzon', 'Jesus Maria', 0, 1, GETUTCDATE(), 1, GETUTCDATE()),
       ('Tambo Lima SM', 'San Miguel', 0, 1, GETUTCDATE(), 1, GETUTCDATE());
GO

INSERT INTO [Trabajador] ("Nombre", "Apellido", "NombreUsuario", "CorreoElectronico", "Contrasenia", "Eliminado", "UsuarioCreadorId", "FechaCreacion", "UsuarioModificacdorId", "FechaModificacion")
VALUES 
('Elvis', 'Larico', 'admin', 'administrator@gmail.com', 'admin123', 0, 1, GETUTCDATE(), 1, GETUTCDATE()),
('Adrian', 'Ruiz', 'Adrian_R', 'adrian_ruiz004@example.com', 'adrian2024', 0, 1, GETUTCDATE(), 1, GETUTCDATE()),
('Juan', 'Perez', 'juan_p', 'juan.perez@example.com', 'juan2024', 0, 1, GETUTCDATE(), 1, GETUTCDATE()),
('Ana', 'Lopez', 'ana_l', 'ana.lopez@example.com', 'ana2024', 0, 1, GETUTCDATE(), 1, GETUTCDATE()),
('Fabian', 'Palomino', 'fabian_c', 'palomino_fab@example.com', 'correa2024', 0, 1, GETUTCDATE(), 1, GETUTCDATE()),
('Stefany', 'Peña', 'stefany_p', 'stefany_p@example.com', 'alexandra2024', 0, 1, GETUTCDATE(), 1, GETUTCDATE()),
('Joao', 'Ñaña', 'joao_f', 'faviano_2024@example.com', 'fav2024', 0, 1, GETUTCDATE(), 1, GETUTCDATE());
GO

INSERT INTO [Categoria] ("Nombre", "Eliminado", "UsuarioCreadorId", "FechaCreacion", "UsuarioModificadorId", "FechaModificacion")
VALUES 
('Confiteria', 0, 1, GETUTCDATE(), 1, GETUTCDATE()),
('Cuidado personal', 0, 1, GETUTCDATE(), 1, GETUTCDATE()),
('Cervezas', 0, 1, GETUTCDATE(), 1, GETUTCDATE()),
('Pack Licores', 0, 1, GETUTCDATE(), 1, GETUTCDATE()),
('Comidas', 0, 1, GETUTCDATE(), 1, GETUTCDATE()),
('Listo para tomar', 0, 1, GETUTCDATE(), 1, GETUTCDATE()),
('Aguas y gaseosas', 0, 1, GETUTCDATE(), 1, GETUTCDATE()),
('Cigarros y vapes', 0, 1, GETUTCDATE(), 1, GETUTCDATE()),
('Helados', 0, 1, GETUTCDATE(), 1, GETUTCDATE()),
('Piqueos y snacks', 0, 1, GETUTCDATE(), 1, GETUTCDATE()),
('Huevos y lácteos', 0, 1, GETUTCDATE(), 1, GETUTCDATE()),
('Panes y kekes', 0, 1, GETUTCDATE(), 1, GETUTCDATE())
GO



INSERT INTO [Producto] ("Nombre", "Descripcion", "CantidadTotal", "PrecioProducto", "Eliminado", "UsuarioCreadorId", "FechaCreacion", "UsuarioModificadorId", "FechaModificacion", "idCategoria")
VALUES 
('Coca Cola', 'Gaseosa Coca Cola 500 ml', 150, 3.00, 0, 1, GETUTCDATE(), 1, GETUTCDATE(), 5), -- Actualizado
('Pack Ron', '1 Ron Mandatario 700 Ml + 1 Coca Cola 1.5 Lt + 1 Hielo 1.5 Kg', 120, 58.70, 0, 1, GETUTCDATE(), 1, GETUTCDATE(), 2), 
('Shampoo Herbal', 'Shampoo natural de hierbas 400 ml', 130, 4.5, 0, 1, GETUTCDATE(), 1, GETUTCDATE(), 13), 
('Pack FourLoko & Energizante', '1 Rtd Four Loko Purple 473 Ml + 1 Energizante Monster Energy Ultra 473 Ml', 110, 20.50, 0, 1, GETUTCDATE(), 1, GETUTCDATE(), 4), 
('Vapeador Electronico', 'Vapeador Electronico Geekbar Meloso Mini Blueberry Ice 1500 Puff 1 und', 140, 32.00, 0, 1, GETUTCDATE(), 1, GETUTCDATE(), 6), 
('Helado Donofrio Peziduri', 'Helado Donofrio Peziduri Chocochips Cremoso 900 ml', 115, 15.90, 0, 1, GETUTCDATE(), 1, GETUTCDATE(), 7), 
('Tiyapuy', 'Papas Nativas Amarillas Tiyapuy 160 gr', 160, 8.90, 0, 1, GETUTCDATE(), 1, GETUTCDATE(), 8),
('Leche Gloria', 'Leche Gloria Light Lata 395 gr', 130, 4.40, 0, 1, GETUTCDATE(), 1, GETUTCDATE(), 9), 
('Turrón de Doña Pepa', 'Turrón de Doña Pepa La Vita Panettiere 400 gr', 180, 10.90, 0, 1, GETUTCDATE(), 1, GETUTCDATE(), 10), 
('Cerveza Heineken Six Pack', 'Cerveza Heineken Six Pack Botella 330 ml', 140, 38.90, 0, 1, GETUTCDATE(), 1, GETUTCDATE(), 1), 
('Ron Bacardi', 'Ron Bacardi Carta Oro 750 ml', 105, 48.90, 0, 1, GETUTCDATE(), 1, GETUTCDATE(), 2), 
('Máquina De Afeitar Gillete', 'Máquina De Afeitar Gillete Pivot 1 und', 160, 4.00, 0, 1, GETUTCDATE(), 1, GETUTCDATE(), 13), 
('Four Loko Blue', 'RTD Four Loko Blue 473 ml', 120, 11.00, 0, 1, GETUTCDATE(), 1, GETUTCDATE(), 4), 
('Bebida Schweppes', 'Bebida Carbonatada Schweppes Citrus 1.5 L', 175, 7.90, 0, 1, GETUTCDATE(), 1, GETUTCDATE(), 5),
('Cigarro Marlboro', 'Cigarro Marlboro Kretek Mint Ks 20', 110, 19.50, 0, 1, GETUTCDATE(), 1, GETUTCDATE(), 6),
('Helado Donofrio', 'Helado Donofrio Peziduri Sandwich Vainilla 900 ml', 130, 22.90, 0, 1, GETUTCDATE(), 1, GETUTCDATE(), 7), 
('Chocolate M&M', 'Chocolate M&Ms Milk 47.9 g', 145, 5.90, 0, 1, GETUTCDATE(), 1, GETUTCDATE(), 8), 
('Yogurt Gloria', 'Yogurt Gloria Fresa 1 L', 150, 7.20, 0, 1, GETUTCDATE(), 1, GETUTCDATE(), 9),
('Velas de Cumpleaños', '', 190, 1.0, 0, 1, GETUTCDATE(), 1, GETUTCDATE(), 12); 
GO


INSERT INTO [Inventario] ("StockTotal", "UsuarioCreadorId", "FechaCreacion", "UsuarioModificadorId", "FechaModificacion", "idSucursal")
VALUES 
(0, 1, GETUTCDATE(), 1, GETUTCDATE(), 1),
(0, 1, GETUTCDATE(), 1, GETUTCDATE(), 2),
(0, 1, GETUTCDATE(), 1, GETUTCDATE(), 3),
(0, 1, GETUTCDATE(), 1, GETUTCDATE(), 4),
(0, 1, GETUTCDATE(), 1, GETUTCDATE(), 5);
GO


-- ProductoInventario
-- Inventario 1
INSERT INTO [ProductoInventario] ("idProducto", "idInventario", "Stock", "UsuarioCreadorId", "FechaCreacion", "UsuarioModificadorId", "FechaModificacion")
VALUES
(1, 1, 25, 1, GETUTCDATE(), 1, GETUTCDATE()),
(2, 1, 30, 1, GETUTCDATE(), 1, GETUTCDATE()),
(3, 1, 35, 1, GETUTCDATE(), 1, GETUTCDATE()),
(4, 1, 22, 1, GETUTCDATE(), 1, GETUTCDATE()),
(5, 1, 28, 1, GETUTCDATE(), 1, GETUTCDATE()),
(6, 1, 33, 1, GETUTCDATE(), 1, GETUTCDATE()),
(7, 1, 38, 1, GETUTCDATE(), 1, GETUTCDATE()),
(8, 1, 40, 1, GETUTCDATE(), 1, GETUTCDATE());

-- Inventario 2
INSERT INTO [ProductoInventario] ("idProducto", "idInventario", "Stock", "UsuarioCreadorId", "FechaCreacion", "UsuarioModificadorId", "FechaModificacion")
VALUES
(9, 2, 30, 1, GETUTCDATE(), 1, GETUTCDATE()),
(10, 2, 35, 1, GETUTCDATE(), 1, GETUTCDATE()),
(11, 2, 38, 1, GETUTCDATE(), 1, GETUTCDATE()),
(12, 2, 23, 1, GETUTCDATE(), 1, GETUTCDATE()),
(13, 2, 27, 1, GETUTCDATE(), 1, GETUTCDATE()),
(14, 2, 32, 1, GETUTCDATE(), 1, GETUTCDATE()),
(15, 2, 26, 1, GETUTCDATE(), 1, GETUTCDATE()),
(16, 2, 35, 1, GETUTCDATE(), 1, GETUTCDATE());

-- Inventario 3
INSERT INTO [ProductoInventario] ("idProducto", "idInventario", "Stock", "UsuarioCreadorId", "FechaCreacion", "UsuarioModificadorId", "FechaModificacion")
VALUES
(17, 3, 22, 1, GETUTCDATE(), 1, GETUTCDATE()),
(18, 3, 28, 1, GETUTCDATE(), 1, GETUTCDATE()),
(19, 3, 33, 1, GETUTCDATE(), 1, GETUTCDATE()),
(20, 3, 40, 1, GETUTCDATE(), 1, GETUTCDATE()),
(1, 3, 37, 1, GETUTCDATE(), 1, GETUTCDATE()),
(2, 3, 24, 1, GETUTCDATE(), 1, GETUTCDATE()),
(3, 3, 29, 1, GETUTCDATE(), 1, GETUTCDATE()),
(4, 3, 36, 1, GETUTCDATE(), 1, GETUTCDATE());

-- Inventario 4
INSERT INTO [ProductoInventario] ("idProducto", "idInventario", "Stock", "UsuarioCreadorId", "FechaCreacion", "UsuarioModificadorId", "FechaModificacion")
VALUES
(5, 4, 32, 1, GETUTCDATE(), 1, GETUTCDATE()),
(6, 4, 38, 1, GETUTCDATE(), 1, GETUTCDATE()),
(7, 4, 25, 1, GETUTCDATE(), 1, GETUTCDATE()),
(8, 4, 29, 1, GETUTCDATE(), 1, GETUTCDATE()),
(9, 4, 34, 1, GETUTCDATE(), 1, GETUTCDATE()),
(10, 4, 41, 1, GETUTCDATE(), 1, GETUTCDATE()),
(11, 4, 36, 1, GETUTCDATE(), 1, GETUTCDATE()),
(12, 4, 27, 1, GETUTCDATE(), 1, GETUTCDATE());

-- Inventario 5
INSERT INTO [ProductoInventario] ("idProducto", "idInventario", "Stock", "UsuarioCreadorId", "FechaCreacion", "UsuarioModificadorId", "FechaModificacion")
VALUES
(13, 5, 30, 1, GETUTCDATE(), 1, GETUTCDATE()),
(14, 5, 35, 1, GETUTCDATE(), 1, GETUTCDATE()),
(15, 5, 40, 1, GETUTCDATE(), 1, GETUTCDATE()),
(16, 5, 23, 1, GETUTCDATE(), 1, GETUTCDATE()),
(17, 5, 27, 1, GETUTCDATE(), 1, GETUTCDATE()),
(18, 5, 32, 1, GETUTCDATE(), 1, GETUTCDATE()),
(19, 5, 26, 1, GETUTCDATE(), 1, GETUTCDATE()),
(20, 5, 35, 1, GETUTCDATE(), 1, GETUTCDATE());
GO