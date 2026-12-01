<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Login.aspx.cs" Inherits="Argentina.PresentacionWeb.Login" %>
<!doctype html><html lang="es"><head runat="server"><meta charset="utf-8"/><meta name="viewport" content="width=device-width,initial-scale=1"/><title>Ingresar · IESTP Argentina</title><link href="estilos.css" rel="stylesheet"/></head>
<body><main class="login card"><img src="escudo.gif" alt="IESTP Argentina"/><h1>Bienvenido</h1><p>Matrícula y Tesorería</p><form runat="server">
<asp:Login ID="Acceso" runat="server" RenderOuterTable="false" OnAuthenticate="Autenticar" OnLoggedIn="Ingresado" DestinationPageUrl="~/Panel" FailureText="Credenciales no válidas o cuenta bloqueada temporalmente.">
<LayoutTemplate>
<label for="UserName">Usuario</label><asp:TextBox ID="UserName" runat="server" ClientIDMode="Static" MaxLength="80" autocomplete="username"/>
<label for="Password">Contraseña</label><asp:TextBox ID="Password" runat="server" ClientIDMode="Static" TextMode="Password" MaxLength="200" autocomplete="current-password"/>
<p role="alert"><asp:Literal ID="FailureText" runat="server"/></p>
<asp:Button ID="Entrar" runat="server" CommandName="Login" Text="Ingresar"/>
</LayoutTemplate></asp:Login>
<p><a href="RecuperarPassword.aspx">¿Olvidaste tu contraseña?</a></p>
</form></main></body></html>