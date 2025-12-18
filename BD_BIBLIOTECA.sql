-- ============================================
-- BASE DE DATOS BIBLIOTECA SAAS 
-- Para universidades, colegios, academias
-- SQL Server 
-- ============================================

CREATE DATABASE BIBLIOTECA;
GO

USE BIBLIOTECA;
GO

-- ============================================
-- 1. TABLA: Inquilinos (Cada biblioteca/institución)
-- ============================================
CREATE TABLE Inquilinos (
    InquilinoId INT IDENTITY(1,1) PRIMARY KEY,
    Nombre NVARCHAR(200) NOT NULL,
    Codigo NVARCHAR(50) NOT NULL UNIQUE,
    Email NVARCHAR(256) NULL,
    Telefono NVARCHAR(20) NULL,
    EstaActivo BIT NOT NULL DEFAULT 1,
    FechaCreacion DATETIME2 NOT NULL DEFAULT GETUTCDATE()
);
GO

-- ============================================
-- 2. TABLA: Usuarios (Bibliotecarios/Admins)
-- ============================================
CREATE TABLE Usuarios (
    UsuarioId INT IDENTITY(1,1) PRIMARY KEY,
    InquilinoId INT NOT NULL,
    Email NVARCHAR(256) NOT NULL,
    Contrasena NVARCHAR(500) NOT NULL,
    NombreCompleto NVARCHAR(200) NOT NULL,
    Rol NVARCHAR(20) NOT NULL DEFAULT 'Bibliotecario', -- Admin o Bibliotecario
    EstaActivo BIT NOT NULL DEFAULT 1,
    FechaCreacion DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    
    CONSTRAINT FK_Usuarios_Inquilinos FOREIGN KEY (InquilinoId) 
        REFERENCES Inquilinos(InquilinoId),
    CONSTRAINT UQ_Usuarios_Email_Inquilino UNIQUE (InquilinoId, Email)
);
GO

-- ============================================
-- 3. TABLA: Socios (Lectores/Estudiantes)
-- ============================================
CREATE TABLE Socios (
    SocioId INT IDENTITY(1,1) PRIMARY KEY,
    InquilinoId INT NOT NULL,
    Codigo NVARCHAR(50) NOT NULL,
    NombreCompleto NVARCHAR(200) NOT NULL,
    Email NVARCHAR(256) NULL,
    Telefono NVARCHAR(20) NULL,
    TipoSocio NVARCHAR(50) NOT NULL DEFAULT 'Estudiante', -- Estudiante, Docente, Publico
    Estado NVARCHAR(20) NOT NULL DEFAULT 'Activo', -- Activo, Inactivo
    FechaCreacion DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    
    CONSTRAINT FK_Socios_Inquilinos FOREIGN KEY (InquilinoId) 
        REFERENCES Inquilinos(InquilinoId),
    CONSTRAINT UQ_Socios_Codigo_Inquilino UNIQUE (InquilinoId, Codigo)
);
GO

-- ============================================
-- 4. TABLA: Categorias
-- ============================================
CREATE TABLE Categorias (
    CategoriaId INT IDENTITY(1,1) PRIMARY KEY,
    InquilinoId INT NOT NULL,
    Nombre NVARCHAR(100) NOT NULL,
    
    CONSTRAINT FK_Categorias_Inquilinos FOREIGN KEY (InquilinoId) 
        REFERENCES Inquilinos(InquilinoId),
    CONSTRAINT UQ_Categorias_Nombre_Inquilino UNIQUE (InquilinoId, Nombre)
);
GO

