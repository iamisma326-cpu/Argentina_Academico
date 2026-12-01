<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Login.aspx.cs" Inherits="Argentina.PresentacionWeb.Login" %>
<!doctype html>
<html lang="es">
<head runat="server">
<meta charset="utf-8"/>
<meta name="viewport" content="width=device-width,initial-scale=1"/>
<title>Ingresar · IESTP Argentina</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet" integrity="sha384-QWTKZyjpPEjISv5WaRU9OFeRpok6YctnYmDr5pNlyT2bRjXh0JMhjY6hW+ALEwIH" crossorigin="anonymous"/>
<link href="estilos.css?v=3" rel="stylesheet"/>
</head>
<body class="login-body">
<main class="login-card">
  <div class="login-brand">
    <img src="escudo.png" alt="Escudo del IESTP Argentina"/>
    <h1>Bienvenido</h1>
    <p>Matrícula y Tesorería · IESTP Argentina</p>
  </div>
  <form runat="server">
    <asp:Login ID="Acceso" runat="server" RenderOuterTable="false" OnAuthenticate="Autenticar" OnLoggedIn="Ingresado" DestinationPageUrl="~/Panel" FailureText="Credenciales no válidas o cuenta bloqueada temporalmente.">
      <LayoutTemplate>
        <label for="UserName">Usuario</label>
        <asp:TextBox ID="UserName" runat="server" ClientIDMode="Static" MaxLength="80" autocomplete="username" CssClass="form-control"/>
        <label for="Password">Contraseña</label>
        <asp:TextBox ID="Password" runat="server" ClientIDMode="Static" TextMode="Password" MaxLength="200" autocomplete="current-password" CssClass="form-control"/>
        <p class="login-error" role="alert"><asp:Literal ID="FailureText" runat="server"/></p>
        <asp:Button ID="Entrar" runat="server" CommandName="Login" Text="Ingresar" CssClass="btn-login"/>
      </LayoutTemplate>
    </asp:Login>
    <p class="login-help"><a href="RecuperarPassword.aspx">¿Olvidaste tu contraseña?</a></p>
  </form>
</main>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js" integrity="sha384-YvpcrYf0tY3lHB60NNkmXc5s9fDVZLESaAA55NDzOxhy9GkcIdslK1eN7N6jIeHz" crossorigin="anonymous"></script>
</body>
</html>
