-- VARIANTE PARA HOSTING (MonsterASP.net): igual que Verificar_Flujo.sql sin USE <bd>; el editor ya está conectado a la BD destino.
-- Prueba opcional para SSMS, sobre la base recién instalada y sin expedientes.
-- Ejecuta el recorrido real de procedimientos y revierte los datos de prueba.
-- No es otro parche ni forma parte de la instalación.
GO
SET XACT_ABORT ON;
BEGIN TRY
    IF EXISTS(SELECT 1 FROM Expedientes) OR EXISTS(SELECT 1 FROM Tramites)
        THROW 51000,N'Esta prueba requiere la base de demostración sin solicitudes.',1;
    BEGIN TRANSACTION;
    DECLARE @Alumno int=(SELECT Id FROM Usuarios WHERE Login='alumno');
    DECLARE @Tesoreria int=(SELECT Id FROM Usuarios WHERE Login='tesoreria');
    DECLARE @Secretaria int=(SELECT Id FROM Usuarios WHERE Login='secretaria');
    DECLARE @Soporte int=(SELECT Id FROM Usuarios WHERE Login='soporte');
    DECLARE @Id int,@Fecha date=CONVERT(date,GETDATE()),@Monto decimal(10,2);
    DECLARE @Pdf varbinary(max)=CONVERT(varbinary(max),'%PDF-1.4 archivo de prueba SQL');
    DECLARE @Creado TABLE(Id int);
    INSERT @Creado EXEC Crear @Alumno,N'boleta-prueba.pdf',@Pdf;
    SELECT @Id=Id FROM @Creado;
    SELECT @Monto=Monto FROM Expedientes WHERE Id=@Id;
    EXEC Voucher @Alumno,@Id,N'PRUEBA-00001',@Fecha,@Monto,N'Banco de la Nación',N'voucher-prueba.pdf',@Pdf;
    EXEC ValidarPago @Tesoreria,@Id,1,N'';
    IF NOT EXISTS(SELECT 1 FROM Expedientes WHERE Id=@Id AND PagoValidado=1 AND Estado=N'Matrícula habilitada')
        THROW 51000,N'Falló la habilitación después de validar el pago.',1;
    DECLARE @Unidades dbo.ListaIds;
    INSERT @Unidades SELECT TOP 2 Id FROM Unidades WHERE CarreraId=1 AND Ciclo=1 ORDER BY Id;
    DECLARE @Foto varbinary(max)=0x89504E470D0A1A0A;
    -- Solo prueba SQL: los archivos de prueba no son documentos utilizables.
    EXEC Completar @Alumno,@Id,@Unidades,N'foto-prueba.png',N'image/png',@Foto;
    EXEC Resolver @Secretaria,@Id,'Confirmar',N'';
    IF NOT EXISTS(SELECT 1 FROM Expedientes WHERE Id=@Id AND Estado=N'Matriculado' AND FotoValidada=1)
        THROW 51000,N'Falló la confirmación de matrícula.',1;
    IF NOT EXISTS(SELECT 1 FROM Archivos WHERE ExpedienteId=@Id AND Clase='Foto')
        THROW 51000,N'No se conservó la fotografía.',1;
    IF NOT EXISTS(SELECT 1 FROM Eventos WHERE ExpedienteId=@Id AND Accion=N'Confirmar')
        THROW 51000,N'No se conservó el historial.',1;
    ROLLBACK;
    SELECT N'Flujo SQL correcto: boleta, voucher, validación, selección, fotografía y confirmación. Datos de prueba revertidos.' Resultado;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT>0 ROLLBACK;
    THROW;
END CATCH;
GO
