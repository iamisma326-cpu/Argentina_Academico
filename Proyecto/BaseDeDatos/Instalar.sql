-- INSTALACIÓN COMPLETA PARA SSMS. Ejecutar todo con F5.
-- Crea ArgentinaAcademico; no modifica ArgentinaWebForms.
-- Datos ficticios y unidades ilustrativas para prácticas.
-- Repetir conserva cuentas y documentos existentes; no reinicia contraseñas.
USE master;


GO
IF DB_ID(N'ArgentinaAcademico') IS NULL
    CREATE DATABASE ArgentinaAcademico;


GO
USE ArgentinaAcademico;


GO
SET XACT_ABORT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;

BEGIN TRANSACTION;


GO
IF OBJECT_ID(N'dbo.Usuarios', N'U') IS NULL
    CREATE TABLE Usuarios (
        Id           INT            IDENTITY PRIMARY KEY,
        Login        NVARCHAR (80)  NOT NULL UNIQUE,
        Nombre       NVARCHAR (150) NOT NULL,
        Rol          VARCHAR (20)   NOT NULL CHECK (Rol IN ('Alumno', 'Tesoreria', 'Secretaria', 'Administracion', 'Administrador', 'Soporte', 'Direccion')),
        Clave        NVARCHAR (300) NOT NULL,
        Activo       BIT            DEFAULT 1 NOT NULL,
        Fallos       INT            DEFAULT 0 NOT NULL,
        Bloqueo      DATETIME2      NULL,
        CambiarClave BIT            DEFAULT 1 NOT NULL,
        Correo       NVARCHAR (254) NULL
    );

IF OBJECT_ID(N'dbo.Carreras', N'U') IS NULL
    CREATE TABLE Carreras (
        Id                INT            PRIMARY KEY,
        Nombre            NVARCHAR (150) NOT NULL,
        AdmiteIngresantes BIT            NOT NULL
    );

IF OBJECT_ID(N'dbo.Estudiantes', N'U') IS NULL
    CREATE TABLE Estudiantes (
        Id         INT           IDENTITY PRIMARY KEY,
        UsuarioId  INT           NOT NULL UNIQUE FOREIGN KEY REFERENCES Usuarios (Id),
        Dni        CHAR (8)      NOT NULL UNIQUE,
        CarreraId  INT           NOT NULL FOREIGN KEY REFERENCES Carreras (Id),
        Ciclo      INT           NOT NULL CHECK (Ciclo BETWEEN 1 AND 6),
        Seccion    NVARCHAR (10) NOT NULL,
        Turno      NVARCHAR (20) NOT NULL CHECK (Turno IN (N'Diurno', N'Nocturno')),
        Ingresante BIT           NOT NULL
    );

IF OBJECT_ID(N'dbo.Periodos', N'U') IS NULL
    CREATE TABLE Periodos (
        Id     INT             IDENTITY PRIMARY KEY,
        Nombre NVARCHAR (30)   NOT NULL,
        Inicio DATE            NOT NULL,
        Fin    DATE            NOT NULL,
        Activo BIT             NOT NULL,
        Tarifa DECIMAL (10, 2) NOT NULL CHECK (Tarifa > 0)
    );

IF OBJECT_ID(N'dbo.Unidades', N'U') IS NULL
    CREATE TABLE Unidades (
        Id        INT            IDENTITY PRIMARY KEY,
        CarreraId INT            NOT NULL FOREIGN KEY REFERENCES Carreras (Id),
        Ciclo     INT            NOT NULL,
        Nombre    NVARCHAR (150) NOT NULL,
        Creditos  INT            NOT NULL CHECK (Creditos BETWEEN 1 AND 24)
    );

IF OBJECT_ID(N'dbo.Vacantes', N'U') IS NULL
    CREATE TABLE Vacantes (
        PeriodoId   INT           NOT NULL FOREIGN KEY REFERENCES Periodos (Id),
        CarreraId   INT           NOT NULL FOREIGN KEY REFERENCES Carreras (Id),
        Ciclo       INT           NOT NULL,
        Turno       NVARCHAR (20) NOT NULL,
        Disponibles INT           NOT NULL CHECK (Disponibles >= 0),
        PRIMARY KEY (PeriodoId, CarreraId, Ciclo, Turno)
    );

IF OBJECT_ID(N'dbo.Expedientes', N'U') IS NULL
    CREATE TABLE Expedientes (
        Id                INT             IDENTITY PRIMARY KEY,
        EstudianteId      INT             NOT NULL FOREIGN KEY REFERENCES Estudiantes (Id),
        PeriodoId         INT             NOT NULL FOREIGN KEY REFERENCES Periodos (Id),
        CarreraId         INT             NOT NULL FOREIGN KEY REFERENCES Carreras (Id),
        Ciclo             INT             NOT NULL,
        Seccion           NVARCHAR (10)   NOT NULL,
        Turno             NVARCHAR (20)   NOT NULL,
        Tipo              NVARCHAR (30)   NOT NULL,
        Estado            NVARCHAR (40)   DEFAULT N'Pendiente de voucher' NOT NULL,
        Monto             DECIMAL (10, 2) NOT NULL,
        Operacion         NVARCHAR (40)   NULL,
        FechaPago         DATE            NULL,
        Canal             NVARCHAR (40)   NULL,
        PagoValidado      BIT             DEFAULT 0 NOT NULL,
        AcademicaCompleta BIT             DEFAULT 0 NOT NULL,
        FotoValidada      BIT             DEFAULT 0 NOT NULL,
        Motivo            NVARCHAR (1000) DEFAULT '' NOT NULL,
        Creado            DATETIME2       DEFAULT SYSUTCDATETIME() NOT NULL,
        ValidadorId       INT             NULL FOREIGN KEY REFERENCES Usuarios (Id),
        Validado          DATETIME2       NULL,
        SecretarioId      INT             NULL FOREIGN KEY REFERENCES Usuarios (Id),
        Confirmado        DATETIME2       NULL,
        Referencia        NVARCHAR (150)  NULL,
        EntradaCola       DATETIME2       DEFAULT SYSUTCDATETIME() NOT NULL,
        TramiteOrigenId   INT             NULL,
        SaldoFraccionado  DECIMAL (10, 2) DEFAULT 0 NOT NULL,
        CONSTRAINT UX_Expediente UNIQUE (EstudianteId, PeriodoId)
    );

IF OBJECT_ID(N'dbo.Selecciones', N'U') IS NULL
    CREATE TABLE Selecciones (
        ExpedienteId INT            NOT NULL FOREIGN KEY REFERENCES Expedientes (Id),
        UnidadId     INT            NOT NULL FOREIGN KEY REFERENCES Unidades (Id),
        Nombre       NVARCHAR (150) NOT NULL,
        Creditos     INT            NOT NULL,
        PRIMARY KEY (ExpedienteId, UnidadId)
    );

IF OBJECT_ID(N'dbo.Archivos', N'U') IS NULL
    CREATE TABLE Archivos (
        Id           INT             IDENTITY PRIMARY KEY,
        ExpedienteId INT             NOT NULL FOREIGN KEY REFERENCES Expedientes (Id),
        Clase        VARCHAR (15)    NOT NULL CHECK (Clase IN ('Boleta', 'Voucher', 'Foto')),
        Nombre       NVARCHAR (150)  NOT NULL,
        Mime         VARCHAR (50)    NOT NULL,
        Contenido    VARBINARY (MAX) NOT NULL,
        Creado       DATETIME2       DEFAULT SYSUTCDATETIME() NOT NULL
    );

IF OBJECT_ID(N'dbo.Eventos', N'U') IS NULL
    CREATE TABLE Eventos (
        Id           INT             IDENTITY PRIMARY KEY,
        ExpedienteId INT             NOT NULL FOREIGN KEY REFERENCES Expedientes (Id),
        UsuarioId    INT             NOT NULL FOREIGN KEY REFERENCES Usuarios (Id),
        Accion       NVARCHAR (100)  NOT NULL,
        Detalle      NVARCHAR (1000) NOT NULL,
        Fecha        DATETIME2       DEFAULT SYSUTCDATETIME() NOT NULL
    );

IF OBJECT_ID(N'dbo.Auditoria', N'U') IS NULL
    CREATE TABLE Auditoria (
        Id      INT             IDENTITY PRIMARY KEY,
        Actor   INT             FOREIGN KEY REFERENCES Usuarios (Id),
        Accion  NVARCHAR (80)  ,
        Detalle NVARCHAR (1000),
        Fecha   DATETIME2       DEFAULT SYSUTCDATETIME() NOT NULL
    );

IF OBJECT_ID(N'dbo.Feriados', N'U') IS NULL
    CREATE TABLE Feriados (
        Fecha       DATE           PRIMARY KEY,
        Descripcion NVARCHAR (100)
    );

IF OBJECT_ID(N'dbo.CatalogoTramites', N'U') IS NULL
    CREATE TABLE CatalogoTramites (
        Codigo     VARCHAR (10)    PRIMARY KEY,
        Nombre     NVARCHAR (180) ,
        Requisitos NVARCHAR (2000),
        Importe    DECIMAL (10, 2) NOT NULL CHECK (Importe >= 0),
        Dias       INT             NULL CHECK (Dias > 0),
        Oficina    VARCHAR (20)   ,
        Previa     BIT             DEFAULT 0 NOT NULL,
        Limite     DATE            NULL,
        Activo     BIT             DEFAULT 1 NOT NULL
    );

IF OBJECT_ID(N'dbo.Tramites', N'U') IS NULL
    CREATE TABLE Tramites (
        Id           INT             IDENTITY PRIMARY KEY,
        UsuarioId    INT             FOREIGN KEY REFERENCES Usuarios (Id),
        Codigo       VARCHAR (10)    FOREIGN KEY REFERENCES CatalogoTramites (Codigo),
        Concepto     NVARCHAR (180) ,
        Requisitos   NVARCHAR (2000),
        Monto        DECIMAL (10, 2),
        Oficina      VARCHAR (20)   ,
        PeriodoId    INT             FOREIGN KEY REFERENCES Periodos (Id),
        Estado       NVARCHAR (40)  ,
        Retorno      NVARCHAR (40)  ,
        Motivo       NVARCHAR (1000) DEFAULT '' NOT NULL,
        Operacion    NVARCHAR (40)   NULL,
        FechaPago    DATE            NULL,
        PagoValidado BIT             DEFAULT 0 NOT NULL,
        Creado       DATETIME2       DEFAULT SYSUTCDATETIME() NOT NULL,
        Entrada      DATETIME2       DEFAULT SYSUTCDATETIME() NOT NULL,
        Vence        DATE            NULL,
        OrigenId     INT             NULL FOREIGN KEY REFERENCES Tramites (Id)
    );

IF OBJECT_ID(N'dbo.TramiteArchivos', N'U') IS NULL
    CREATE TABLE TramiteArchivos (
        Id        INT             IDENTITY PRIMARY KEY,
        TramiteId INT             FOREIGN KEY REFERENCES Tramites (Id),
        Clase     VARCHAR (20)   ,
        Nombre    NVARCHAR (150) ,
        Contenido VARBINARY (MAX),
        Creado    DATETIME2       DEFAULT SYSUTCDATETIME() NOT NULL
    );

IF OBJECT_ID(N'dbo.TramiteEventos', N'U') IS NULL
    CREATE TABLE TramiteEventos (
        Id        INT             IDENTITY PRIMARY KEY,
        TramiteId INT             FOREIGN KEY REFERENCES Tramites (Id),
        UsuarioId INT             FOREIGN KEY REFERENCES Usuarios (Id),
        Accion    NVARCHAR (60)  ,
        Detalle   NVARCHAR (1000),
        Fecha     DATETIME2       DEFAULT SYSUTCDATETIME() NOT NULL
    );

IF OBJECT_ID(N'dbo.Alertas', N'U') IS NULL
    CREATE TABLE Alertas (
        Id          INT            IDENTITY PRIMARY KEY,
        Origen      VARCHAR (10)  ,
        SolicitudId INT           ,
        Etapa       DATETIME2     ,
        Rol         VARCHAR (20)  ,
        Mensaje     NVARCHAR (300),
        Creado      DATETIME2      DEFAULT SYSUTCDATETIME() NOT NULL,
        CONSTRAINT UX_Alerta UNIQUE (Origen, SolicitudId, Etapa, Rol)
    );

IF OBJECT_ID(N'dbo.Incidencias', N'U') IS NULL
    CREATE TABLE Incidencias (
        Id          INT             IDENTITY PRIMARY KEY,
        UsuarioId   INT             FOREIGN KEY REFERENCES Usuarios (Id),
        Asunto      NVARCHAR (150) ,
        Detalle     NVARCHAR (1000),
        Estado      VARCHAR (20)    DEFAULT 'Abierta' NOT NULL,
        Respuesta   NVARCHAR (1000),
        Responsable INT             NULL FOREIGN KEY REFERENCES Usuarios (Id),
        Creado      DATETIME2       DEFAULT SYSUTCDATETIME() NOT NULL
    );


GO
IF NOT EXISTS (SELECT 1
               FROM   sys.indexes
               WHERE  name = N'UX_PeriodoActivo')
    CREATE UNIQUE INDEX UX_PeriodoActivo
        ON Periodos(Activo) WHERE Activo = 1;

IF NOT EXISTS (SELECT 1
               FROM   sys.indexes
               WHERE  name = N'UX_Operacion')
    CREATE UNIQUE INDEX UX_Operacion
        ON Expedientes(Operacion) WHERE Operacion IS NOT NULL;

IF NOT EXISTS (SELECT 1
               FROM   sys.indexes
               WHERE  name = N'UX_Correo')
    CREATE UNIQUE INDEX UX_Correo
        ON Usuarios(Correo) WHERE Correo IS NOT NULL;

IF NOT EXISTS (SELECT 1
               FROM   sys.indexes
               WHERE  name = N'UX_TramiteOperacion')
    CREATE UNIQUE INDEX UX_TramiteOperacion
        ON Tramites(Operacion) WHERE Operacion IS NOT NULL;

IF NOT EXISTS (SELECT 1
               FROM   sys.indexes
               WHERE  name = N'UX_TramiteAbierto')
    CREATE UNIQUE INDEX UX_TramiteAbierto
        ON Tramites(UsuarioId, Codigo, PeriodoId) WHERE Estado <> N'Resuelto'
                                                        AND Estado <> N'Rechazado';


GO
IF TYPE_ID(N'dbo.ListaIds') IS NULL
    EXECUTE (N'CREATE TYPE dbo.ListaIds AS TABLE(Id int PRIMARY KEY)');


GO
IF NOT EXISTS (SELECT 1
               FROM   sys.foreign_keys
               WHERE  name = 'FK_Expediente_Tramite')
    ALTER TABLE Expedientes
        ADD CONSTRAINT FK_Expediente_Tramite FOREIGN KEY (TramiteOrigenId) REFERENCES Tramites (Id);


GO
CREATE OR ALTER VIEW vExpedientes
AS
SELECT x.*,
       e.UsuarioId,
       e.Dni,
       u.Nombre,
       c.Nombre AS Carrera,
       p.Nombre AS Periodo,
       YEAR(p.Inicio) AS Anio
FROM   Expedientes AS x
       INNER JOIN
       Estudiantes AS e
       ON e.Id = x.EstudianteId
       INNER JOIN
       Usuarios AS u
       ON u.Id = e.UsuarioId
       INNER JOIN
       Carreras AS c
       ON c.Id = x.CarreraId
       INNER JOIN
       Periodos AS p
       ON p.Id = x.PeriodoId;


GO
CREATE OR ALTER PROCEDURE UsuarioObtener
@Login NVARCHAR (80)=NULL, @Id INT=0
AS
SELECT Id,
       Login,
       Nombre,
       Rol,
       Clave,
       Activo,
       Fallos,
       Bloqueo
FROM   Usuarios
WHERE  (@Id > 0
        AND Id = @Id)
       OR (@Id = 0
           AND Login = @Login);


GO
CREATE OR ALTER PROCEDURE LoginResultado
@Id INT, @Exito BIT
AS
IF @Exito = 1
    UPDATE Usuarios
    SET    Fallos  = 0,
           Bloqueo = NULL
    WHERE  Id = @Id
           AND (Bloqueo IS NULL
                OR Bloqueo <= SYSUTCDATETIME());