-- ============================================
-- 5. TABLA: Libros
-- ============================================
CREATE TABLE Libros (
    LibroId INT IDENTITY(1,1) PRIMARY KEY,
    InquilinoId INT NOT NULL,
    Titulo NVARCHAR(300) NOT NULL,
    Autor NVARCHAR(200) NULL,
    Editorial NVARCHAR(200) NULL,
    ISBN NVARCHAR(20) NULL,
    AnioPublicacion INT NULL,
    CategoriaId INT NULL,
    FechaCreacion DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    
    CONSTRAINT FK_Libros_Inquilinos FOREIGN KEY (InquilinoId) 
        REFERENCES Inquilinos(InquilinoId),
    CONSTRAINT FK_Libros_Categorias FOREIGN KEY (CategoriaId) 
        REFERENCES Categorias(CategoriaId)
);
GO

-- ============================================
-- 6. TABLA: Ejemplares (Copias físicas)
-- ============================================
CREATE TABLE Ejemplares (
    EjemplarId INT IDENTITY(1,1) PRIMARY KEY,
    LibroId INT NOT NULL,
    InquilinoId INT NOT NULL,
    CodigoBarras NVARCHAR(50) NOT NULL UNIQUE,
    Estado NVARCHAR(20) NOT NULL DEFAULT 'Disponible', -- Disponible, Prestado, Mantenimiento
    Ubicacion NVARCHAR(100) NULL,
    FechaCreacion DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    
    CONSTRAINT FK_Ejemplares_Libros FOREIGN KEY (LibroId) 
        REFERENCES Libros(LibroId),
    CONSTRAINT FK_Ejemplares_Inquilinos FOREIGN KEY (InquilinoId) 
        REFERENCES Inquilinos(InquilinoId)
);
GO

-- ============================================
-- 7. TABLA: Prestamos
-- ============================================
CREATE TABLE Prestamos (
    PrestamoId INT IDENTITY(1,1) PRIMARY KEY,
    InquilinoId INT NOT NULL,
    EjemplarId INT NOT NULL,
    SocioId INT NOT NULL,
    FechaPrestamo DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    FechaVencimiento DATETIME2 NOT NULL,
    FechaDevolucion DATETIME2 NULL,
    Estado NVARCHAR(20) NOT NULL DEFAULT 'Activo', -- Activo, Devuelto, Vencido
    RegistradoPorUsuarioId INT NOT NULL,
    
    CONSTRAINT FK_Prestamos_Inquilinos FOREIGN KEY (InquilinoId) 
        REFERENCES Inquilinos(InquilinoId),
    CONSTRAINT FK_Prestamos_Ejemplares FOREIGN KEY (EjemplarId) 
        REFERENCES Ejemplares(EjemplarId),
    CONSTRAINT FK_Prestamos_Socios FOREIGN KEY (SocioId) 
        REFERENCES Socios(SocioId),
    CONSTRAINT FK_Prestamos_Usuarios FOREIGN KEY (RegistradoPorUsuarioId) 
        REFERENCES Usuarios(UsuarioId)
);
GO

-- ============================================
-- 8. TABLA: Reservas (Opcional, si quieres)
-- ============================================
CREATE TABLE Reservas (
    ReservaId INT IDENTITY(1,1) PRIMARY KEY,
    InquilinoId INT NOT NULL,
    LibroId INT NOT NULL,
    SocioId INT NOT NULL,
    FechaReserva DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    Estado NVARCHAR(20) NOT NULL DEFAULT 'Pendiente', -- Pendiente, Cumplida, Cancelada
    
    CONSTRAINT FK_Reservas_Inquilinos FOREIGN KEY (InquilinoId) 
        REFERENCES Inquilinos(InquilinoId),
    CONSTRAINT FK_Reservas_Libros FOREIGN KEY (LibroId) 
        REFERENCES Libros(LibroId),
    CONSTRAINT FK_Reservas_Socios FOREIGN KEY (SocioId) 
        REFERENCES Socios(SocioId)
);
GO

