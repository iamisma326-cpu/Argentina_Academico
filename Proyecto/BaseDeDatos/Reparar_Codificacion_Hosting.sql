-- REPARACIÓN DE CODIFICACIÓN v2 PARA EL HOSTING (MonsterASP).
-- Síntoma: los acentos de la BD se muestran como "InformaciA3n"/"InformaciA3A3n" (mojibake).
-- Causa: el importador leyó el archivo UTF-8 como ISO-8859-1, así que cada carácter acentuado
--        quedó guardado como PAR de caracteres: (U+00C3 'A tilde') + (byte bajo de UTF-8).
--        Verificado con el hex real: 'ó' = C3 00 B3 00 ; 'É' = C3 00 89 00.
-- Qué hace: recorre todas las columnas nvarchar/nchar de dbo y deshace el par con REPLACE
--           exacto por cada carácter. Todo en códigos NCHAR(numéricos): el script es ASCII
--           puro y no se corrompe al pegarlo en el editor.
-- Es seguro de repetir: las filas ya reparadas ya no contienen el marcador y no se tocan.

SET NOCOUNT ON;
SET XACT_ABORT ON;

BEGIN TRANSACTION;

DECLARE @t sysname, @c sysname, @sql nvarchar(max), @filas int, @total int = 0;

-- Mapa de reemplazos: (primer char del par, segundo char del par, carácter correcto)
DECLARE @map TABLE (b1 int, b2 int, ok int);
INSERT INTO @map VALUES
    (195, 137, 201),  -- A-tilde + U+0089  -> É
    (195, 147, 211),  -- A-tilde + U+0093  -> Ó
    (195, 161, 225),  -- A-tilde + U+00A1  -> á
    (195, 169, 233),  -- A-tilde + U+00A9  -> é
    (195, 173, 237),  -- A-tilde + U+00AD (soft hyphen, invisible) -> í
    (195, 177, 241),  -- A-tilde + U+00B1  -> ñ
    (195, 179, 243),  -- A-tilde + U+00B3  -> ó
    (195, 186, 250),  -- A-tilde + U+00BA  -> ú
    (195, 129, 193),  -- A-tilde + U+0081  -> Á
    (195, 141, 205),  -- A-tilde + U+008D  -> Í
    (195, 145, 209),  -- A-tilde + U+0091  -> Ñ
    (195, 154, 218),  -- A-tilde + U+009A  -> Ú
    (195, 156, 220),  -- A-tilde + U+009C  -> Ü (por si acaso)
    (195, 188, 252),  -- A-tilde + U+00BC  -> ü (por si acaso)
    (194, 161, 161),  -- Â + ¡ -> ¡
    (194, 170, 170),  -- Â + ª -> ª
    (194, 176, 176),  -- Â + ° -> °
    (194, 186, 186),  -- Â + º -> º
    (194, 187, 187),  -- Â + » -> »
    (194, 191, 191);  -- Â + ¿ -> ¿

DECLARE cur CURSOR LOCAL FAST_FORWARD FOR
    SELECT QUOTENAME(t.name), QUOTENAME(c.name)
    FROM sys.columns AS c
    JOIN sys.tables AS t ON c.object_id = t.object_id
    JOIN sys.schemas AS s ON t.schema_id = s.schema_id
    WHERE s.name = N'dbo'
      AND t.is_ms_shipped = 0
      AND c.system_type_id IN (231, 239); -- nvarchar, nchar

OPEN cur;
FETCH NEXT FROM cur INTO @t, @c;
WHILE @@FETCH_STATUS = 0
BEGIN
    -- ¿Hay filas con el marcador (A-tilde o A-circunflejo) en esta columna?
    SET @sql = N'SELECT @f = COUNT(*) FROM dbo.' + @t + N' WHERE '
             + @c + N' LIKE N''%'' + NCHAR(195) + N''%'' OR '
             + @c + N' LIKE N''%'' + NCHAR(194) + N''%''';
    EXEC sp_executesql @sql, N'@f int OUTPUT', @f = @filas OUTPUT;

    IF @filas > 0
    BEGIN
        -- Construir la cadena de REPLACE anidados a partir del mapa
        DECLARE @expr nvarchar(max) = @c;
        DECLARE @b1 int, @b2 int, @ok int;
        DECLARE m CURSOR LOCAL FAST_FORWARD FOR SELECT b1, b2, ok FROM @map;
        OPEN m;
        FETCH NEXT FROM m INTO @b1, @b2, @ok;
        WHILE @@FETCH_STATUS = 0
        BEGIN
            SET @expr = N'REPLACE(' + @expr + N', NCHAR(' + CAST(@b1 AS nvarchar(10))
                      + N') + NCHAR(' + CAST(@b2 AS nvarchar(10)) + N'), NCHAR('
                      + CAST(@ok AS nvarchar(10)) + N'))';
            FETCH NEXT FROM m INTO @b1, @b2, @ok;
        END
        CLOSE m; DEALLOCATE m;

        SET @sql = N'UPDATE dbo.' + @t + N' SET ' + @c + N' = ' + @expr
                 + N' WHERE ' + @c + N' LIKE N''%'' + NCHAR(195) + N''%'' OR '
                 + @c + N' LIKE N''%'' + NCHAR(194) + N''%''';
        EXEC sp_executesql @sql;
        SET @total = @total + @filas;
        PRINT N'Reparado: dbo.' + @t + N'.' + @c + N' -> ' + CAST(@filas AS nvarchar(10)) + N' fila(s)';
    END

    FETCH NEXT FROM cur INTO @t, @c;
END
CLOSE cur; DEALLOCATE cur;

COMMIT TRANSACTION;

PRINT N'TOTAL de filas reparadas: ' + CAST(@total AS nvarchar(10));

-- VERIFICACIÓN (independiente del visor; usa códigos de carácter, no la decodificación):
-- 1) No debe quedar ninguna fila con el marcador:
SELECT N'Filas con mojibake restantes' AS Chequeo, COUNT(*) AS Valor
FROM dbo.Carreras WHERE Nombre LIKE N'%' + NCHAR(195) + N'%';
-- 2) Debe devolver Largo=37 y 243 (la 'ó'); y 225 (la 'á'):
SELECT Id, Nombre, LEN(Nombre) AS Largo, UNICODE(SUBSTRING(Nombre, 36, 1)) AS CodCar36
FROM dbo.Carreras WHERE Id = 1;
SELECT Nombre, UNICODE(SUBSTRING(Nombre, 6, 1)) AS CodCar6 FROM dbo.Carreras WHERE Id = 3;