ELSE
    UPDATE Usuarios
    SET    Fallos  = CASE WHEN Bloqueo <= SYSUTCDATETIME() THEN 1 ELSE Fallos + 1 END,
           Bloqueo = CASE WHEN Fallos >= 4
                               AND (Bloqueo IS NULL
                                    OR Bloqueo <= SYSUTCDATETIME()) THEN DATEADD(minute, 10, SYSUTCDATETIME()) ELSE Bloqueo END
    WHERE  Id = @Id;


GO
CREATE OR ALTER PROCEDURE CarrerasListar
AS
SELECT   Id,
         Nombre,
         AdmiteIngresantes
FROM     Carreras
ORDER BY Nombre;


GO
CREATE OR ALTER PROCEDURE Perfil
@UsuarioId INT
AS
SELECT e.*,
       c.Nombre AS Carrera,
       u.Nombre
FROM   Estudiantes AS e
       INNER JOIN
       Carreras AS c
       ON c.Id = e.CarreraId
       INNER JOIN
       Usuarios AS u
       ON u.Id = e.UsuarioId
WHERE  UsuarioId = @UsuarioId;


GO
CREATE OR ALTER PROCEDURE PeriodoActual
AS
SELECT *
FROM   Periodos
WHERE  Activo = 1;


GO
CREATE OR ALTER PROCEDURE Bandeja
@UsuarioId INT, @Carrera INT=0, @Turno NVARCHAR (20)='', @Ciclo INT=0, @Seccion NVARCHAR (10)='', @Anio INT=0
AS
DECLARE @Rol AS VARCHAR (20) = (SELECT Rol
                                FROM   Usuarios
                                WHERE  Id = @UsuarioId
                                       AND Activo = 1);
SELECT   Id,
         Nombre,
         Dni,
         Carrera,
         Ciclo,
         Seccion,
         Turno,
         Periodo,
         Anio,
         Estado,
         Monto,
         PagoValidado,
         FotoValidada,
         EntradaCola,
         PeriodoId
FROM     vExpedientes
WHERE    ((@Rol = 'Alumno'
           AND UsuarioId = @UsuarioId)
          OR @Rol IN ('Administracion', 'Direccion')
          OR @Rol = 'Tesoreria'
          OR (@Rol = 'Secretaria'
              AND PagoValidado = 1))
         AND (@Carrera = 0
              OR CarreraId = @Carrera)
         AND (@Turno = ''
              OR Turno = @Turno)
         AND (@Ciclo = 0
              OR Ciclo = @Ciclo)
         AND (@Seccion = ''
              OR Seccion = @Seccion)
         AND (@Anio = 0
              OR Anio = @Anio)
ORDER BY EntradaCola, Id;


GO
CREATE OR ALTER PROCEDURE Ver
@UsuarioId INT, @Id INT
AS
DECLARE @Rol AS VARCHAR (20) = (SELECT Rol
                                FROM   Usuarios
                                WHERE  Id = @UsuarioId
                                       AND Activo = 1);
IF NOT EXISTS (SELECT 1
               FROM   vExpedientes
               WHERE  Id = @Id
                      AND ((@Rol = 'Alumno'
                            AND UsuarioId = @UsuarioId)
                           OR @Rol IN ('Tesoreria', 'Administracion', 'Direccion')
                           OR (@Rol = 'Secretaria'
                               AND PagoValidado = 1)))
    THROW 51000, N'No tiene acceso a este expediente.', 1;
SELECT *
FROM   vExpedientes
WHERE  Id = @Id;


GO
CREATE OR ALTER PROCEDURE ArchivosListar
@UsuarioId INT, @Id INT
AS
DECLARE @Acceso TABLE (
    Id INT);
DECLARE @Rol AS VARCHAR (20) = (SELECT Rol
                                FROM   Usuarios
                                WHERE  Id = @UsuarioId
                                       AND Activo = 1);
IF NOT EXISTS (SELECT 1
               FROM   vExpedientes
               WHERE  Id = @Id
                      AND ((@Rol = 'Alumno'
                            AND UsuarioId = @UsuarioId)
                           OR @Rol = 'Tesoreria'
                           OR (@Rol = 'Secretaria'
                               AND PagoValidado = 1)))
    THROW 51000, N'No tiene acceso a los documentos.', 1;
SELECT   Id,
         Clase,
         Nombre,
         Mime,
         Creado
FROM     Archivos AS a
WHERE    ExpedienteId = @Id
         AND (@Rol <> 'Tesoreria'
              OR Clase <> 'Foto')
         AND Id = (SELECT MAX(b.Id)
                   FROM   Archivos AS b
                   WHERE  b.ExpedienteId = a.ExpedienteId
                          AND b.Clase = a.Clase)
ORDER BY Id DESC;


GO
CREATE OR ALTER PROCEDURE ArchivoLeer
@UsuarioId INT, @ArchivoId INT
AS
DECLARE @Rol AS VARCHAR (20) = (SELECT Rol
                                FROM   Usuarios
                                WHERE  Id = @UsuarioId
                                       AND Activo = 1);
SELECT a.*
FROM   Archivos AS a
       INNER JOIN
       vExpedientes AS x
       ON x.Id = a.ExpedienteId
WHERE  a.Id = @ArchivoId
       AND ((@Rol = 'Alumno'
             AND x.UsuarioId = @UsuarioId)
            OR (@Rol = 'Tesoreria'
                AND a.Clase <> 'Foto')
            OR (@Rol = 'Secretaria'
                AND x.PagoValidado = 1));


GO
CREATE OR ALTER PROCEDURE Historial
@UsuarioId INT, @Id INT
AS
DECLARE @Rol AS VARCHAR (20) = (SELECT Rol
                                FROM   Usuarios
                                WHERE  Id = @UsuarioId
                                       AND Activo = 1);
IF NOT EXISTS (SELECT 1
               FROM   vExpedientes
               WHERE  Id = @Id
                      AND ((@Rol = 'Alumno'
                            AND UsuarioId = @UsuarioId)
                           OR @Rol IN ('Tesoreria', 'Administracion', 'Direccion')
                           OR (@Rol = 'Secretaria'
                               AND PagoValidado = 1)))
    THROW 51000, N'Acceso denegado.', 1;
SELECT   ev.Accion,
         ev.Detalle,
         ev.Fecha,
         u.Nombre AS Responsable
FROM     Eventos AS ev
         INNER JOIN
         Usuarios AS u
         ON u.Id = ev.UsuarioId
WHERE    ExpedienteId = @Id
ORDER BY ev.Id DESC;


GO
CREATE OR ALTER PROCEDURE Oferta
@UsuarioId INT, @Id INT
AS
IF NOT EXISTS (SELECT 1
               FROM   vExpedientes
               WHERE  Id = @Id
                      AND UsuarioId = @UsuarioId)
    THROW 51000, N'Acceso denegado.', 1;
SELECT   u.Id,
         u.Nombre,
         u.Creditos
FROM     Unidades AS u
         INNER JOIN
         Expedientes AS x
         ON x.CarreraId = u.CarreraId
            AND x.Ciclo = u.Ciclo
WHERE    x.Id = @Id
ORDER BY u.Id;


GO
CREATE OR ALTER PROCEDURE SeleccionListar
@UsuarioId INT, @Id INT
AS
DECLARE @Rol AS VARCHAR (20) = (SELECT Rol
                                FROM   Usuarios
                                WHERE  Id = @UsuarioId
                                       AND Activo = 1);
IF NOT EXISTS (SELECT 1
               FROM   vExpedientes
               WHERE  Id = @Id
                      AND ((@Rol = 'Alumno'
                            AND UsuarioId = @UsuarioId)
                           OR @Rol IN ('Tesoreria', 'Administracion', 'Direccion')
                           OR (@Rol = 'Secretaria'
                               AND PagoValidado = 1)))
    THROW 51000, N'Acceso denegado.', 1;
SELECT Nombre,
       Creditos
FROM   Selecciones
WHERE  ExpedienteId = @Id;


GO
CREATE OR ALTER PROCEDURE Crear
@UsuarioId INT, @Nombre NVARCHAR (150), @Contenido VARBINARY (MAX)
AS
SET XACT_ABORT ON;
BEGIN TRANSACTION;
DECLARE @Est AS INT, @Carrera AS INT, @Ciclo AS INT, @Turno AS NVARCHAR (20), @Seccion AS NVARCHAR (10), @Ingreso AS BIT, @Periodo AS INT, @Monto AS DECIMAL (10, 2);
SELECT @Est = e.Id,
       @Carrera = CarreraId,
       @Ciclo = Ciclo,
       @Turno = Turno,
       @Seccion = Seccion,
       @Ingreso = Ingresante
FROM   Estudiantes AS e
       INNER JOIN
       Usuarios AS u
       ON u.Id = e.UsuarioId
WHERE  UsuarioId = @UsuarioId
       AND u.Activo = 1
       AND u.Rol = 'Alumno';
IF @Est IS NULL
    THROW 51000, N'Perfil de alumno requerido.', 1;
IF @Ingreso = 1
   AND EXISTS (SELECT 1
               FROM   Carreras
               WHERE  Id = @Carrera
                      AND AdmiteIngresantes = 0)
    THROW 51000, N'Esta carrera solo admite continuidad.', 1;
SELECT @Periodo = Id,
       @Monto = Tarifa
FROM   Periodos WITH (UPDLOCK, HOLDLOCK)
WHERE  Activo = 1
       AND CONVERT (DATE, GETDATE()) BETWEEN Inicio AND Fin;
IF @Periodo IS NULL
    THROW 51000, N'El periodo de matrícula está cerrado.', 1;
IF EXISTS (SELECT 1
           FROM   Expedientes WITH (UPDLOCK, HOLDLOCK)
           WHERE  EstudianteId = @Est
                  AND PeriodoId = @Periodo)
    THROW 51000, N'Ya tiene un expediente en este periodo.', 1;
IF NOT EXISTS (SELECT 1
               FROM   Vacantes
               WHERE  PeriodoId = @Periodo
                      AND CarreraId = @Carrera
                      AND Ciclo = @Ciclo
                      AND Turno = @Turno
                      AND Disponibles > 0)
    THROW 51000, N'No existen vacantes para el grupo.', 1;
IF EXISTS (SELECT 1
           FROM   Tramites
           WHERE  UsuarioId = @UsuarioId
                  AND PeriodoId = @Periodo
                  AND Codigo IN ('4.4', '4.5', '4.6', '4.7')
                  AND Estado NOT IN (N'Resuelto', N'Rechazado'))
    THROW 51000, N'Termina primero tu solicitud de fraccionamiento o media beca en Trámites TUPA.', 1;
DECLARE @Beneficio AS INT, @Codigo AS VARCHAR (10), @Pagado AS BIT = 0;
SELECT   TOP 1 @Beneficio = Id,
               @Codigo = Codigo
FROM     Tramites
WHERE    UsuarioId = @UsuarioId
         AND PeriodoId = @Periodo
         AND Estado = N'Resuelto'
         AND PagoValidado = 1
         AND Codigo IN ('4.4', '4.5', '4.6', '4.7')
ORDER BY Entrada DESC, Id DESC;
IF @Beneficio IS NOT NULL
    BEGIN
        SET @Monto = 0;
        SET @Pagado = 1;
    END
INSERT  Expedientes (EstudianteId, PeriodoId, CarreraId, Ciclo, Seccion, Turno, Tipo, Monto)
VALUES             (@Est, @Periodo, @Carrera, @Ciclo, @Seccion, @Turno, CASE WHEN @Ingreso = 1 THEN N'Matrícula ingresante' ELSE N'Ratificación' END, @Monto);
DECLARE @Id AS INT = SCOPE_IDENTITY();
IF @Beneficio IS NOT NULL
    BEGIN
        UPDATE Expedientes
        SET    TramiteOrigenId  = @Beneficio,
               PagoValidado     = 1,
               Estado           = N'Matrícula habilitada',
               Validado         = SYSUTCDATETIME(),
               SaldoFraccionado = CASE WHEN @Codigo IN ('4.4', '4.5')
                                            AND EXISTS (SELECT 1
                                                        FROM   Tramites
                                                        WHERE  OrigenId = @Beneficio
                                                               AND PagoValidado = 0) THEN 100 ELSE 0 END
        WHERE  Id = @Id;
        INSERT Archivos (ExpedienteId, Clase, Nombre, Mime, Contenido)
        SELECT   TOP 1 @Id,
                       'Voucher',
                       Nombre,
                       'application/pdf',
                       Contenido
        FROM     TramiteArchivos
        WHERE    TramiteId = @Beneficio
                 AND Clase = 'Voucher'
        ORDER BY Id DESC;
    END
INSERT  Archivos (ExpedienteId, Clase, Nombre, Mime, Contenido)
VALUES          (@Id, 'Boleta', @Nombre, 'application/pdf', @Contenido);
INSERT  Eventos (ExpedienteId, UsuarioId, Accion, Detalle)
VALUES         (@Id, @UsuarioId, N'Solicitud presentada', N'Boleta o documento de ingreso recibido.');
COMMIT TRANSACTION;
SELECT @Id;


GO
CREATE OR ALTER PROCEDURE Voucher
@UsuarioId INT, @Id INT, @Operacion NVARCHAR (40), @Fecha DATE, @Monto DECIMAL (10, 2), @Canal NVARCHAR (40), @Nombre NVARCHAR (150), @Contenido VARBINARY (MAX)
AS
SET XACT_ABORT ON;
BEGIN TRANSACTION;
DECLARE @Estado AS NVARCHAR (40), @Importe AS DECIMAL (10, 2), @Inicio AS DATE;
SELECT @Estado = x.Estado,
       @Importe = x.Monto,
       @Inicio = p.Inicio
FROM   Expedientes AS x WITH (UPDLOCK, HOLDLOCK)
       INNER JOIN
       Estudiantes AS e
       ON e.Id = x.EstudianteId
       INNER JOIN
       Usuarios AS u
       ON u.Id = e.UsuarioId
       INNER JOIN
       Periodos AS p
       ON p.Id = x.PeriodoId
WHERE  x.Id = @Id
       AND u.Id = @UsuarioId
       AND u.Activo = 1
       AND u.Rol = 'Alumno';
IF @Estado IS NULL
   OR @Estado NOT IN (N'Pendiente de voucher', N'Observado por Tesorería')
    THROW 51000, N'El voucher ya fue enviado o el expediente no admite cambios.', 1;
IF @Monto <> @Importe
    THROW 51000, N'El importe no coincide con la tarifa.', 1;
IF @Fecha < @Inicio
   OR @Fecha > CONVERT (DATE, GETDATE())
    THROW 51000, N'Fecha de depósito fuera de rango.', 1;
IF EXISTS (SELECT 1
           FROM   Expedientes WITH (UPDLOCK, HOLDLOCK)
           WHERE  Operacion = @Operacion
                  AND Id <> @Id)
    THROW 51000, N'La operación ya fue registrada.', 1;
UPDATE Expedientes
SET    Operacion = @Operacion,
       FechaPago = @Fecha,
       Canal     = @Canal,
       Estado    = N'En revisión de Tesorería',
       Motivo    = ''
WHERE  Id = @Id;
INSERT  Archivos (ExpedienteId, Clase, Nombre, Mime, Contenido)
VALUES          (@Id, 'Voucher', @Nombre, 'application/pdf', @Contenido);
INSERT  Eventos (ExpedienteId, UsuarioId, Accion, Detalle)
VALUES         (@Id, @UsuarioId, N'Voucher enviado', @Operacion);
COMMIT TRANSACTION;


GO
CREATE OR ALTER PROCEDURE ValidarPago
@UsuarioId INT, @Id INT, @Aprobar BIT, @Motivo NVARCHAR (1000)
AS
SET XACT_ABORT ON;
BEGIN TRANSACTION;
IF NOT EXISTS (SELECT 1
               FROM   Usuarios
               WHERE  Id = @UsuarioId
                      AND Activo = 1
                      AND Rol = 'Tesoreria')
    THROW 51000, N'Rol no autorizado.', 1;
