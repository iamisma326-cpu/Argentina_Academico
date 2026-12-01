-- =====================================================================
-- ACTUALIZACIÓN A LA VERSIÓN NUEVA - BD del hosting (MonsterASP db84139)
-- =====================================================================
-- Aplica los cambios de la versión nueva que el Instalar.sql idempotente
-- NO aplica sobre una BD ya existente:
--   1) Proc CatalogoConfigurar: FERIADO ahora ACTUALIZA la descripción de un
--      feriado existente (antes solo insertaba si no existía).
--   2) Nombre del periodo activo -> "2026-II · año".
--   3) Nombres completados de las cuentas demo.
--   4) DNI realistas de los 4 alumnos demo.
-- No toca contraseñas, no borra datos. Es seguro de repetir (solo actualiza
-- las filas cuyo valor difiera del nuevo).
-- Ejecutar COMPLETO en WebMSSQL (Run T-SQL) conectado a db84139.
-- =====================================================================

SET NOCOUNT ON;
SET XACT_ABORT ON;

-- ---------------------------------------------------------------------
-- 1) Procedimiento actualizado (lote propio: CREATE PROCEDURE debe ir
--    solo en su batch)
-- ---------------------------------------------------------------------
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
        UPDATE Feriados
        SET    Descripcion = @Texto
        WHERE  Fecha = @Fecha;
        IF @@ROWCOUNT = 0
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

-- ---------------------------------------------------------------------
-- 2) al 4) Datos (en una transacción)
-- ---------------------------------------------------------------------
BEGIN TRANSACTION;

UPDATE Periodos
SET    Nombre = CONCAT(N'2026-II · ', YEAR(GETDATE()))
WHERE  Activo = 1
       AND Nombre <> CONCAT(N'2026-II · ', YEAR(GETDATE()));
PRINT N'Periodo: ' + CAST(@@ROWCOUNT AS nvarchar(10)) + N' fila(s) actualizada(s)';

-- ---------------------------------------------------------------------
-- 3) Nombres completados de las cuentas demo
-- ---------------------------------------------------------------------
UPDATE Usuarios SET Nombre = N'Lucía Patricia Mendoza Rojas'
WHERE  Login = 'tesoreria' AND Nombre <> N'Lucía Patricia Mendoza Rojas';
UPDATE Usuarios SET Nombre = N'Patricia Elena Salazar León'
WHERE  Login = 'secretaria' AND Nombre <> N'Patricia Elena Salazar León';
UPDATE Usuarios SET Nombre = N'Ana Lucía Quispe Flores'
WHERE  Login = 'alumno' AND Nombre <> N'Ana Lucía Quispe Flores';
UPDATE Usuarios SET Nombre = N'Luis Fernando Ramos Castillo'
WHERE  Login = 'regular' AND Nombre <> N'Luis Fernando Ramos Castillo';
UPDATE Usuarios SET Nombre = N'Valeria Alessandra Medina López'
WHERE  Login = 'valeria' AND Nombre <> N'Valeria Alessandra Medina López';
UPDATE Usuarios SET Nombre = N'Diego Alonso Paredes Silva'
WHERE  Login = 'diego' AND Nombre <> N'Diego Alonso Paredes Silva';
PRINT N'Nombres demo: ' + CAST(@@ROWCOUNT AS nvarchar(10)) + N' fila(s) actualizada(s) en el último UPDATE';

-- ---------------------------------------------------------------------
-- 4) DNI realistas de los alumnos demo
-- ---------------------------------------------------------------------
UPDATE Estudiantes SET Dni = '71234567'
WHERE  UsuarioId = (SELECT Id FROM Usuarios WHERE Login = 'alumno') AND Dni <> '71234567';
UPDATE Estudiantes SET Dni = '72345678'
WHERE  UsuarioId = (SELECT Id FROM Usuarios WHERE Login = 'regular') AND Dni <> '72345678';
UPDATE Estudiantes SET Dni = '73456789'
WHERE  UsuarioId = (SELECT Id FROM Usuarios WHERE Login = 'valeria') AND Dni <> '73456789';
UPDATE Estudiantes SET Dni = '74567890'
WHERE  UsuarioId = (SELECT Id FROM Usuarios WHERE Login = 'diego') AND Dni <> '74567890';
PRINT N'DNI demo: ' + CAST(@@ROWCOUNT AS nvarchar(10)) + N' fila(s) actualizada(s) en el último UPDATE';

COMMIT TRANSACTION;

-- ---------------------------------------------------------------------
-- VERIFICACIÓN
-- ---------------------------------------------------------------------
SELECT Login, Nombre FROM dbo.Usuarios
WHERE  Login IN ('tesoreria', 'secretaria', 'alumno', 'regular', 'valeria', 'diego')
ORDER BY Login;

SELECT u.Login, e.Dni
FROM   dbo.Estudiantes e
JOIN   dbo.Usuarios u ON u.Id = e.UsuarioId
WHERE  u.Login IN ('alumno', 'regular', 'valeria', 'diego')
ORDER BY u.Login;

SELECT Id, Nombre, Activo FROM dbo.Periodos;

-- El proc debe existir con la lógica nueva (FERIADO actualiza):
SELECT name, create_date, modify_date
FROM   sys.procedures WHERE name = 'CatalogoConfigurar';