-- ============================================
-- 9. TABLA: Configuracion (Reglas por inquilino)
-- ============================================
CREATE TABLE Configuracion (
    ConfiguracionId INT IDENTITY(1,1) PRIMARY KEY,
    InquilinoId INT NOT NULL,
    DiasPrestamo INT NOT NULL DEFAULT 14,
    MaxRenovaciones INT NOT NULL DEFAULT 2,
    MaxPrestamosPorSocio INT NOT NULL DEFAULT 3,
    
    CONSTRAINT FK_Configuracion_Inquilinos FOREIGN KEY (InquilinoId) 
        REFERENCES Inquilinos(InquilinoId)
);
GO

-- ============================================
-- 10. ÍNDICES IMPORTANTES
-- ============================================
CREATE INDEX IX_Prestamos_InquilinoId_Estado ON Prestamos(InquilinoId, Estado);
CREATE INDEX IX_Ejemplares_LibroId_Estado ON Ejemplares(LibroId, Estado);
CREATE INDEX IX_Socios_InquilinoId_Codigo ON Socios(InquilinoId, Codigo);
CREATE INDEX IX_Libros_InquilinoId_Titulo ON Libros(InquilinoId, Titulo);
GO

-- ============================================
-- 11. VISTA: Dashboard Simple
-- ============================================
CREATE VIEW vw_EstadisticasInquilino AS
SELECT 
    i.InquilinoId,
    i.Nombre,
    (SELECT COUNT(*) FROM Libros WHERE InquilinoId = i.InquilinoId) AS TotalLibros,
    (SELECT COUNT(*) FROM Ejemplares WHERE InquilinoId = i.InquilinoId) AS TotalEjemplares,
    (SELECT COUNT(*) FROM Socios WHERE InquilinoId = i.InquilinoId AND Estado = 'Activo') AS SociosActivos,
    (SELECT COUNT(*) FROM Prestamos WHERE InquilinoId = i.InquilinoId AND Estado = 'Activo') AS PrestamosActivos,
    (SELECT COUNT(*) FROM Prestamos WHERE InquilinoId = i.InquilinoId AND Estado = 'Vencido') AS PrestamosVencidos
FROM Inquilinos i;
GO

-- ============================================
-- 12. VISTA: Préstamos Activos
-- ============================================
CREATE VIEW vw_PrestamosActivos AS
SELECT 
    p.PrestamoId,
    p.FechaPrestamo,
    p.FechaVencimiento,
    DATEDIFF(DAY, GETUTCDATE(), p.FechaVencimiento) AS DiasRestantes,
    s.Codigo AS CodigoSocio,
    s.NombreCompleto AS NombreSocio,
    l.Titulo AS TituloLibro,
    e.CodigoBarras,
    p.Estado
FROM Prestamos p
JOIN Socios s ON p.SocioId = s.SocioId
JOIN Ejemplares e ON p.EjemplarId = e.EjemplarId
JOIN Libros l ON e.LibroId = l.LibroId
WHERE p.Estado = 'Activo';
GO

-- ============================================
-- 13. STORED PROCEDURE: Crear Préstamo
-- ============================================
CREATE PROCEDURE sp_CrearPrestamo
    @InquilinoId INT,
    @EjemplarId INT,
    @SocioId INT,
    @UsuarioId INT,
    @DiasPrestamo INT = 14
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Validar que el ejemplar esté disponible
    IF NOT EXISTS (SELECT 1 FROM Ejemplares WHERE EjemplarId = @EjemplarId AND Estado = 'Disponible')
    BEGIN
        SELECT 0 AS Exito, 'El ejemplar no está disponible' AS Mensaje;
        RETURN;
    END
    
    -- Validar que el socio esté activo
    IF NOT EXISTS (SELECT 1 FROM Socios WHERE SocioId = @SocioId AND Estado = 'Activo')
    BEGIN
        SELECT 0 AS Exito, 'El socio no está activo' AS Mensaje;
        RETURN;
    END
    
    -- Crear el préstamo
    DECLARE @FechaVencimiento DATETIME2 = DATEADD(DAY, @DiasPrestamo, GETUTCDATE());
    
    INSERT INTO Prestamos (InquilinoId, EjemplarId, SocioId, FechaVencimiento, RegistradoPorUsuarioId)
    VALUES (@InquilinoId, @EjemplarId, @SocioId, @FechaVencimiento, @UsuarioId);
    
    -- Actualizar estado del ejemplar
    UPDATE Ejemplares SET Estado = 'Prestado' WHERE EjemplarId = @EjemplarId;
    
    SELECT 1 AS Exito, 'Préstamo creado exitosamente' AS Mensaje, SCOPE_IDENTITY() AS PrestamoId;