IF NOT EXISTS (SELECT 1
               FROM   Expedientes WITH (UPDLOCK, HOLDLOCK)
               WHERE  Id = @Id
                      AND Estado = N'En revisión de Tesorería')
    THROW 51000, N'El pago no está pendiente de revisión.', 1;
UPDATE Expedientes
SET    Estado       = CASE WHEN @Aprobar = 1 THEN N'Matrícula habilitada' ELSE N'Observado por Tesorería' END,
       PagoValidado = @Aprobar,
       ValidadorId  = CASE WHEN @Aprobar = 1 THEN @UsuarioId END,
       Validado     = CASE WHEN @Aprobar = 1 THEN SYSUTCDATETIME() END,
       Motivo       = @Motivo
WHERE  Id = @Id;
INSERT  Eventos (ExpedienteId, UsuarioId, Accion, Detalle)
VALUES         (@Id, @UsuarioId, CASE WHEN @Aprobar = 1 THEN N'Pago validado' ELSE N'Pago observado' END, @Motivo);
COMMIT TRANSACTION;


GO
CREATE OR ALTER PROCEDURE Completar
@UsuarioId INT, @Id INT, @Unidades ListaIds READONLY, @Nombre NVARCHAR (150), @Mime VARCHAR (50), @Contenido VARBINARY (MAX)
AS
SET XACT_ABORT ON;
BEGIN TRANSACTION;
DECLARE @Carrera AS INT, @Ciclo AS INT;
SELECT @Carrera = x.CarreraId,
       @Ciclo = x.Ciclo
FROM   Expedientes AS x WITH (UPDLOCK, HOLDLOCK)
       INNER JOIN
       Estudiantes AS e
       ON e.Id = x.EstudianteId
       INNER JOIN
       Usuarios AS u
       ON u.Id = e.UsuarioId
WHERE  x.Id = @Id
       AND u.Id = @UsuarioId
       AND u.Activo = 1
       AND x.PagoValidado = 1
       AND x.Estado = N'Matrícula habilitada';
IF @Carrera IS NULL
    THROW 51000, N'Tesorería debe habilitar la matrícula y solo puede enviarse una vez.', 1;
IF NOT EXISTS (SELECT 1
               FROM   @Unidades)
   OR EXISTS (SELECT 1
              FROM   @Unidades AS s
                     LEFT OUTER JOIN
                     Unidades AS u
                     ON u.Id = s.Id
                        AND u.CarreraId = @Carrera
                        AND u.Ciclo = @Ciclo
              WHERE  u.Id IS NULL)
    THROW 51000, N'Seleccione unidades de su oferta académica.', 1;
IF (SELECT SUM(Creditos)
    FROM   Unidades
    WHERE  Id IN (SELECT Id
                  FROM   @Unidades)) > 24
    THROW 51000, N'No puede superar 24 créditos.', 1;
INSERT Selecciones
SELECT @Id,
       u.Id,
       u.Nombre,
       u.Creditos
FROM   Unidades AS u
       INNER JOIN
       @Unidades AS s
       ON s.Id = u.Id;
INSERT  Archivos (ExpedienteId, Clase, Nombre, Mime, Contenido)
VALUES          (@Id, 'Foto', @Nombre, @Mime, @Contenido);
UPDATE Expedientes
SET    AcademicaCompleta = 1,
       Estado            = N'En revisión de Secretaría',
       Motivo            = ''
WHERE  Id = @Id;
INSERT  Eventos (ExpedienteId, UsuarioId, Accion, Detalle)
VALUES         (@Id, @UsuarioId, N'Matrícula y fotografía enviadas', N'Pendiente de revisión académica.');
COMMIT TRANSACTION;


GO
CREATE OR ALTER PROCEDURE Resolver
@UsuarioId INT, @Id INT, @Accion VARCHAR (15), @Motivo NVARCHAR (1000)
AS
SET XACT_ABORT ON;
BEGIN TRANSACTION;
IF NOT EXISTS (SELECT 1
               FROM   Usuarios
               WHERE  Id = @UsuarioId
                      AND Activo = 1
                      AND Rol = 'Secretaria')
    THROW 51000, N'Rol no autorizado.', 1;
IF NOT EXISTS (SELECT 1
               FROM   Expedientes WITH (UPDLOCK, HOLDLOCK)
               WHERE  Id = @Id
                      AND Estado = N'En revisión de Secretaría'
                      AND PagoValidado = 1
                      AND AcademicaCompleta = 1)
    THROW 51000, N'El expediente no está listo o ya fue resuelto.', 1;
IF @Accion = 'Confirmar'
    BEGIN
        UPDATE v
        SET    Disponibles = Disponibles - 1
        FROM   Vacantes AS v
               INNER JOIN
               Expedientes AS x
               ON x.PeriodoId = v.PeriodoId
                  AND x.CarreraId = v.CarreraId
                  AND x.Ciclo = v.Ciclo
                  AND x.Turno = v.Turno
        WHERE  x.Id = @Id
               AND v.Disponibles > 0;
        IF @@ROWCOUNT <> 1
            THROW 51000, N'No quedan vacantes. No se confirmó la matrícula.', 1;
        UPDATE Expedientes
        SET    Estado       = N'Matriculado',
               FotoValidada = 1,
               SecretarioId = @UsuarioId,
               Confirmado   = SYSUTCDATETIME(),
               Motivo       = ''
        WHERE  Id = @Id;
    END
ELSE
    IF @Accion = 'Observar'
        UPDATE Expedientes
        SET    Estado       = N'Observado por Secretaría',
               Motivo       = @Motivo,
               FotoValidada = 0
        WHERE  Id = @Id;
    ELSE
        IF @Accion = 'Rechazar'
            UPDATE Expedientes
            SET    Estado = N'Rechazado',
                   Motivo = @Motivo
            WHERE  Id = @Id;
        ELSE
            THROW 51000, N'Acción no admitida.', 1;
INSERT  Eventos (ExpedienteId, UsuarioId, Accion, Detalle)
VALUES         (@Id, @UsuarioId, @Accion, @Motivo);
COMMIT TRANSACTION;


GO
CREATE OR ALTER PROCEDURE Corregir
@UsuarioId INT, @Id INT, @Clase VARCHAR (15), @Nombre NVARCHAR (150), @Mime VARCHAR (50), @Contenido VARBINARY (MAX)
AS
SET XACT_ABORT ON;
BEGIN TRANSACTION;
DECLARE @Estado AS NVARCHAR (40);
SELECT @Estado = x.Estado
FROM   Expedientes AS x WITH (UPDLOCK, HOLDLOCK)
       INNER JOIN
       Estudiantes AS e
       ON e.Id = x.EstudianteId
       INNER JOIN
       Usuarios AS u
       ON u.Id = e.UsuarioId
WHERE  x.Id = @Id
       AND u.Id = @UsuarioId
       AND u.Activo = 1;
IF @Estado IS NULL
   OR NOT ((@Estado = N'Observado por Secretaría'
            AND @Clase IN ('Foto', 'Boleta'))
           OR (@Estado = N'Observado por Tesorería'
               AND @Clase = 'Boleta'))
    THROW 51000, N'No corresponde una corrección de este archivo.', 1;
INSERT  Archivos (ExpedienteId, Clase, Nombre, Mime, Contenido)
VALUES          (@Id, @Clase, @Nombre, @Mime, @Contenido);
UPDATE Expedientes
SET    Estado = @Estado,
       Motivo = Motivo,
       FotoValidada = 0
WHERE  Id = @Id;
INSERT  Eventos (ExpedienteId, UsuarioId, Accion, Detalle)
VALUES         (@Id, @UsuarioId, N'Documento corregido', @Clase);
COMMIT TRANSACTION;


GO

CREATE OR ALTER PROCEDURE ReenviarCorrecciones @UsuarioId int,@Id int AS
SET XACT_ABORT ON;
BEGIN TRANSACTION;
IF NOT EXISTS(SELECT 1 FROM Expedientes x WITH(UPDLOCK,HOLDLOCK)
 JOIN Estudiantes e ON e.Id=x.EstudianteId JOIN Usuarios u ON u.Id=e.UsuarioId
 WHERE x.Id=@Id AND e.UsuarioId=@UsuarioId AND u.Activo=1 AND u.Rol='Alumno'
 AND x.Estado=N'Observado por Secretaría')
 THROW 51000,N'El expediente no admite este reenvío.',1;
IF NOT EXISTS(SELECT 1 FROM Archivos a WHERE a.ExpedienteId=@Id
 AND a.Creado>(SELECT MAX(Fecha) FROM Eventos WHERE ExpedienteId=@Id AND Accion=N'Observar'))
 THROW 51000,N'Guarda al menos un documento corregido antes de reenviar.',1;
UPDATE Expedientes SET Estado=N'En revisión de Secretaría',Motivo=N'' WHERE Id=@Id;
INSERT Eventos(ExpedienteId,UsuarioId,Accion,Detalle)
 VALUES(@Id,@UsuarioId,N'Correcciones enviadas',N'El alumno solicita una nueva revisión.');
COMMIT;
GO
CREATE OR ALTER PROCEDURE Fotos
@UsuarioId INT, @Carrera INT=0, @Turno NVARCHAR (20)='', @Ciclo INT=0, @Seccion NVARCHAR (10)='', @Anio INT=0
AS
IF NOT EXISTS (SELECT 1
               FROM   Usuarios
               WHERE  Id = @UsuarioId
                      AND Rol = 'Secretaria'
                      AND Activo = 1)
    THROW 51000, N'Solo Secretaría puede consultar fotografías.', 1;
SELECT   x.Id,
         x.Nombre,
         x.Dni,
         x.Carrera,
         x.Ciclo,
         x.Seccion,
         x.Turno,
         x.Anio,
         x.Estado,
         x.FotoValidada,
         a.Id AS ArchivoId
FROM     vExpedientes AS x CROSS APPLY (SELECT   TOP 1 Id
                                        FROM     Archivos
                                        WHERE    ExpedienteId = x.Id
                                                 AND Clase = 'Foto'
                                        ORDER BY Id DESC) AS a
WHERE    x.PagoValidado = 1
         AND (@Carrera = 0
              OR x.CarreraId = @Carrera)
         AND (@Turno = ''
              OR x.Turno = @Turno)
         AND (@Ciclo = 0
              OR x.Ciclo = @Ciclo)
         AND (@Seccion = ''
              OR x.Seccion = @Seccion)
         AND (@Anio = 0
              OR x.Anio = @Anio)
ORDER BY x.Id DESC;


GO
CREATE OR ALTER PROCEDURE Referencia
@UsuarioId INT, @Id INT, @Texto NVARCHAR (150)
AS
IF NOT EXISTS (SELECT 1
               FROM   Usuarios
               WHERE  Id = @UsuarioId
                      AND Activo = 1
                      AND Rol = 'Secretaria')
    THROW 51000, N'Rol no autorizado.', 1;
UPDATE Expedientes
SET    Referencia = @Texto
WHERE  Id = @Id
       AND Estado = N'Matriculado'
       AND Referencia IS NULL;
IF @@ROWCOUNT <> 1
    THROW 51000, N'No admite una nueva referencia.', 1;
INSERT  Eventos (ExpedienteId, UsuarioId, Accion, Detalle)
VALUES         (@Id, @UsuarioId, N'Referencia externa registrada', @Texto);


GO
CREATE OR ALTER PROCEDURE ConfigurarPeriodo
@UsuarioId INT, @Inicio DATE, @Fin DATE, @Tarifa DECIMAL (10, 2)
AS
IF NOT EXISTS (SELECT 1
               FROM   Usuarios
               WHERE  Id = @UsuarioId
                      AND Activo = 1
                      AND Rol = 'Administrador')
    THROW 51000, N'Rol no autorizado.', 1;
IF @Fin < @Inicio
   OR @Tarifa <= 0
    THROW 51000, N'Fechas o tarifa inválidas.', 1;
UPDATE Periodos
SET    Inicio = @Inicio,
       Fin    = @Fin,
       Tarifa = @Tarifa
WHERE  Activo = 1;
IF @@ROWCOUNT <> 1
    THROW 51000, N'No hay un periodo activo.', 1;
INSERT  Auditoria (Actor, Accion, Detalle)
VALUES           (@UsuarioId, N'Periodo actualizado', CONCAT(@Inicio, N' / ', @Fin, N' / S/ ', @Tarifa));


GO
CREATE OR ALTER FUNCTION dbo.FechaHabil
(@Inicio DATE, @Dias INT)
RETURNS DATE
AS
BEGIN
    IF @Dias IS NULL
        RETURN NULL;
    DECLARE @d AS DATE = @Inicio, @i AS INT = 0;
    WHILE @i < @Dias
        BEGIN
            SET @d = DATEADD(day, 1, @d);
            IF DATEDIFF(day, '19000101', @d) % 7 NOT IN (5, 6)
               AND NOT EXISTS (SELECT 1
                               FROM   Feriados
                               WHERE  Fecha = @d)
                SET @i += 1;
        END
    RETURN @d;
END


GO
CREATE OR ALTER PROCEDURE GenerarAlertas
AS
SET NOCOUNT ON;
SET XACT_ABORT ON;
SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;
BEGIN TRANSACTION;
INSERT Alertas (Origen, SolicitudId, Etapa, Rol, Mensaje)
SELECT 'TUPA',
       t.Id,
       t.Creado,
       r.Rol,
       CONCAT(N'TUPA ', t.Id, N' vencido: ', t.Concepto, N'. Estado: ', t.Estado)
FROM   Tramites AS t CROSS JOIN (VALUES ('Secretaria'), ('Direccion')) AS r(Rol)
WHERE  t.Vence < CONVERT (DATE, DATEADD(hour, -5, SYSUTCDATETIME()))
       AND t.Estado IN (N'Evaluación previa', N'Tesoreria', N'Revisión final')
       AND NOT EXISTS (SELECT 1
                       FROM   Alertas AS a
                       WHERE  a.Origen = 'TUPA'
                              AND a.SolicitudId = t.Id
                              AND a.Etapa = t.Creado
                              AND a.Rol = r.Rol);
INSERT Alertas (Origen, SolicitudId, Etapa, Rol, Mensaje)
SELECT 'Matricula',
       x.Id,
       x.EntradaCola,
       r.Rol,
       CONCAT(N'Matrícula ', x.Id, N': revisión vencida en ', x.Estado)
FROM   Expedientes AS x CROSS JOIN (VALUES ('Secretaria'), ('Direccion')) AS r(Rol)
WHERE  x.Estado IN (N'En revisión de Tesorería', N'En revisión de Secretaría')
       AND dbo.FechaHabil(CONVERT (DATE, DATEADD(hour, -5, x.EntradaCola)), 1) < CONVERT (DATE, DATEADD(hour, -5, SYSUTCDATETIME()))
       AND NOT EXISTS (SELECT 1
                       FROM   Alertas AS a
                       WHERE  a.Origen = 'Matricula'
                              AND a.SolicitudId = x.Id
                              AND a.Etapa = x.EntradaCola
                              AND a.Rol = r.Rol);
COMMIT TRANSACTION;


GO
CREATE OR ALTER PROCEDURE PanelDatos
@UsuarioId INT, @Operacion VARCHAR (30), @Id INT=0, @Texto NVARCHAR (1000)='', @Dato NVARCHAR (300)=''
AS
SET XACT_ABORT ON;
DECLARE @Rol AS VARCHAR (20) = (SELECT Rol
                                FROM   Usuarios
                                WHERE  Id = @UsuarioId
                                       AND Activo = 1);
IF @Rol IS NULL
    THROW 51000, N'Acceso denegado.', 1;
IF @Operacion = 'ClavePendiente'
    SELECT CambiarClave
    FROM   Usuarios
    WHERE  Id = @UsuarioId;
