-- VARIANTE PARA HOSTING (MonsterASP.net): igual que Acceso_Demo_Opcional.sql sin USE <bd>; el editor ya está conectado a la BD destino.
-- OPCIONAL: permitir la demostracion sin cambio obligatorio de clave.
-- Solo cuentas ficticias incluidas. No cambia sus contrasenas ni borra datos.
GO
UPDATE dbo.Usuarios
SET CambiarClave = 0, Fallos = 0, Bloqueo = NULL
WHERE Login IN (N'admin',N'tesoreria',N'secretaria',N'direccion',
 N'administracion',N'soporte',N'alumno',N'regular',N'valeria',
 N'diego',N'camila',N'mateo',N'fernanda',N'gabriel');
GO