END
GO

-- ============================================
-- 14. STORED PROCEDURE: Devolver Libro
-- ============================================
CREATE PROCEDURE sp_DevolverLibro
    @PrestamoId INT
AS
BEGIN
    SET NOCOUNT ON;
    
    DECLARE @EjemplarId INT;
    DECLARE @FechaVencimiento DATETIME2;
    
    -- Obtener datos del préstamo
    SELECT @EjemplarId = EjemplarId, @FechaVencimiento = FechaVencimiento
    FROM Prestamos
    WHERE PrestamoId = @PrestamoId AND Estado = 'Activo';
    
    IF @EjemplarId IS NULL
    BEGIN
        SELECT 0 AS Exito, 'Préstamo no encontrado o ya devuelto' AS Mensaje;
        RETURN;
    END
    
    -- Registrar devolución
    UPDATE Prestamos 
    SET FechaDevolucion = GETUTCDATE(),
        Estado = 'Devuelto'
    WHERE PrestamoId = @PrestamoId;
    
    -- Liberar ejemplar
    UPDATE Ejemplares SET Estado = 'Disponible' WHERE EjemplarId = @EjemplarId;
    
    -- Calcular si hubo retraso
    DECLARE @DiasRetraso INT = DATEDIFF(DAY, @FechaVencimiento, GETUTCDATE());
    IF @DiasRetraso < 0 SET @DiasRetraso = 0;
    
    SELECT 1 AS Exito, 'Libro devuelto exitosamente' AS Mensaje, @DiasRetraso AS DiasRetraso;
END
GO

-- ============================================
-- 15. STORED PROCEDURE: Actualizar Préstamos Vencidos
-- ============================================
CREATE PROCEDURE sp_ActualizarPrestamosVencidos
AS
BEGIN
    SET NOCOUNT ON;
    
    UPDATE Prestamos
    SET Estado = 'Vencido'
    WHERE Estado = 'Activo' 
        AND FechaVencimiento < GETUTCDATE()
        AND FechaDevolucion IS NULL;
    
    SELECT @@ROWCOUNT AS PrestamosActualizados;
END
GO

-- ============================================
-- 16. DATOS DE EJEMPLO (SEED)
-- ============================================

-- Insertar inquilino de ejemplo
INSERT INTO Inquilinos (Nombre, Codigo, Email)
VALUES ('Universidad San Cristóbal', 'USC2024', 'biblioteca@usc.edu.pe');

DECLARE @InquilinoId INT = SCOPE_IDENTITY();

-- Insertar usuario admin
INSERT INTO Usuarios (InquilinoId, Email, Contrasena, NombreCompleto, Rol)
VALUES (@InquilinoId, 'admin@usc.edu.pe', 'hash123', 'María González', 'Admin');

-- Insertar categorías
INSERT INTO Categorias (InquilinoId, Nombre) VALUES 
(@InquilinoId, 'Programación'),
(@InquilinoId, 'Matemáticas'),
(@InquilinoId, 'Física'),
(@InquilinoId, 'Literatura');

-- Insertar configuración
INSERT INTO Configuracion (InquilinoId, DiasPrestamo, MaxRenovaciones, MaxPrestamosPorSocio)
VALUES (@InquilinoId, 14, 2, 3);

GO