ELSE
    IF @Operacion = 'Clave'
        BEGIN
            UPDATE Usuarios
            SET    Clave        = @Dato,
                   CambiarClave = 0,
                   Fallos       = 0,
                   Bloqueo      = NULL
            WHERE  Id = @UsuarioId;
            INSERT  Auditoria (Actor, Accion, Detalle)
            VALUES           (@UsuarioId, N'Cambio de clave', N'Clave actualizada');
        END
    ELSE
        IF @Operacion = 'Usuarios'
            BEGIN
                IF @Rol <> 'Administrador'
                    THROW 51000, N'Solo administrador.', 1;
                SELECT   Id,
                         Login,
                         Nombre,
                         Rol,
                         Activo,
                         CambiarClave
                FROM     Usuarios
                ORDER BY Nombre;
            END
        ELSE
            IF @Operacion = 'Cuenta'
                BEGIN
                    IF @Rol <> 'Administrador'
                       OR @Id = @UsuarioId
                       OR @Texto NOT IN ('Activar', 'Desactivar', 'Tesoreria', 'Secretaria', 'Administracion', 'Administrador', 'Administrador', 'Soporte', 'Direccion')
                        THROW 51000, N'Operación no permitida.', 1;
                    IF EXISTS (SELECT 1
                               FROM   Estudiantes
                               WHERE  UsuarioId = @Id)
                       AND @Texto NOT IN ('Activar', 'Desactivar')
                        THROW 51000, N'No se permite convertir un alumno en personal.', 1;
                    UPDATE Usuarios
                    SET    Activo = CASE WHEN @Texto = 'Activar' THEN 1 WHEN @Texto = 'Desactivar' THEN 0 ELSE Activo END,
                           Rol    = CASE WHEN @Texto IN ('Activar', 'Desactivar') THEN Rol ELSE @Texto END
                    WHERE  Id = @Id;
                    IF @@ROWCOUNT <> 1
                        THROW 51000, N'La cuenta no existe.', 1;
                    INSERT  Auditoria (Actor, Accion, Detalle)
                    VALUES           (@UsuarioId, N'Cuenta modificada', CONCAT(@Id, ': ', @Texto));
                END
            ELSE
                IF @Operacion = 'Auditoria'
                    BEGIN
                        IF @Rol NOT IN ('Administrador', 'Direccion')
                            THROW 51000, N'Acceso denegado.', 1;
                        SELECT   TOP 200 a.Fecha,
                                         u.Nombre,
                                         a.Accion,
                                         a.Detalle
                        FROM     Auditoria AS a
                                 LEFT OUTER JOIN
                                 Usuarios AS u
                                 ON u.Id = a.Actor
                        ORDER BY a.Id DESC;
                    END
                ELSE
                    IF @Operacion = 'Resumen'
                        BEGIN
                            IF @Rol = 'Administrador'
                                SELECT N'Cuentas activas' AS Estado,
                                       COUNT(*) AS Cantidad
                                FROM   Usuarios
                                WHERE  Activo = 1
                                UNION ALL
                                SELECT N'Alumnos registrados',
                                       COUNT(*)
                                FROM   Estudiantes;
                            ELSE
                                IF @Rol = 'Soporte'
                                    SELECT   Estado,
                                             COUNT(*) AS Cantidad
                                    FROM     Incidencias
                                    GROUP BY Estado;
                                ELSE
                                    SELECT   Estado,
                                             COUNT(*) AS Cantidad
                                    FROM     vExpedientes
                                    WHERE    (@Rol = 'Alumno'
                                              AND UsuarioId = @UsuarioId)
                                             OR (@Rol = 'Tesoreria'
                                                 AND Estado = N'En revisión de Tesorería')
                                             OR (@Rol = 'Secretaria'
                                                 AND PagoValidado = 1)
                                             OR @Rol IN ('Direccion', 'Administracion')
                                    GROUP BY Estado;
                        END
                    ELSE
                        IF @Operacion = 'Reporte'
                            BEGIN
                                IF @Rol NOT IN ('Direccion', 'Administracion')
                                    THROW 51000, N'Acceso denegado.', 1;
                                SELECT   Anio,
                                         Carrera,
                                         Turno,
                                         Estado,
                                         COUNT(*) AS Cantidad,
                                         SUM(CASE WHEN PagoValidado = 1 THEN Monto ELSE 0 END) AS PagoDirectoValidado,
                                         SUM(SaldoFraccionado) AS SaldoFraccionado
                                FROM     vExpedientes
                                GROUP BY Anio, Carrera, Turno, Estado
                                ORDER BY Anio DESC, Carrera, Turno, Estado;
                            END
                        ELSE
                            IF @Operacion = 'Restablecer'
                                BEGIN
                                    IF @Rol <> 'Administrador'
                                       OR @Id = @UsuarioId
                                       OR LEN(@Dato) < 50
                                        THROW 51000, N'Operación no permitida.', 1;
                                    UPDATE Usuarios
                                    SET    Clave        = @Dato,
                                           CambiarClave = 1,
                                           Fallos       = 0,
                                           Bloqueo      = NULL
                                    WHERE  Id = @Id;
                                    IF @@ROWCOUNT <> 1
                                        THROW 51000, N'La cuenta no existe.', 1;
                                    INSERT  Auditoria (Actor, Accion, Detalle)
                                    VALUES           (@UsuarioId, N'Clave temporal emitida', CONVERT (NVARCHAR (20), @Id));
                                    SELECT Login
                                    FROM   Usuarios
                                    WHERE  Id = @Id;
                                END
                            ELSE
                                IF @Operacion = 'Calendario'
                                    BEGIN
                                        IF @Rol <> 'Administrador'
                                            THROW 51000, N'Acceso denegado.', 1;
                                        SELECT   Codigo,
                                                 Nombre,
                                                 Dias,
                                                 Limite
                                        FROM     CatalogoTramites
                                        WHERE    Codigo <> 'CUOTA'
                                        ORDER BY Codigo;
                                    END
                                ELSE
                                    IF @Operacion = 'Catalogo'
                                        SELECT   *
                                        FROM     CatalogoTramites
                                        WHERE    Activo = 1
                                                 AND Codigo <> 'CUOTA'
                                        ORDER BY Codigo;
                                    ELSE
                                        IF @Operacion = 'Alertas'
                                            BEGIN
                                                IF @Rol NOT IN ('Secretaria', 'Direccion')
                                                    THROW 51000, N'Acceso denegado.', 1;
                                                EXECUTE GenerarAlertas ;
                                                SELECT   a.*
                                                FROM     Alertas AS a
                                                WHERE    Rol = @Rol
                                                         AND ((Origen = 'Matricula'
                                                               AND EXISTS (SELECT 1
                                                                           FROM   Expedientes AS x
                                                                           WHERE  x.Id = a.SolicitudId
                                                                                  AND x.EntradaCola = a.Etapa
                                                                                  AND x.Estado IN (N'En revisión de Tesorería', N'En revisión de Secretaría')))
                                                              OR (Origen = 'TUPA'
                                                                  AND EXISTS (SELECT 1
                                                                              FROM   Tramites AS t
                                                                              WHERE  t.Id = a.SolicitudId
                                                                                     AND t.Estado IN (N'Evaluación previa', N'Tesoreria', N'Revisión final'))))
                                                ORDER BY Creado;
                                            END
                                        ELSE
                                            IF @Operacion = 'Incidencias'
                                                SELECT   i.Id,
                                                         u.Nombre,
                                                         i.Asunto,
                                                         i.Detalle,
                                                         i.Estado,
                                                         i.Respuesta,
                                                         i.Creado
                                                FROM     Incidencias AS i
                                                         INNER JOIN
                                                         Usuarios AS u
                                                         ON u.Id = i.UsuarioId
                                                WHERE    @Rol = 'Soporte'
                                                         OR i.UsuarioId = @UsuarioId
                                                ORDER BY i.Id;
                                            ELSE
                                                IF @Operacion = 'IncidenciaCrear'
                                                    BEGIN
                                                        IF LEN(@Dato) < 4
                                                           OR LEN(@Texto) < 10
                                                            THROW 51000, N'Describe la incidencia.', 1;
                                                        INSERT  Incidencias (UsuarioId, Asunto, Detalle)
                                                        VALUES             (@UsuarioId, @Dato, @Texto);
                                                    END
                                                ELSE
                                                    IF @Operacion = 'IncidenciaResolver'
                                                        BEGIN
                                                            IF @Rol <> 'Soporte'
                                                               OR LEN(@Texto) < 10
                                                                THROW 51000, N'Indica la solución.', 1;
                                                            UPDATE Incidencias
                                                            SET    Estado      = 'Resuelta',
                                                                   Respuesta   = @Texto,
                                                                   Responsable = @UsuarioId
                                                            WHERE  Id = @Id
                                                                   AND Estado = 'Abierta';
                                                            IF @@ROWCOUNT <> 1
                                                                THROW 51000, N'La incidencia ya fue resuelta o no existe.', 1;
                                                            INSERT  Auditoria (Actor, Accion, Detalle)
                                                            VALUES           (@UsuarioId, N'Incidencia atendida', CONVERT (NVARCHAR (20), @Id));
                                                        END
                                                    ELSE
                                                        THROW 51000, N'Operación no disponible.', 1;


GO
CREATE OR ALTER PROCEDURE ImportarAlumnos
@UsuarioId INT, @Filas XML
AS
SET XACT_ABORT ON;
BEGIN TRANSACTION;
IF NOT EXISTS (SELECT 1
               FROM   Usuarios
               WHERE  Id = @UsuarioId
                      AND Rol = 'Administrador'
                      AND Activo = 1)
    THROW 51000, N'Solo administrador.', 1;
DECLARE @t TABLE (
    Login      NVARCHAR (80) ,
    Nombre     NVARCHAR (150),
    Dni        CHAR (8)      ,
    Carrera    INT           ,
    Ciclo      INT           ,
    Seccion    NVARCHAR (10) ,
    Turno      NVARCHAR (20) ,
    Ingresante BIT           ,
    Clave      NVARCHAR (300),
    Correo     NVARCHAR (254));
INSERT @t
SELECT n.value('@login', 'nvarchar(80)'),
       n.value('@nombre', 'nvarchar(150)'),
       n.value('@dni', 'char(8)'),
       n.value('@carrera', 'int'),
       n.value('@ciclo', 'int'),
       n.value('@seccion', 'nvarchar(10)'),
       n.value('@turno', 'nvarchar(20)'),
       n.value('@ingresante', 'bit'),
       n.value('@clave', 'nvarchar(300)'),
       NULLIF (n.value('@correo', 'nvarchar(254)'), N'')
FROM   @Filas.nodes('/filas/f') AS a(n);
IF NOT EXISTS (SELECT 1
               FROM   @t)
   OR (SELECT COUNT(*)
       FROM   @t) > 500
    THROW 51000, N'Importa entre 1 y 500 alumnos.', 1;
IF EXISTS (SELECT 1
           FROM   @t AS t
                  LEFT OUTER JOIN
                  Carreras AS c
                  ON c.Id = t.Carrera
           WHERE  c.Id IS NULL
                  OR t.Ciclo NOT BETWEEN 1 AND 6
                  OR t.Turno NOT IN (N'Diurno', N'Nocturno')
                  OR t.Dni LIKE '%[^0-9]%'
                  OR LEN(t.Dni) <> 8
                  OR LEN(t.Nombre) < 3
                  OR LEN(t.Seccion) = 0
                  OR (c.AdmiteIngresantes = 0
                      AND t.Ingresante = 1))
    THROW 51000, N'Hay perfiles académicos inválidos.', 1;
IF EXISTS (SELECT   Login
           FROM     @t
           GROUP BY Login
           HAVING   COUNT(*) > 1)
   OR EXISTS (SELECT   Dni
              FROM     @t
              GROUP BY Dni
              HAVING   COUNT(*) > 1)
   OR EXISTS (SELECT 1
              FROM   @t AS t
                     INNER JOIN
                     Usuarios AS u
                     ON u.Login = t.Login)
   OR EXISTS (SELECT 1
              FROM   @t AS t
                     INNER JOIN
                     Estudiantes AS e
                     ON e.Dni = t.Dni)
    THROW 51000, N'Hay usuarios o DNI duplicados. No se importó ninguna fila.', 1;
INSERT Usuarios (Login, Nombre, Rol, Clave, CambiarClave, Correo)
SELECT Login,
       Nombre,
       'Alumno',
       Clave,
       1,
       Correo
FROM   @t;
INSERT Estudiantes (UsuarioId, Dni, CarreraId, Ciclo, Seccion, Turno, Ingresante)
SELECT u.Id,
       t.Dni,
       t.Carrera,
       t.Ciclo,
       t.Seccion,
       t.Turno,
       t.Ingresante
FROM   @t AS t
       INNER JOIN
       Usuarios AS u
       ON u.Login = t.Login;
INSERT  Auditoria (Actor, Accion, Detalle)
VALUES           (@UsuarioId, N'Importación de alumnos', CONCAT((SELECT COUNT(*)
                                                                 FROM   @t), N' cuentas creadas'));
COMMIT TRANSACTION;


GO
CREATE OR ALTER PROCEDURE TramitesLista
@UsuarioId INT
AS
DECLARE @Rol AS VARCHAR (20) = (SELECT Rol
                                FROM   Usuarios
                                WHERE  Id = @UsuarioId
                                       AND Activo = 1);
SELECT   t.Id,
         t.Concepto,
         u.Nombre,
         t.Estado,
         t.Monto,
         t.PagoValidado,
         t.Creado,
         t.Entrada,
         t.Vence,
         t.Motivo
FROM     Tramites AS t
         INNER JOIN
         Usuarios AS u
         ON u.Id = t.UsuarioId
WHERE    (@Rol = 'Alumno'
          AND t.UsuarioId = @UsuarioId)
         OR (@Rol = 'Tesoreria'
             AND (t.Estado = N'Tesoreria'
                  OR (t.Oficina = 'Tesoreria'
                      AND t.Estado IN (N'Evaluación previa', N'Revisión final'))))
         OR (@Rol = t.Oficina
             AND t.Estado IN (N'Evaluación previa', N'Revisión final'))
         OR @Rol = 'Direccion'
ORDER BY t.Entrada, t.Id;


GO
CREATE OR ALTER PROCEDURE TramiteVer
@UsuarioId INT, @Id INT
AS
DECLARE @Rol AS VARCHAR (20) = (SELECT Rol
                                FROM   Usuarios
                                WHERE  Id = @UsuarioId
                                       AND Activo = 1);
IF NOT EXISTS (SELECT 1
               FROM   Tramites
               WHERE  Id = @Id
                      AND ((UsuarioId = @UsuarioId
                            AND @Rol = 'Alumno')
                           OR @Rol = Oficina
                           OR @Rol = 'Direccion'
                           OR (@Rol = 'Tesoreria'
                               AND Estado = N'Tesoreria')))
    THROW 51000, N'No tienes acceso al trámite.', 1;
SELECT t.*,
       u.Nombre
FROM   Tramites AS t
       INNER JOIN
       Usuarios AS u
       ON u.Id = t.UsuarioId
WHERE  t.Id = @Id;


GO
CREATE OR ALTER PROCEDURE TramiteCrear
@UsuarioId INT, @Codigo VARCHAR (10), @Nombre NVARCHAR (150), @Contenido VARBINARY (MAX)
AS
SET XACT_ABORT ON;
BEGIN TRANSACTION;
IF NOT EXISTS (SELECT 1
               FROM   Estudiantes AS e
                      INNER JOIN
                      Usuarios AS u
                      ON u.Id = e.UsuarioId
               WHERE  u.Id = @UsuarioId
                      AND u.Activo = 1
                      AND u.Rol = 'Alumno')
    THROW 51000, N'Perfil de alumno requerido.', 1;
DECLARE @Periodo AS INT = (SELECT Id
                           FROM   Periodos
                           WHERE  Activo = 1);
IF @Periodo IS NULL
    THROW 51000, N'No hay periodo activo.', 1;
IF @Codigo IN ('4.4', '4.5', '4.6', '4.7')
   AND EXISTS (SELECT 1
               FROM   Expedientes AS x
                      INNER JOIN
                      Estudiantes AS e
                      ON e.Id = x.EstudianteId
               WHERE  e.UsuarioId = @UsuarioId
                      AND x.PeriodoId = @Periodo)
    THROW 51000, N'Solicita el beneficio antes de crear la matrícula. La matrícula existente requiere evaluación administrativa.', 1;
IF (@Codigo = '4.4'
    AND NOT EXISTS (SELECT 1
                    FROM   Estudiantes
                    WHERE  UsuarioId = @UsuarioId
                           AND Ingresante = 1))
   OR (@Codigo = '4.5'
       AND NOT EXISTS (SELECT 1
                       FROM   Estudiantes
                       WHERE  UsuarioId = @UsuarioId
                              AND Ingresante = 0))
    THROW 51000, N'El tipo de fraccionamiento no corresponde a tu perfil.', 1;
