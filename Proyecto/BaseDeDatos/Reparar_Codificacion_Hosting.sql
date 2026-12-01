-- REPARACIÓN DE CODIFICACIÓN PARA EL HOSTING (MonsterASP).
-- Síntoma: textos con acentos se muestran como "InformaciÃ³n" / "SeÃ±al" (mojibake).
-- Causa: el importador de SQL leyó el archivo UTF-8 como si fuera Latin-1 (CP1252).
-- Qué hace: recorre TODAS las columnas nvarchar/nchar del esquema dbo y reconvierte
--           únicamente las filas que contienen los marcadores del mojibake (Ã, Â, Ä).
-- Es seguro de repetir: una fila ya reparada ya no contiene esos marcadores y no se toca.
-- Ejecutar completo en WebMSSQL (Run T-SQL) o SSMS conectado al hosting.

SET NOCOUNT ON;
SET XACT_ABORT ON;

BEGIN TRANSACTION;

DECLARE @t sysname, @c sysname, @sql nvarchar(max), @filas int, @total int = 0;

DECLARE cur CURSOR LOCAL FAST_FORWARD FOR
    SELECT QUOTENAME(t.name) AS tabla, QUOTENAME(c.name) AS columna
    FROM sys.columns AS c
    JOIN sys.tables AS t ON c.object_id = t.object_id
    JOIN sys.schemas AS s ON t.schema_id = s.schema_id
    WHERE s.name = N'dbo'
      AND t.is_ms_shipped = 0
      AND c.system_type_id IN (231, 239);

OPEN cur;
FETCH NEXT FROM cur INTO @t, @c;
WHILE @@FETCH_STATUS = 0
BEGIN
    -- 1) contar filas afectadas en esta columna
    SET @sql = N'SELECT @f = COUNT(*) FROM dbo.' + @t + N' WHERE ' + @c + N' LIKE N''%[ÃÂÄ]%''';
    EXEC sp_executesql @sql, N'@f int OUTPUT', @f = @filas OUTPUT;

    IF @filas > 0
    BEGIN
        -- 2) reparar: los caracteres mojibake (Ã³, Ã±, Â°, ...) están guardados como
        --    pares Latin-1; se reinterpreta su byte como UTF-8 y se guarda como NVARCHAR real.
        SET @sql = N'UPDATE dbo.' + @t + N'
SET ' + @c + N' = CAST(
        CAST(
            CAST(' + @c + N' AS VARCHAR(4000)) COLLATE Latin1_General_100_CI_AS
        AS VARBINARY(8000))
    AS VARCHAR(4000)) COLLATE Latin1_General_100_CI_AS_SC_UTF8
WHERE ' + @c + N' LIKE N''%[ÃÂÄ]%''';
        EXEC sp_executesql @sql;
        SET @total = @total + @filas;
        PRINT N'Reparado: dbo.' + @t + N'.' + @c + N' → ' + CAST(@filas AS nvarchar(10)) + N' fila(s)';
    END

    FETCH NEXT FROM cur INTO @t, @c;
END
CLOSE cur; DEALLOCATE cur;

COMMIT TRANSACTION;

PRINT N'TOTAL de filas reparadas: ' + CAST(@total AS nvarchar(10));

-- Verificación rápida (debe mostrar los nombres SIN mojibake):
SELECT Id, Nombre FROM dbo.Carreras ORDER BY Id;

-- NOTA (2026-12-02): la conversión vía collation Latin1_General_100_CI_AS_SC_UTF8 de este
-- script NO tuvo efecto en el MSSQL del hosting (los datos siguieron mojibakeados).
-- Reparación efectiva pendiente: cadena de REPLACE byte a byte construida a partir del
-- hex real de los datos (ver diagnóstico con CONVERT(VARCHAR, CAST(col AS VARBINARY), 2)).
