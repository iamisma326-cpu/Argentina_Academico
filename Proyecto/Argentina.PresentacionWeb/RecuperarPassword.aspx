<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="RecuperarPassword.aspx.cs" Inherits="Argentina.PresentacionWeb.RecuperarPassword" %>
<!doctype html>
<html lang="es">
<head runat="server">
<meta charset="utf-8"/>
<meta name="viewport" content="width=device-width,initial-scale=1"/>
<title>Recuperar acceso</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet" integrity="sha384-QWTKZyjpPEjISv5WaRU9OFeRpok6YctnYmDr5pNlyT2bRjXh0JMhjY6hW+ALEwIH" crossorigin="anonymous"/>
<link href="estilos.css?v=3" rel="stylesheet"/>
</head>
<body>
<main class="login card">
<h1>Recuperar acceso</h1>
<form runat="server">
<asp:Label ID="Mensaje" runat="server" EnableViewState="false" CssClass="message"/>
<label>Usuario</label>
<asp:TextBox ID="Usuario" runat="server" MaxLength="80" CssClass="form-control"/>
<label>Correo registrado</label>
<asp:TextBox ID="Correo" runat="server" MaxLength="254" CssClass="form-control"/>
<asp:Button runat="server" Text="Solicitar código" OnClick="Solicitar" CssClass="btn btn-primary"/>
<h2>Ya tengo mi código</h2>
<label>Código recibido</label>
<asp:TextBox ID="Codigo" runat="server" MaxLength="64" CssClass="form-control"/>
<label>Nueva contraseña</label>
<asp:TextBox ID="Nueva" runat="server" TextMode="Password" MaxLength="100" CssClass="form-control"/>
<label>Repetir contraseña</label>
<asp:TextBox ID="Confirmar" runat="server" TextMode="Password" MaxLength="100" CssClass="form-control"/>
<p class="muted">Al menos 12 caracteres, con letras y números.</p>
<asp:Button runat="server" Text="Guardar contraseña" OnClick="Guardar" CssClass="btn btn-primary"/>
<p><a href="Login.aspx">Volver al inicio de sesión</a></p>
</form>
</main>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js" integrity="sha384-YvpcrYf0tY3lHB60NNkmXc5s9fDVZLESaAA55NDzOxhy9GkcIdslK1eN7N6jIeHz" crossorigin="anonymous"></script>
</body>
</html>