IF @Codigo IN ('4.4', '4.5', '4.6', '4.7')
   AND EXISTS (SELECT 1
               FROM   Tramites
               WHERE  UsuarioId = @UsuarioId
                      AND PeriodoId = @Periodo
                      AND Codigo IN ('4.4', '4.5', '4.6', '4.7')
                      AND Estado <> N'Rechazado')
    THROW 51000, N'Ya existe una solicitud de beneficio para este periodo.', 1;
IF NOT EXISTS (SELECT 1
               FROM   CatalogoTramites
               WHERE  Codigo = @Codigo
                      AND Codigo <> 'CUOTA'
                      AND Activo = 1
                      AND (Dias IS NOT NULL
                           OR Limite >= CONVERT (DATE, DATEADD(hour, -5, SYSUTCDATETIME()))))
    THROW 51000, N'El cronograma de este trámite no está vigente o no está configurado.', 1;
INSERT Tramites (UsuarioId, Codigo, Concepto, Requisitos, Monto, Oficina, PeriodoId, Estado, Vence)
SELECT @UsuarioId,
       Codigo,
       Nombre,
       Requisitos,
       Importe,
       Oficina,
       @Periodo,
       CASE WHEN Previa = 1 THEN N'Evaluación previa' WHEN Importe = 0 THEN N'Revisión final' ELSE N'Pendiente de voucher' END,
       COALESCE (dbo.FechaHabil(CONVERT (DATE, DATEADD(hour, -5, SYSUTCDATETIME())), Dias), Limite)
FROM   CatalogoTramites
WHERE  Codigo = @Codigo
       AND Activo = 1;
DECLARE @Id AS INT = SCOPE_IDENTITY();
INSERT  TramiteArchivos (TramiteId, Clase, Nombre, Contenido)
VALUES                 (@Id, 'Requisitos', @Nombre, @Contenido);
INSERT  TramiteEventos (TramiteId, UsuarioId, Accion, Detalle)
VALUES                (@Id, @UsuarioId, N'Presentado', N'Expediente documental recibido');
COMMIT TRANSACTION;
SELECT @Id;


GO
CREATE OR ALTER PROCEDURE TramiteActuar
@UsuarioId INT, @Id INT, @Accion VARCHAR (20), @Texto NVARCHAR (1000)='', @Operacion NVARCHAR (40)=NULL, @Fecha DATE=NULL, @Monto DECIMAL (10, 2)=0, @Nombre NVARCHAR (150)=NULL, @Contenido VARBINARY (MAX)=NULL
AS
SET XACT_ABORT ON;
BEGIN TRANSACTION;
DECLARE @Rol AS VARCHAR (20) = (SELECT Rol
                                FROM   Usuarios
                                WHERE  Id = @UsuarioId
                                       AND Activo = 1), @Dueno AS INT, @Estado AS NVARCHAR (40), @Oficina AS VARCHAR (20), @Importe AS DECIMAL (10, 2), @Entrada AS DATETIME2, @Proximo AS NVARCHAR (40);
SELECT @Dueno = UsuarioId,
       @Estado = Estado,
       @Oficina = Oficina,
       @Importe = Monto,
       @Entrada = Entrada
FROM   Tramites WITH (UPDLOCK, HOLDLOCK)
WHERE  Id = @Id;
IF @Estado IS NULL
   OR @Rol IS NULL
    THROW 51000, N'Trámite no disponible.', 1;
IF @Accion = 'Voucher'
    BEGIN
        IF @Rol <> 'Alumno'
           OR @Dueno <> @UsuarioId
           OR @Estado <> N'Pendiente de voucher'
           OR @Monto <> @Importe
           OR @Fecha IS NULL
           OR @Fecha > CONVERT (DATE, DATEADD(hour, -5, SYSUTCDATETIME()))
           OR @Fecha < CONVERT (DATE, DATEADD(hour, -5, (SELECT Creado
                                                         FROM   Tramites
                                                         WHERE  Id = @Id)))
           OR LEN(ISNULL(@Operacion, '')) < 4
           OR @Contenido IS NULL
            THROW 51000, N'Verifica el voucher, fecha e importe.', 1;
        IF EXISTS (SELECT 1
                   FROM   Expedientes WITH (UPDLOCK, HOLDLOCK)
                   WHERE  Operacion = @Operacion)
           OR EXISTS (SELECT 1
                      FROM   Tramites WITH (UPDLOCK, HOLDLOCK)
                      WHERE  Operacion = @Operacion
                             AND Id <> @Id)
            THROW 51000, N'Operación ya utilizada.', 1;
        UPDATE Tramites
        SET    Operacion = @Operacion,
               FechaPago = @Fecha
        WHERE  Id = @Id;
        SET @Proximo = N'Tesoreria';
        INSERT  TramiteArchivos (TramiteId, Clase, Nombre, Contenido)
        VALUES                 (@Id, 'Voucher', @Nombre, @Contenido);
    END
ELSE
    IF @Accion = 'Corregir'
        BEGIN
            IF @Rol <> 'Alumno'
               OR @Dueno <> @UsuarioId
               OR @Estado <> N'Observado'
               OR @Contenido IS NULL
                THROW 51000, N'No corresponde una subsanación.', 1;
            SELECT @Proximo = Retorno
            FROM   Tramites
            WHERE  Id = @Id;
            INSERT  TramiteArchivos (TramiteId, Clase, Nombre, Contenido)
            VALUES                 (@Id, CASE WHEN @Proximo = N'Tesoreria' THEN 'Voucher' ELSE 'Requisitos' END, @Nombre, @Contenido);
        END
    ELSE
        BEGIN
            IF NOT ((@Rol = 'Tesoreria'
                     AND @Estado = N'Tesoreria')
                    OR (@Rol = @Oficina
                        AND @Estado IN (N'Evaluación previa', N'Revisión final')))
                THROW 51000, N'La solicitud no corresponde a tu oficina o etapa.', 1;
            IF EXISTS (SELECT 1
                       FROM   Tramites WITH (UPDLOCK, HOLDLOCK)
                       WHERE  Estado = @Estado
                              AND (@Estado = N'Tesoreria'
                                   OR Oficina = @Oficina)
                              AND (Entrada < @Entrada
                                   OR (Entrada = @Entrada
                                       AND Id < @Id)))
                THROW 51000, N'Atiende primero la solicitud más antigua de esta cola.', 1;
            IF @Accion = 'Observar'
                BEGIN
                    IF LEN(@Texto) < 10
                        THROW 51000, N'Indica qué debe corregirse.', 1;
                    UPDATE Tramites
                    SET    Retorno = @Estado
                    WHERE  Id = @Id;
                    SET @Proximo = N'Observado';
                END
            ELSE
                IF @Accion = 'Rechazar'
                    BEGIN
                        IF LEN(@Texto) < 10
                            THROW 51000, N'Justifica el rechazo.', 1;
                        SET @Proximo = N'Rechazado';
                    END
                ELSE
                    IF @Accion = 'Aceptar'
                        BEGIN
                            IF LEN(@Texto) < 10
                                THROW 51000, N'Registra el resultado de la revisión.', 1;
                            IF @Estado = N'Evaluación previa'
                                BEGIN
                                    IF EXISTS (SELECT 1
                                               FROM   Tramites
                                               WHERE  Id = @Id
                                                      AND Codigo IN ('4.6', '4.7'))
                                       AND @Contenido IS NULL
                                        THROW 51000, N'Adjunta la resolución administrativa antes de autorizar el pago reducido.', 1;
                                    IF @Contenido IS NOT NULL
                                        INSERT  TramiteArchivos (TramiteId, Clase, Nombre, Contenido)
                                        VALUES                 (@Id, 'Aceptacion', @Nombre, @Contenido);
                                    SET @Proximo = CASE WHEN @Importe = 0 THEN N'Revisión final' ELSE N'Pendiente de voucher' END;
                                END
                            ELSE
                                IF @Estado = N'Tesoreria'
                                    BEGIN
                                        SET @Proximo = N'Revisión final';
                                        UPDATE Tramites
                                        SET    PagoValidado = 1
                                        WHERE  Id = @Id;
                                    END
                                ELSE
                                    BEGIN
                                        IF @Contenido IS NULL
                                            THROW 51000, N'Adjunta el resultado o resolución en PDF.', 1;
                                        SET @Proximo = N'Resuelto';
                                        INSERT  TramiteArchivos (TramiteId, Clase, Nombre, Contenido)
                                        VALUES                 (@Id, 'Resultado', @Nombre, @Contenido);
                                    END
                        END
                    ELSE
                        THROW 51000, N'Acción no disponible.', 1;
        END
UPDATE Tramites
SET    Estado  = @Proximo,
       Entrada = SYSUTCDATETIME(),
       Motivo  = @Texto
WHERE  Id = @Id;
IF @Proximo = N'Resuelto'
   AND EXISTS (SELECT 1
               FROM   Tramites
               WHERE  Id = @Id
                      AND Codigo IN ('4.4', '4.5'))
   AND NOT EXISTS (SELECT 1
                   FROM   Tramites
                   WHERE  OrigenId = @Id)
    BEGIN
        INSERT Tramites (UsuarioId, Codigo, Concepto, Requisitos, Monto, Oficina, PeriodoId, Estado, Vence, OrigenId)
        SELECT UsuarioId,
               'CUOTA',
               N'Segunda cuota de matrícula',
               N'Voucher por saldo de matrícula según declaración jurada. Fecha referencial: cierre del periodo; la oficina debe registrar la fecha pactada en su resolución.',
               100,
               'Tesoreria',
               PeriodoId,
               N'Pendiente de voucher',
               p.Fin,
               t.Id
        FROM   Tramites AS t
               INNER JOIN
               Periodos AS p
               ON p.Id = t.PeriodoId
        WHERE  t.Id = @Id;
        INSERT  TramiteEventos (TramiteId, UsuarioId, Accion, Detalle)
        VALUES                (CONVERT (INT, SCOPE_IDENTITY()), @UsuarioId, N'Cuota generada', N'Saldo de fraccionamiento: S/100.');
    END
IF @Estado = N'Tesoreria'
   AND @Accion = 'Aceptar'
    UPDATE Expedientes
    SET    SaldoFraccionado = 0
    WHERE  TramiteOrigenId = (SELECT OrigenId
                              FROM   Tramites
                              WHERE  Id = @Id);
INSERT  TramiteEventos (TramiteId, UsuarioId, Accion, Detalle)
VALUES                (@Id, @UsuarioId, @Accion, @Texto);
COMMIT TRANSACTION;


GO
CREATE OR ALTER PROCEDURE TramiteDocumentos
@UsuarioId INT, @Id INT, @ArchivoId INT=0
AS
DECLARE @Rol AS VARCHAR (20) = (SELECT Rol
                                FROM   Usuarios
                                WHERE  Id = @UsuarioId
                                       AND Activo = 1);
IF NOT EXISTS (SELECT 1
               FROM   Tramites
               WHERE  Id = @Id
                      AND ((UsuarioId = @UsuarioId
                            AND @Rol = 'Alumno')
                           OR @Rol = Oficina
                           OR @Rol = 'Direccion'
                           OR (@Rol = 'Tesoreria'
                               AND Estado = N'Tesoreria')))
    THROW 51000, N'Acceso denegado.', 1;
IF @ArchivoId = 0
    SELECT   Id,
             Clase,
             Nombre,
             Creado
    FROM     TramiteArchivos
    WHERE    TramiteId = @Id
    ORDER BY Id DESC;
ELSE
    SELECT Nombre,
           Contenido
    FROM   TramiteArchivos
    WHERE  TramiteId = @Id
           AND Id = @ArchivoId;


GO
CREATE OR ALTER PROCEDURE TramiteHistorial
@UsuarioId INT, @Id INT
AS
DECLARE @Rol AS VARCHAR (20) = (SELECT Rol
                                FROM   Usuarios
                                WHERE  Id = @UsuarioId
                                       AND Activo = 1);
IF NOT EXISTS (SELECT 1
               FROM   Tramites
               WHERE  Id = @Id
                      AND ((UsuarioId = @UsuarioId
                            AND @Rol = 'Alumno')
                           OR @Rol = Oficina
                           OR @Rol = 'Direccion'
                           OR (@Rol = 'Tesoreria'
                               AND Estado = N'Tesoreria')))
    THROW 51000, N'Acceso denegado.', 1;
SELECT   e.Fecha,
         u.Nombre,
         e.Accion,
         e.Detalle
FROM     TramiteEventos AS e
         INNER JOIN
         Usuarios AS u
         ON u.Id = e.UsuarioId
WHERE    TramiteId = @Id
ORDER BY e.Id;


GO
CREATE OR ALTER PROCEDURE CatalogoConfigurar
@UsuarioId INT, @Codigo VARCHAR (10), @Fecha DATE, @Texto NVARCHAR (100)=''
AS
IF NOT EXISTS (SELECT 1
               FROM   Usuarios
               WHERE  Id = @UsuarioId
                      AND Rol IN ('Administrador', 'Administrador')
                      AND Activo = 1)
    THROW 51000, N'Acceso denegado.', 1;
IF @Codigo = 'FERIADO'
    BEGIN
        IF NOT EXISTS (SELECT 1
                       FROM   Feriados
                       WHERE  Fecha = @Fecha)
            INSERT  Feriados
            VALUES (@Fecha, @Texto);
    END
ELSE
    BEGIN
        IF @Fecha < CONVERT (DATE, GETDATE())
            THROW 51000, N'Indica un cronograma vigente.', 1;
        UPDATE CatalogoTramites
        SET    Limite = @Fecha
        WHERE  Codigo = @Codigo
               AND Dias IS NULL;
        IF @@ROWCOUNT <> 1
            THROW 51000, N'El código no existe o usa un plazo en días hábiles.', 1;
    END
INSERT  Auditoria (Actor, Accion, Detalle)
VALUES           (@UsuarioId, N'Calendario actualizado', @Codigo);


GO
CREATE OR ALTER TRIGGER ColaMatricula
    ON Expedientes
    AFTER UPDATE
    AS IF TRIGGER_NESTLEVEL() > 1
           RETURN;
       IF EXISTS (SELECT 1
                  FROM   inserted AS i
                         INNER JOIN
                         deleted AS d
                         ON i.Id = d.Id
                         INNER JOIN
                         Expedientes AS x
                         ON x.Estado = d.Estado
                            AND (x.EntradaCola < d.EntradaCola
                                 OR (x.EntradaCola = d.EntradaCola
                                     AND x.Id < d.Id))
                  WHERE  i.Estado <> d.Estado
                         AND d.Estado IN (N'En revisión de Tesorería', N'En revisión de Secretaría'))
           THROW 51000, N'Atiende primero la solicitud más antigua de esta cola.', 1;
       UPDATE x
       SET    EntradaCola = SYSUTCDATETIME()
       FROM   Expedientes AS x
              INNER JOIN
              inserted AS i
              ON i.Id = x.Id
              INNER JOIN
              deleted AS d
              ON d.Id = i.Id
       WHERE  i.Estado <> d.Estado;


GO
CREATE OR ALTER TRIGGER OperacionUnicaMatricula
    ON Expedientes
    AFTER INSERT, UPDATE
    AS IF EXISTS (SELECT 1
                  FROM   inserted AS i
                         INNER JOIN
                         Tramites AS t WITH (UPDLOCK, HOLDLOCK)
                         ON t.Operacion = i.Operacion)
           THROW 51000, N'La operación ya fue usada en otro trámite.', 1;


GO
IF NOT EXISTS (SELECT 1
               FROM   CatalogoTramites
               WHERE  Codigo = '3.1')
    INSERT  CatalogoTramites (Codigo, Nombre, Requisitos, Importe, Dias, Oficina, Previa)
    VALUES                  ('3.1', N'Traslado interno de carrera', N'Solicitud al Director; carpeta de postulante; boletas de primer y segundo semestre. Pago después de aceptación.', 200, NULL, 'Secretaria', 1);

IF NOT EXISTS (SELECT 1
               FROM   CatalogoTramites
               WHERE  Codigo = '3.2')
    INSERT  CatalogoTramites (Codigo, Nombre, Requisitos, Importe, Dias, Oficina, Previa)
    VALUES                  ('3.2', N'Cambio de turno', N'Solicitud al Director; boleta de notas; documento sustentatorio. Pago después de aceptación.', 120, NULL, 'Secretaria', 1);

IF NOT EXISTS (SELECT 1
               FROM   CatalogoTramites
               WHERE  Codigo = '4.4')
    INSERT  CatalogoTramites (Codigo, Nombre, Requisitos, Importe, Dias, Oficina, Previa)
    VALUES                  ('4.4', N'Fraccionamiento: ingresante', N'Boleta de notas; declaración jurada; solicitud. Dos partes.', 100, 1, 'Tesoreria', 1);

IF NOT EXISTS (SELECT 1
               FROM   CatalogoTramites
               WHERE  Codigo = '4.5')
    INSERT  CatalogoTramites (Codigo, Nombre, Requisitos, Importe, Dias, Oficina, Previa)
    VALUES                  ('4.5', N'Fraccionamiento: regular', N'Boleta de notas; declaración jurada; solicitud. Dos partes.', 100, 1, 'Tesoreria', 1);

IF NOT EXISTS (SELECT 1
               FROM   CatalogoTramites
               WHERE  Codigo = '4.6')
    INSERT  CatalogoTramites (Codigo, Nombre, Requisitos, Importe, Dias, Oficina, Previa)
    VALUES                  ('4.6', N'Media beca por rendimiento', N'Boleta de notas; sustento del rendimiento. Resolución administrativa de Dirección.', 100, NULL, 'Direccion', 1);

IF NOT EXISTS (SELECT 1
               FROM   CatalogoTramites
               WHERE  Codigo = '4.7')
    INSERT  CatalogoTramites (Codigo, Nombre, Requisitos, Importe, Dias, Oficina, Previa)
    VALUES                  ('4.7', N'Media beca por trabajador o familiar', N'Boleta de notas; sustento laboral o familiar. Resolución administrativa de Dirección.', 100, NULL, 'Direccion', 1);

IF NOT EXISTS (SELECT 1
               FROM   CatalogoTramites
               WHERE  Codigo = '4.8')
    INSERT  CatalogoTramites (Codigo, Nombre, Requisitos, Importe, Dias, Oficina, Previa)
    VALUES                  ('4.8', N'Reserva de matrícula', N'Declaración jurada y recibo de pago.', 30, 5, 'Secretaria', 0);

IF NOT EXISTS (SELECT 1
               FROM   CatalogoTramites
               WHERE  Codigo = '7.1')
    INSERT  CatalogoTramites (Codigo, Nombre, Requisitos, Importe, Dias, Oficina, Previa)
    VALUES                  ('7.1', N'Convalidación de estudios', N'Solicitud al Director; certificados y recibos originales; recibo de pago. Cotejo presencial de originales.', 100, NULL, 'Secretaria', 1);

IF NOT EXISTS (SELECT 1
               FROM   CatalogoTramites
               WHERE  Codigo = '8.1')
    INSERT  CatalogoTramites (Codigo, Nombre, Requisitos, Importe, Dias, Oficina, Previa)
    VALUES                  ('8.1', N'Repitencia de unidad: estudiante', N'Verificación de horarios; boleta de notas. No exceder 24 créditos por periodo.', 50, 1, 'Secretaria', 1);

IF NOT EXISTS (SELECT 1
               FROM   CatalogoTramites
               WHERE  Codigo = '8.2')
    INSERT  CatalogoTramites (Codigo, Nombre, Requisitos, Importe, Dias, Oficina, Previa)
    VALUES                  ('8.2', N'Repitencia de unidad: egresado', N'Verificación de horarios; historial académico; recibo de pago.', 70, 1, 'Secretaria', 1);

IF NOT EXISTS (SELECT 1
               FROM   CatalogoTramites
               WHERE  Codigo = '8.3')
    INSERT  CatalogoTramites (Codigo, Nombre, Requisitos, Importe, Dias, Oficina, Previa)
    VALUES                  ('8.3', N'Repitencia de módulo', N'Historial académico y recibo de pago.', 200, 1, 'Secretaria', 0);

IF NOT EXISTS (SELECT 1
               FROM   CatalogoTramites
               WHERE  Codigo = '8.4')
    INSERT  CatalogoTramites (Codigo, Nombre, Requisitos, Importe, Dias, Oficina, Previa)
    VALUES                  ('8.4', N'Reingreso', N'Solicitud al Director; boleta de notas; vacantes disponibles. Pago después de aceptación.', 50, NULL, 'Secretaria', 1);

IF NOT EXISTS (SELECT 1
               FROM   CatalogoTramites
               WHERE  Codigo = '10.1')
    INSERT  CatalogoTramites (Codigo, Nombre, Requisitos, Importe, Dias, Oficina, Previa)
    VALUES                  ('10.1', N'Récord de notas: hasta 1998', N'Solicitud al Director y recibo de pago.', 60, 10, 'Secretaria', 0);

IF NOT EXISTS (SELECT 1
               FROM   CatalogoTramites
               WHERE  Codigo = '10.2')
    INSERT  CatalogoTramites (Codigo, Nombre, Requisitos, Importe, Dias, Oficina, Previa)
    VALUES                  ('10.2', N'Récord de notas: desde 1999', N'Solicitud al Director y recibo de pago.', 60, 10, 'Secretaria', 0);

IF NOT EXISTS (SELECT 1
               FROM   CatalogoTramites
               WHERE  Codigo = '20.1')
    INSERT  CatalogoTramites (Codigo, Nombre, Requisitos, Importe, Dias, Oficina, Previa)
    VALUES                  ('20.1', N'Duplicado de recibo de caja', N'Identificación del recibo original. Gratuito.', 0, 2, 'Tesoreria', 0);

IF NOT EXISTS (SELECT 1
               FROM   CatalogoTramites
               WHERE  Codigo = '20.2')
    INSERT  CatalogoTramites (Codigo, Nombre, Requisitos, Importe, Dias, Oficina, Previa)
    VALUES                  ('20.2', N'Duplicado de boleta de notas', N'Solicitud al Director y recibo de pago.', 15, 2, 'Secretaria', 0);

IF NOT EXISTS (SELECT 1
               FROM   CatalogoTramites
               WHERE  Codigo = '21.1')
    INSERT  CatalogoTramites (Codigo, Nombre, Requisitos, Importe, Dias, Oficina, Previa)
    VALUES                  ('21.1', N'Fedateo de documentos', N'Originales y copias. PDF de referencia; cotejo presencial obligatorio.', 0, 5, 'Secretaria', 0);

IF NOT EXISTS (SELECT 1
               FROM   CatalogoTramites
               WHERE  Codigo = 'CUOTA')
    INSERT  CatalogoTramites (Codigo, Nombre, Requisitos, Importe, Dias, Oficina, Previa)
    VALUES                  ('CUOTA', N'Segunda cuota', N'Voucher de saldo', 100, 1, 'Tesoreria', 0);

IF NOT EXISTS (SELECT 1
               FROM   Carreras)
    INSERT  Carreras
    VALUES (1, N'Desarrollo de Sistemas de Información', 1),
    (2, N'Contabilidad', 1),
    (3, N'Gestión Administrativa', 1),
    (4, N'Computación e Informática', 0);

IF NOT EXISTS (SELECT 1
               FROM   Periodos)
    INSERT  Periodos (Nombre, Inicio, Fin, Activo, Tarifa)
    VALUES          (CONCAT(YEAR(GETDATE()), N' - Práctica'), DATEFROMPARTS(YEAR(GETDATE()), 1, 1), DATEFROMPARTS(YEAR(GETDATE()), 12, 31), 1, 200);

IF NOT EXISTS (SELECT 1
               FROM   Usuarios
               WHERE  Login = 'tesoreria')
    INSERT  Usuarios (Login, Nombre, Rol, Clave, CambiarClave)
    VALUES          ('tesoreria', N'Lucía Mendoza Rojas', 'Tesoreria', '100000:M4pMjfSWZKTQ15UevYgbeA==:n33eQEvaalqN7pgEQw3iOSCld4N/k5Jp4SHxYiy0pqI=', 1);

IF NOT EXISTS (SELECT 1
               FROM   Usuarios
               WHERE  Login = 'secretaria')
    INSERT  Usuarios (Login, Nombre, Rol, Clave, CambiarClave)
    VALUES          ('secretaria', N'Patricia Salazar León', 'Secretaria', '100000:ZiGM+DSvEbtI1KEe3CrTRw==:36eKUlP7ch8hJ8DA3veQABibnaGYGj7X7btz+pZT384=', 1);

IF NOT EXISTS (SELECT 1
               FROM   Usuarios
               WHERE  Login = 'administracion')
    INSERT  Usuarios (Login, Nombre, Rol, Clave, CambiarClave)
    VALUES          ('administracion', N'Miguel Torres Ríos', 'Administracion', '100000:wZiJskZiFlEG+jrTlWtWkw==:Qp6wgvCO7MRegT+A039u9u9MNUgXP4U8f50sfp9L0Vk=', 1);

IF NOT EXISTS (SELECT 1
               FROM   Usuarios
               WHERE  Login = 'admin')
    INSERT  Usuarios (Login, Nombre, Rol, Clave, CambiarClave)
    VALUES          ('admin', N'Daniel Herrera Soto', 'Administrador', '100000:JtFcsLU75h6Zkpr09tQA3w==:P2JUgVuPmr19VtsrfTTf4GGkQ+3lh/El9Wkf9yUu0Ew=', 1);

IF NOT EXISTS (SELECT 1
               FROM   Usuarios
               WHERE  Login = 'soporte')
    INSERT  Usuarios (Login, Nombre, Rol, Clave, CambiarClave)
    VALUES          ('soporte', N'Andrés Vega Ruiz', 'Soporte', '100000:jJO4XBX+AP/rE6+w60gEKA==:joNdPF5eosepfK5ahmkBUxEVOnuUDZvYfkl68d2vV30=', 1);

IF NOT EXISTS (SELECT 1
               FROM   Usuarios
               WHERE  Login = 'direccion')
    INSERT  Usuarios (Login, Nombre, Rol, Clave, CambiarClave)
    VALUES          ('direccion', N'Rosa Valdivia Pérez', 'Direccion', '100000:bXrA7BHyWbdM9mYRpINDqw==:xwnVtv20/QsE0djkcOcDNQ8/0UQaj1sVDwqL0MNrmdE=', 1);

IF NOT EXISTS (SELECT 1
               FROM   Usuarios
               WHERE  Login = 'alumno')
    INSERT  Usuarios (Login, Nombre, Rol, Clave, CambiarClave)
    VALUES          ('alumno', N'Ana Quispe Flores', 'Alumno', '100000:4HcbQu9o1RDhAIZ6BvxgzQ==:AQBCuGoeWT6D5OnIXZ4dgF17pkobRqXzq3Lk+x4q5IQ=', 1);

IF NOT EXISTS (SELECT 1
               FROM   Estudiantes
               WHERE  UsuarioId = (SELECT Id
                                   FROM   Usuarios
                                   WHERE  Login = 'alumno'))
    INSERT Estudiantes (UsuarioId, Dni, CarreraId, Ciclo, Seccion, Turno, Ingresante)
    SELECT Id,
           '90000001',
           1,
           1,
           'A',
           N'Diurno',
           1
    FROM   Usuarios
    WHERE  Login = 'alumno';

IF NOT EXISTS (SELECT 1
               FROM   Usuarios
               WHERE  Login = 'regular')
    INSERT  Usuarios (Login, Nombre, Rol, Clave, CambiarClave)
    VALUES          ('regular', N'Luis Ramos Castillo', 'Alumno', '100000:y7KrdaZNl8B3ORjXbcfYaQ==:+XwBWI8AUYdt+XTD5vzSAVvX5RUKrWofMSNtk6Edt2w=', 1);

IF NOT EXISTS (SELECT 1
               FROM   Estudiantes
               WHERE  UsuarioId = (SELECT Id
                                   FROM   Usuarios
                                   WHERE  Login = 'regular'))
    INSERT Estudiantes (UsuarioId, Dni, CarreraId, Ciclo, Seccion, Turno, Ingresante)
    SELECT Id,
           '90000002',
           1,
           2,
           'A',
           N'Nocturno',
           0
    FROM   Usuarios
    WHERE  Login = 'regular';

IF NOT EXISTS (SELECT 1
               FROM   Usuarios
               WHERE  Login = 'valeria')
    INSERT  Usuarios (Login, Nombre, Rol, Clave, CambiarClave)
    VALUES          ('valeria', N'Valeria Medina López', 'Alumno', '100000:8ydsLgzAnSn/UVyjYBiRfw==:6f9vqlIn3AH5yOTQxlPAAWhrDdoKamzQgdApWEMjLQk=', 1);

IF NOT EXISTS (SELECT 1
               FROM   Estudiantes
               WHERE  UsuarioId = (SELECT Id
                                   FROM   Usuarios
                                   WHERE  Login = 'valeria'))
    INSERT Estudiantes (UsuarioId, Dni, CarreraId, Ciclo, Seccion, Turno, Ingresante)
    SELECT Id,
           '90000003',
           2,
           1,
           'A',
           N'Diurno',
           1
    FROM   Usuarios
    WHERE  Login = 'valeria';

IF NOT EXISTS (SELECT 1
               FROM   Usuarios
               WHERE  Login = 'diego')
    INSERT  Usuarios (Login, Nombre, Rol, Clave, CambiarClave)
    VALUES          ('diego', N'Diego Paredes Silva', 'Alumno', '100000:oZb2AqXXRki8jReDpx9zQQ==:Cjxmb9WPSbkPVmsUjho0acQM6Abz5flIopqrbYsbajk=', 1);

IF NOT EXISTS (SELECT 1
               FROM   Estudiantes
               WHERE  UsuarioId = (SELECT Id
                                   FROM   Usuarios
                                   WHERE  Login = 'diego'))
    INSERT Estudiantes (UsuarioId, Dni, CarreraId, Ciclo, Seccion, Turno, Ingresante)
    SELECT Id,
           '90000004',
           2,
           2,
           'A',
           N'Nocturno',
           0
    FROM   Usuarios
    WHERE  Login = 'diego';

IF NOT EXISTS (SELECT 1
               FROM   Usuarios
               WHERE  Login = 'camila')
    INSERT  Usuarios (Login, Nombre, Rol, Clave, CambiarClave)
    VALUES          ('camila', N'Camila Rojas Díaz', 'Alumno', '100000:L2FDe1j/1wtUWidlJN1VJA==:Ys+NTZp8WP927UuF3IWxKHYzo/uL4J9Tm6sxwTwgguA=', 1);

IF NOT EXISTS (SELECT 1
               FROM   Estudiantes
               WHERE  UsuarioId = (SELECT Id
                                   FROM   Usuarios
                                   WHERE  Login = 'camila'))
    INSERT Estudiantes (UsuarioId, Dni, CarreraId, Ciclo, Seccion, Turno, Ingresante)
    SELECT Id,
           '90000005',
           3,
           1,
           'A',
           N'Diurno',
           1
    FROM   Usuarios
    WHERE  Login = 'camila';

IF NOT EXISTS (SELECT 1
               FROM   Usuarios
               WHERE  Login = 'mateo')
    INSERT  Usuarios (Login, Nombre, Rol, Clave, CambiarClave)
    VALUES          ('mateo', N'Mateo Vargas Peña', 'Alumno', '100000:E8X07v9Q8ey2mpAAZR62tw==:7gbXhMGygip2bFRvM28tdVDsH48U7X9Wgs3ebbYpyMY=', 1);

IF NOT EXISTS (SELECT 1
               FROM   Estudiantes
               WHERE  UsuarioId = (SELECT Id
                                   FROM   Usuarios
                                   WHERE  Login = 'mateo'))
    INSERT Estudiantes (UsuarioId, Dni, CarreraId, Ciclo, Seccion, Turno, Ingresante)
    SELECT Id,
           '90000006',
           3,
           2,
           'A',
           N'Nocturno',
           0
    FROM   Usuarios
    WHERE  Login = 'mateo';

IF NOT EXISTS (SELECT 1
               FROM   Usuarios
               WHERE  Login = 'fernanda')
    INSERT  Usuarios (Login, Nombre, Rol, Clave, CambiarClave)
    VALUES          ('fernanda', N'Fernanda Soto Cruz', 'Alumno', '100000:FKkaxUcohNSNbr07OonDsQ==:hrmCmK5kOGhAluwDiMzt86OBlg4i0A5NH68C8sfdesw=', 1);

IF NOT EXISTS (SELECT 1
               FROM   Estudiantes
               WHERE  UsuarioId = (SELECT Id
                                   FROM   Usuarios
                                   WHERE  Login = 'fernanda'))
    INSERT Estudiantes (UsuarioId, Dni, CarreraId, Ciclo, Seccion, Turno, Ingresante)
    SELECT Id,
           '90000007',
           4,
           5,
           'A',
           N'Diurno',
           0
    FROM   Usuarios
    WHERE  Login = 'fernanda';

IF NOT EXISTS (SELECT 1
               FROM   Usuarios
               WHERE  Login = 'gabriel')
    INSERT  Usuarios (Login, Nombre, Rol, Clave, CambiarClave)
    VALUES          ('gabriel', N'Gabriel Castro Luna', 'Alumno', '100000:TmjlVrae4M2mfSuJUhHp/A==:Ttf9hyZMQfejmQXkvO241xHA47xB0Xh+0FJCk/5glQg=', 1);

IF NOT EXISTS (SELECT 1
               FROM   Estudiantes
               WHERE  UsuarioId = (SELECT Id
                                   FROM   Usuarios
                                   WHERE  Login = 'gabriel'))
    INSERT Estudiantes (UsuarioId, Dni, CarreraId, Ciclo, Seccion, Turno, Ingresante)
    SELECT Id,
           '90000008',
           4,
           6,
           'A',
           N'Nocturno',
           0
    FROM   Usuarios
    WHERE  Login = 'gabriel';

IF NOT EXISTS (SELECT 1
               FROM   Unidades
               WHERE  CarreraId = 1
                      AND Ciclo = 1
                      AND Nombre = N'Fundamentos de programación')
    INSERT  Unidades (CarreraId, Ciclo, Nombre, Creditos)
    VALUES          (1, 1, N'Fundamentos de programación', 4);

IF NOT EXISTS (SELECT 1
               FROM   Unidades
               WHERE  CarreraId = 1
                      AND Ciclo = 1
                      AND Nombre = N'Matemática aplicada')
    INSERT  Unidades (CarreraId, Ciclo, Nombre, Creditos)
    VALUES          (1, 1, N'Matemática aplicada', 4);

IF NOT EXISTS (SELECT 1
               FROM   Unidades
               WHERE  CarreraId = 1
                      AND Ciclo = 1
                      AND Nombre = N'Comunicación profesional')
    INSERT  Unidades (CarreraId, Ciclo, Nombre, Creditos)
    VALUES          (1, 1, N'Comunicación profesional', 4);

IF NOT EXISTS (SELECT 1
               FROM   Unidades
               WHERE  CarreraId = 1
                      AND Ciclo = 2
                      AND Nombre = N'Programación orientada a objetos')
    INSERT  Unidades (CarreraId, Ciclo, Nombre, Creditos)
    VALUES          (1, 2, N'Programación orientada a objetos', 4);

IF NOT EXISTS (SELECT 1
               FROM   Unidades
               WHERE  CarreraId = 1
                      AND Ciclo = 2
                      AND Nombre = N'Base de datos')
    INSERT  Unidades (CarreraId, Ciclo, Nombre, Creditos)
    VALUES          (1, 2, N'Base de datos', 4);

IF NOT EXISTS (SELECT 1
               FROM   Unidades
               WHERE  CarreraId = 1
                      AND Ciclo = 2
                      AND Nombre = N'Análisis de sistemas')
    INSERT  Unidades (CarreraId, Ciclo, Nombre, Creditos)
    VALUES          (1, 2, N'Análisis de sistemas', 4);

IF NOT EXISTS (SELECT 1
               FROM   Unidades
               WHERE  CarreraId = 1
                      AND Ciclo = 3
                      AND Nombre = N'Desarrollo web')
    INSERT  Unidades (CarreraId, Ciclo, Nombre, Creditos)
    VALUES          (1, 3, N'Desarrollo web', 4);

IF NOT EXISTS (SELECT 1
               FROM   Unidades
               WHERE  CarreraId = 1
                      AND Ciclo = 3
                      AND Nombre = N'Modelado de datos')
    INSERT  Unidades (CarreraId, Ciclo, Nombre, Creditos)
    VALUES          (1, 3, N'Modelado de datos', 4);

IF NOT EXISTS (SELECT 1
               FROM   Unidades
               WHERE  CarreraId = 1
                      AND Ciclo = 3
                      AND Nombre = N'Pruebas de software')
    INSERT  Unidades (CarreraId, Ciclo, Nombre, Creditos)
    VALUES          (1, 3, N'Pruebas de software', 4);

IF NOT EXISTS (SELECT 1
               FROM   Unidades
               WHERE  CarreraId = 1
                      AND Ciclo = 4
                      AND Nombre = N'Aplicaciones empresariales')
    INSERT  Unidades (CarreraId, Ciclo, Nombre, Creditos)
    VALUES          (1, 4, N'Aplicaciones empresariales', 4);

IF NOT EXISTS (SELECT 1
               FROM   Unidades
               WHERE  CarreraId = 1
                      AND Ciclo = 4
                      AND Nombre = N'Redes de computadoras')
    INSERT  Unidades (CarreraId, Ciclo, Nombre, Creditos)
    VALUES          (1, 4, N'Redes de computadoras', 4);

IF NOT EXISTS (SELECT 1
               FROM   Unidades
               WHERE  CarreraId = 1
                      AND Ciclo = 4
                      AND Nombre = N'Gestión de proyectos')
    INSERT  Unidades (CarreraId, Ciclo, Nombre, Creditos)
    VALUES          (1, 4, N'Gestión de proyectos', 4);

IF NOT EXISTS (SELECT 1
               FROM   Unidades
               WHERE  CarreraId = 1
                      AND Ciclo = 5
                      AND Nombre = N'Servicios web')
    INSERT  Unidades (CarreraId, Ciclo, Nombre, Creditos)
    VALUES          (1, 5, N'Servicios web', 4);

IF NOT EXISTS (SELECT 1
               FROM   Unidades
               WHERE  CarreraId = 1
                      AND Ciclo = 5
                      AND Nombre = N'Seguridad informática')
    INSERT  Unidades (CarreraId, Ciclo, Nombre, Creditos)
    VALUES          (1, 5, N'Seguridad informática', 4);

IF NOT EXISTS (SELECT 1
               FROM   Unidades
               WHERE  CarreraId = 1
                      AND Ciclo = 5
                      AND Nombre = N'Diseño de interfaces')
    INSERT  Unidades (CarreraId, Ciclo, Nombre, Creditos)
    VALUES          (1, 5, N'Diseño de interfaces', 4);

IF NOT EXISTS (SELECT 1
               FROM   Unidades
               WHERE  CarreraId = 1
                      AND Ciclo = 6
                      AND Nombre = N'Proyecto integrador')
    INSERT  Unidades (CarreraId, Ciclo, Nombre, Creditos)
    VALUES          (1, 6, N'Proyecto integrador', 4);

IF NOT EXISTS (SELECT 1
               FROM   Unidades
               WHERE  CarreraId = 1
                      AND Ciclo = 6
                      AND Nombre = N'Calidad de software')
    INSERT  Unidades (CarreraId, Ciclo, Nombre, Creditos)
    VALUES          (1, 6, N'Calidad de software', 4);

IF NOT EXISTS (SELECT 1
               FROM   Unidades
               WHERE  CarreraId = 1
                      AND Ciclo = 6
                      AND Nombre = N'Emprendimiento tecnológico')
    INSERT  Unidades (CarreraId, Ciclo, Nombre, Creditos)
    VALUES          (1, 6, N'Emprendimiento tecnológico', 4);

IF NOT EXISTS (SELECT 1
               FROM   Unidades
               WHERE  CarreraId = 2
                      AND Ciclo = 1
                      AND Nombre = N'Fundamentos de contabilidad')
    INSERT  Unidades (CarreraId, Ciclo, Nombre, Creditos)
    VALUES          (2, 1, N'Fundamentos de contabilidad', 4);

IF NOT EXISTS (SELECT 1
               FROM   Unidades
               WHERE  CarreraId = 2
                      AND Ciclo = 1
                      AND Nombre = N'Documentación comercial')
    INSERT  Unidades (CarreraId, Ciclo, Nombre, Creditos)
    VALUES          (2, 1, N'Documentación comercial', 4);

IF NOT EXISTS (SELECT 1
               FROM   Unidades
               WHERE  CarreraId = 2
                      AND Ciclo = 1
                      AND Nombre = N'Matemática financiera')
    INSERT  Unidades (CarreraId, Ciclo, Nombre, Creditos)
    VALUES          (2, 1, N'Matemática financiera', 4);

IF NOT EXISTS (SELECT 1
               FROM   Unidades
               WHERE  CarreraId = 2
                      AND Ciclo = 2
                      AND Nombre = N'Contabilidad general')
    INSERT  Unidades (CarreraId, Ciclo, Nombre, Creditos)
    VALUES          (2, 2, N'Contabilidad general', 4);

IF NOT EXISTS (SELECT 1
               FROM   Unidades
               WHERE  CarreraId = 2
                      AND Ciclo = 2
                      AND Nombre = N'Costos básicos')
    INSERT  Unidades (CarreraId, Ciclo, Nombre, Creditos)
    VALUES          (2, 2, N'Costos básicos', 4);

IF NOT EXISTS (SELECT 1
               FROM   Unidades
               WHERE  CarreraId = 2
                      AND Ciclo = 2
                      AND Nombre = N'Estadística aplicada')
    INSERT  Unidades (CarreraId, Ciclo, Nombre, Creditos)
    VALUES          (2, 2, N'Estadística aplicada', 4);

IF NOT EXISTS (SELECT 1
               FROM   Unidades
               WHERE  CarreraId = 2
                      AND Ciclo = 3
                      AND Nombre = N'Contabilidad de costos')
    INSERT  Unidades (CarreraId, Ciclo, Nombre, Creditos)
    VALUES          (2, 3, N'Contabilidad de costos', 4);

IF NOT EXISTS (SELECT 1
               FROM   Unidades
               WHERE  CarreraId = 2
                      AND Ciclo = 3
                      AND Nombre = N'Tributación')
    INSERT  Unidades (CarreraId, Ciclo, Nombre, Creditos)
    VALUES          (2, 3, N'Tributación', 4);

IF NOT EXISTS (SELECT 1
               FROM   Unidades
               WHERE  CarreraId = 2
                      AND Ciclo = 3
                      AND Nombre = N'Planillas')
    INSERT  Unidades (CarreraId, Ciclo, Nombre, Creditos)
    VALUES          (2, 3, N'Planillas', 4);

IF NOT EXISTS (SELECT 1
               FROM   Unidades
               WHERE  CarreraId = 2
                      AND Ciclo = 4
                      AND Nombre = N'Contabilidad financiera')
    INSERT  Unidades (CarreraId, Ciclo, Nombre, Creditos)
    VALUES          (2, 4, N'Contabilidad financiera', 4);

IF NOT EXISTS (SELECT 1
               FROM   Unidades
               WHERE  CarreraId = 2
                      AND Ciclo = 4
                      AND Nombre = N'Presupuestos')
    INSERT  Unidades (CarreraId, Ciclo, Nombre, Creditos)
    VALUES          (2, 4, N'Presupuestos', 4);

IF NOT EXISTS (SELECT 1
               FROM   Unidades
               WHERE  CarreraId = 2
                      AND Ciclo = 4
                      AND Nombre = N'Legislación laboral')
    INSERT  Unidades (CarreraId, Ciclo, Nombre, Creditos)
    VALUES          (2, 4, N'Legislación laboral', 4);

IF NOT EXISTS (SELECT 1
               FROM   Unidades
               WHERE  CarreraId = 2
                      AND Ciclo = 5
                      AND Nombre = N'Auditoría contable')
    INSERT  Unidades (CarreraId, Ciclo, Nombre, Creditos)
    VALUES          (2, 5, N'Auditoría contable', 4);

IF NOT EXISTS (SELECT 1
               FROM   Unidades
               WHERE  CarreraId = 2
                      AND Ciclo = 5
                      AND Nombre = N'Finanzas empresariales')
    INSERT  Unidades (CarreraId, Ciclo, Nombre, Creditos)
    VALUES          (2, 5, N'Finanzas empresariales', 4);

IF NOT EXISTS (SELECT 1
               FROM   Unidades
               WHERE  CarreraId = 2
                      AND Ciclo = 5
                      AND Nombre = N'Sistemas contables')
    INSERT  Unidades (CarreraId, Ciclo, Nombre, Creditos)
    VALUES          (2, 5, N'Sistemas contables', 4);

IF NOT EXISTS (SELECT 1
               FROM   Unidades
               WHERE  CarreraId = 2
                      AND Ciclo = 6
                      AND Nombre = N'Proyecto contable')
    INSERT  Unidades (CarreraId, Ciclo, Nombre, Creditos)
    VALUES          (2, 6, N'Proyecto contable', 4);

IF NOT EXISTS (SELECT 1
               FROM   Unidades
               WHERE  CarreraId = 2
                      AND Ciclo = 6
                      AND Nombre = N'Análisis financiero')
    INSERT  Unidades (CarreraId, Ciclo, Nombre, Creditos)
    VALUES          (2, 6, N'Análisis financiero', 4);

IF NOT EXISTS (SELECT 1
               FROM   Unidades
               WHERE  CarreraId = 2
                      AND Ciclo = 6
                      AND Nombre = N'Ética profesional')
    INSERT  Unidades (CarreraId, Ciclo, Nombre, Creditos)
    VALUES          (2, 6, N'Ética profesional', 4);

IF NOT EXISTS (SELECT 1
               FROM   Unidades
               WHERE  CarreraId = 3
                      AND Ciclo = 1
                      AND Nombre = N'Fundamentos de administración')
    INSERT  Unidades (CarreraId, Ciclo, Nombre, Creditos)
    VALUES          (3, 1, N'Fundamentos de administración', 4);

IF NOT EXISTS (SELECT 1
               FROM   Unidades
               WHERE  CarreraId = 3
                      AND Ciclo = 1
                      AND Nombre = N'Comunicación empresarial')
    INSERT  Unidades (CarreraId, Ciclo, Nombre, Creditos)
    VALUES          (3, 1, N'Comunicación empresarial', 4);

IF NOT EXISTS (SELECT 1
               FROM   Unidades
               WHERE  CarreraId = 3
                      AND Ciclo = 1
                      AND Nombre = N'Ofimática')
    INSERT  Unidades (CarreraId, Ciclo, Nombre, Creditos)
    VALUES          (3, 1, N'Ofimática', 4);

IF NOT EXISTS (SELECT 1
               FROM   Unidades
               WHERE  CarreraId = 3
                      AND Ciclo = 2
                      AND Nombre = N'Procesos administrativos')
    INSERT  Unidades (CarreraId, Ciclo, Nombre, Creditos)
    VALUES          (3, 2, N'Procesos administrativos', 4);

IF NOT EXISTS (SELECT 1
               FROM   Unidades
               WHERE  CarreraId = 3
                      AND Ciclo = 2
                      AND Nombre = N'Estadística empresarial')
    INSERT  Unidades (CarreraId, Ciclo, Nombre, Creditos)
    VALUES          (3, 2, N'Estadística empresarial', 4);

IF NOT EXISTS (SELECT 1
               FROM   Unidades
               WHERE  CarreraId = 3
                      AND Ciclo = 2
                      AND Nombre = N'Atención al cliente')
    INSERT  Unidades (CarreraId, Ciclo, Nombre, Creditos)
    VALUES          (3, 2, N'Atención al cliente', 4);

IF NOT EXISTS (SELECT 1
               FROM   Unidades
               WHERE  CarreraId = 3
                      AND Ciclo = 3
                      AND Nombre = N'Gestión logística')
    INSERT  Unidades (CarreraId, Ciclo, Nombre, Creditos)
    VALUES          (3, 3, N'Gestión logística', 4);

IF NOT EXISTS (SELECT 1
               FROM   Unidades
               WHERE  CarreraId = 3
                      AND Ciclo = 3
                      AND Nombre = N'Gestión de personas')
    INSERT  Unidades (CarreraId, Ciclo, Nombre, Creditos)
    VALUES          (3, 3, N'Gestión de personas', 4);

IF NOT EXISTS (SELECT 1
               FROM   Unidades
               WHERE  CarreraId = 3
                      AND Ciclo = 3
                      AND Nombre = N'Contabilidad administrativa')
    INSERT  Unidades (CarreraId, Ciclo, Nombre, Creditos)
    VALUES          (3, 3, N'Contabilidad administrativa', 4);

IF NOT EXISTS (SELECT 1
               FROM   Unidades
               WHERE  CarreraId = 3
                      AND Ciclo = 4
                      AND Nombre = N'Planeamiento estratégico')
    INSERT  Unidades (CarreraId, Ciclo, Nombre, Creditos)
    VALUES          (3, 4, N'Planeamiento estratégico', 4);

IF NOT EXISTS (SELECT 1
               FROM   Unidades
               WHERE  CarreraId = 3
                      AND Ciclo = 4
                      AND Nombre = N'Presupuestos empresariales')
    INSERT  Unidades (CarreraId, Ciclo, Nombre, Creditos)
    VALUES          (3, 4, N'Presupuestos empresariales', 4);

IF NOT EXISTS (SELECT 1
               FROM   Unidades
               WHERE  CarreraId = 3
                      AND Ciclo = 4
                      AND Nombre = N'Investigación de mercados')
    INSERT  Unidades (CarreraId, Ciclo, Nombre, Creditos)
    VALUES          (3, 4, N'Investigación de mercados', 4);

IF NOT EXISTS (SELECT 1
               FROM   Unidades
               WHERE  CarreraId = 3
                      AND Ciclo = 5
                      AND Nombre = N'Gestión de calidad')
    INSERT  Unidades (CarreraId, Ciclo, Nombre, Creditos)
    VALUES          (3, 5, N'Gestión de calidad', 4);

IF NOT EXISTS (SELECT 1
               FROM   Unidades
               WHERE  CarreraId = 3
                      AND Ciclo = 5
                      AND Nombre = N'Evaluación de proyectos')
    INSERT  Unidades (CarreraId, Ciclo, Nombre, Creditos)
    VALUES          (3, 5, N'Evaluación de proyectos', 4);

IF NOT EXISTS (SELECT 1
               FROM   Unidades
               WHERE  CarreraId = 3
                      AND Ciclo = 5
                      AND Nombre = N'Negociación')
    INSERT  Unidades (CarreraId, Ciclo, Nombre, Creditos)
    VALUES          (3, 5, N'Negociación', 4);

IF NOT EXISTS (SELECT 1
               FROM   Unidades
               WHERE  CarreraId = 3
                      AND Ciclo = 6
                      AND Nombre = N'Proyecto empresarial')
    INSERT  Unidades (CarreraId, Ciclo, Nombre, Creditos)
    VALUES          (3, 6, N'Proyecto empresarial', 4);

IF NOT EXISTS (SELECT 1
               FROM   Unidades
               WHERE  CarreraId = 3
                      AND Ciclo = 6
                      AND Nombre = N'Innovación empresarial')
    INSERT  Unidades (CarreraId, Ciclo, Nombre, Creditos)
    VALUES          (3, 6, N'Innovación empresarial', 4);

IF NOT EXISTS (SELECT 1
               FROM   Unidades
               WHERE  CarreraId = 3
                      AND Ciclo = 6
                      AND Nombre = N'Ética profesional')
    INSERT  Unidades (CarreraId, Ciclo, Nombre, Creditos)
    VALUES          (3, 6, N'Ética profesional', 4);

IF NOT EXISTS (SELECT 1
               FROM   Unidades
               WHERE  CarreraId = 4
                      AND Ciclo = 1
                      AND Nombre = N'Fundamentos de computación')
    INSERT  Unidades (CarreraId, Ciclo, Nombre, Creditos)
    VALUES          (4, 1, N'Fundamentos de computación', 4);

IF NOT EXISTS (SELECT 1
               FROM   Unidades
               WHERE  CarreraId = 4
                      AND Ciclo = 1
                      AND Nombre = N'Lógica de programación')
    INSERT  Unidades (CarreraId, Ciclo, Nombre, Creditos)
    VALUES          (4, 1, N'Lógica de programación', 4);

IF NOT EXISTS (SELECT 1
               FROM   Unidades
               WHERE  CarreraId = 4
                      AND Ciclo = 1
                      AND Nombre = N'Ofimática aplicada')
    INSERT  Unidades (CarreraId, Ciclo, Nombre, Creditos)
    VALUES          (4, 1, N'Ofimática aplicada', 4);

IF NOT EXISTS (SELECT 1
               FROM   Unidades
               WHERE  CarreraId = 4
                      AND Ciclo = 2
                      AND Nombre = N'Programación estructurada')
    INSERT  Unidades (CarreraId, Ciclo, Nombre, Creditos)
    VALUES          (4, 2, N'Programación estructurada', 4);

IF NOT EXISTS (SELECT 1
               FROM   Unidades
               WHERE  CarreraId = 4
                      AND Ciclo = 2
                      AND Nombre = N'Sistemas operativos')
    INSERT  Unidades (CarreraId, Ciclo, Nombre, Creditos)
    VALUES          (4, 2, N'Sistemas operativos', 4);

IF NOT EXISTS (SELECT 1
               FROM   Unidades
               WHERE  CarreraId = 4
                      AND Ciclo = 2
                      AND Nombre = N'Soporte de equipos')
    INSERT  Unidades (CarreraId, Ciclo, Nombre, Creditos)
    VALUES          (4, 2, N'Soporte de equipos', 4);

IF NOT EXISTS (SELECT 1
               FROM   Unidades
               WHERE  CarreraId = 4
                      AND Ciclo = 3
                      AND Nombre = N'Programación visual')
    INSERT  Unidades (CarreraId, Ciclo, Nombre, Creditos)
    VALUES          (4, 3, N'Programación visual', 4);

IF NOT EXISTS (SELECT 1
               FROM   Unidades
               WHERE  CarreraId = 4
                      AND Ciclo = 3
                      AND Nombre = N'Redes locales')
    INSERT  Unidades (CarreraId, Ciclo, Nombre, Creditos)
    VALUES          (4, 3, N'Redes locales', 4);

IF NOT EXISTS (SELECT 1
               FROM   Unidades
               WHERE  CarreraId = 4
                      AND Ciclo = 3
                      AND Nombre = N'Base de datos relacional')
    INSERT  Unidades (CarreraId, Ciclo, Nombre, Creditos)
    VALUES          (4, 3, N'Base de datos relacional', 4);

IF NOT EXISTS (SELECT 1
               FROM   Unidades
               WHERE  CarreraId = 4
                      AND Ciclo = 4
                      AND Nombre = N'Desarrollo de aplicaciones')
    INSERT  Unidades (CarreraId, Ciclo, Nombre, Creditos)
    VALUES          (4, 4, N'Desarrollo de aplicaciones', 4);

IF NOT EXISTS (SELECT 1
               FROM   Unidades
               WHERE  CarreraId = 4
                      AND Ciclo = 4
                      AND Nombre = N'Administración de redes')
    INSERT  Unidades (CarreraId, Ciclo, Nombre, Creditos)
    VALUES          (4, 4, N'Administración de redes', 4);

IF NOT EXISTS (SELECT 1
               FROM   Unidades
               WHERE  CarreraId = 4
                      AND Ciclo = 4
                      AND Nombre = N'Diseño web')
    INSERT  Unidades (CarreraId, Ciclo, Nombre, Creditos)
    VALUES          (4, 4, N'Diseño web', 4);

IF NOT EXISTS (SELECT 1
               FROM   Unidades
               WHERE  CarreraId = 4
                      AND Ciclo = 5
                      AND Nombre = N'Administración de servidores')
    INSERT  Unidades (CarreraId, Ciclo, Nombre, Creditos)
    VALUES          (4, 5, N'Administración de servidores', 4);

IF NOT EXISTS (SELECT 1
               FROM   Unidades
               WHERE  CarreraId = 4
                      AND Ciclo = 5
                      AND Nombre = N'Desarrollo web empresarial')
    INSERT  Unidades (CarreraId, Ciclo, Nombre, Creditos)
    VALUES          (4, 5, N'Desarrollo web empresarial', 4);

IF NOT EXISTS (SELECT 1
               FROM   Unidades
               WHERE  CarreraId = 4
                      AND Ciclo = 5
                      AND Nombre = N'Seguridad de redes')
    INSERT  Unidades (CarreraId, Ciclo, Nombre, Creditos)
    VALUES          (4, 5, N'Seguridad de redes', 4);

IF NOT EXISTS (SELECT 1
               FROM   Unidades
               WHERE  CarreraId = 4
                      AND Ciclo = 6
                      AND Nombre = N'Proyecto de software')
    INSERT  Unidades (CarreraId, Ciclo, Nombre, Creditos)
    VALUES          (4, 6, N'Proyecto de software', 4);

IF NOT EXISTS (SELECT 1
               FROM   Unidades
               WHERE  CarreraId = 4
                      AND Ciclo = 6
                      AND Nombre = N'Gestión de servicios informáticos')
    INSERT  Unidades (CarreraId, Ciclo, Nombre, Creditos)
    VALUES          (4, 6, N'Gestión de servicios informáticos', 4);

IF NOT EXISTS (SELECT 1
               FROM   Unidades
               WHERE  CarreraId = 4
                      AND Ciclo = 6
                      AND Nombre = N'Pruebas de aplicaciones')
    INSERT  Unidades (CarreraId, Ciclo, Nombre, Creditos)
    VALUES          (4, 6, N'Pruebas de aplicaciones', 4);

INSERT Vacantes (PeriodoId, CarreraId, Ciclo, Turno, Disponibles)
SELECT p.Id,
       c.Id,
       n.Ciclo,
       t.Turno,
       30
FROM   Periodos AS p CROSS JOIN Carreras AS c CROSS JOIN (VALUES (1), (2), (3), (4), (5), (6)) AS n(Ciclo) CROSS JOIN (VALUES (N'Diurno'), (N'Nocturno')) AS t(Turno)
WHERE  p.Activo = 1
       AND (c.AdmiteIngresantes = 1
            OR n.Ciclo >= 5)
       AND NOT EXISTS (SELECT 1
                       FROM   Vacantes AS v
                       WHERE  v.PeriodoId = p.Id
                              AND v.CarreraId = c.Id
                              AND v.Ciclo = n.Ciclo
                              AND v.Turno = t.Turno);


GO
IF XACT_STATE() = 1
   AND @@TRANCOUNT = 1
    BEGIN
        COMMIT TRANSACTION;
        SELECT N'Instalación completada: ArgentinaAcademico' AS Resultado;
    END
ELSE
    BEGIN
        IF @@TRANCOUNT > 0
            ROLLBACK;
        THROW 51000, N'No se completó la instalación. Revisa los mensajes anteriores.', 1;
    END


-- Ejecutar en SSMS. Conserva cuentas, documentos y contraseñas.
USE ArgentinaAcademico;
GO
SET XACT_ABORT ON;
GO
IF OBJECT_ID('dbo.Usuarios','U') IS NULL
    THROW 51000, N'Primero ejecuta Instalar.sql en la instancia que usará Visual Studio.', 1;
GO
IF OBJECT_ID('dbo.Recuperaciones','U') IS NULL
 CREATE TABLE dbo.Recuperaciones (
  Id INT IDENTITY PRIMARY KEY,
  UsuarioId INT NOT NULL REFERENCES dbo.Usuarios(Id),
  TokenHash CHAR(64) NOT NULL UNIQUE,
  Creado DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
  Vence DATETIME2 NOT NULL,
  Usado BIT NOT NULL DEFAULT 0
 );
GO
CREATE OR ALTER PROCEDURE dbo.ClaveActualizar
 @UsuarioId INT, @Anterior NVARCHAR(300), @Nueva NVARCHAR(300)
AS
BEGIN
 SET NOCOUNT ON;
 SET XACT_ABORT ON;
 BEGIN TRANSACTION;
 UPDATE dbo.Usuarios SET Clave=@Nueva, CambiarClave=0, Fallos=0, Bloqueo=NULL
 WHERE Id=@UsuarioId AND Activo=1 AND Clave=@Anterior;
 IF @@ROWCOUNT <> 1
 BEGIN
  ROLLBACK;
  THROW 51000, N'La cuenta cambió. Inicia sesión nuevamente.', 1;
 END;
 INSERT dbo.Auditoria(Actor,Accion,Detalle) VALUES(@UsuarioId,N'Cambio de clave',N'Contraseña actualizada');
 UPDATE dbo.Recuperaciones SET Usado=1 WHERE UsuarioId=@UsuarioId;
 COMMIT;
END;
GO
CREATE OR ALTER PROCEDURE dbo.CorreoCuenta
 @UsuarioId INT, @Correo NVARCHAR(254)=NULL, @Guardar BIT=0
AS
BEGIN
 SET NOCOUNT ON;
 IF NOT EXISTS(SELECT 1 FROM dbo.Usuarios WHERE Id=@UsuarioId AND Activo=1)
  THROW 51000, N'Cuenta no disponible.', 1;
 IF @Guardar=1 UPDATE dbo.Usuarios SET Correo=@Correo WHERE Id=@UsuarioId;
 SELECT Correo, Nombre FROM dbo.Usuarios WHERE Id=@UsuarioId;
END;
GO
CREATE OR ALTER PROCEDURE dbo.RecuperacionCrear
 @Login NVARCHAR(80), @Correo NVARCHAR(254), @TokenHash CHAR(64)
AS
BEGIN
 SET NOCOUNT ON;
 SET XACT_ABORT ON;
 BEGIN TRANSACTION;
 DECLARE @Id INT;
 SELECT @Id=Id FROM dbo.Usuarios WITH(UPDLOCK,HOLDLOCK)
 WHERE Login=@Login AND Correo=@Correo AND Activo=1;
 IF @Id IS NOT NULL AND NOT EXISTS(SELECT 1 FROM dbo.Recuperaciones WHERE UsuarioId=@Id AND Creado>DATEADD(minute,-1,SYSUTCDATETIME()))
 BEGIN
  UPDATE dbo.Recuperaciones SET Usado=1 WHERE UsuarioId=@Id;
  INSERT dbo.Recuperaciones(UsuarioId,TokenHash,Vence) VALUES(@Id,@TokenHash,DATEADD(minute,15,SYSUTCDATETIME()));
  SELECT @Id AS Id;
 END;
 COMMIT;
END;
GO
CREATE OR ALTER PROCEDURE dbo.RecuperacionAplicar
 @TokenHash CHAR(64), @Nueva NVARCHAR(300)
AS
BEGIN
 SET NOCOUNT ON;
 SET XACT_ABORT ON;
 BEGIN TRANSACTION;
 DECLARE @Id INT;
 SELECT @Id=UsuarioId FROM dbo.Recuperaciones WITH(UPDLOCK,HOLDLOCK)
 WHERE TokenHash=@TokenHash AND Usado=0 AND Vence>SYSUTCDATETIME();
 IF @Id IS NULL
 BEGIN
  ROLLBACK;
  THROW 51000, N'Código inválido, utilizado o vencido.', 1;
 END;
 UPDATE dbo.Usuarios SET Clave=@Nueva, CambiarClave=0, Fallos=0, Bloqueo=NULL WHERE Id=@Id AND Activo=1;
 IF @@ROWCOUNT<>1
 BEGIN
  ROLLBACK;
  THROW 51000, N'Cuenta no disponible.', 1;
 END;
 UPDATE dbo.Recuperaciones SET Usado=1 WHERE UsuarioId=@Id;
 INSERT dbo.Auditoria(Actor,Accion,Detalle) VALUES(@Id,N'Recuperación de cuenta',N'Código de un solo uso');
 COMMIT;
END;
GO
