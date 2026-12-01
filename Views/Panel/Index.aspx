<%@ Page Language="C#" Inherits="System.Web.Mvc.ViewPage<Argentina.PresentacionWeb.Models.PanelModelo>" %>
<!doctype html>
<html lang="es">
<head><meta charset="utf-8"/><meta name="viewport" content="width=device-width,initial-scale=1"/>
<title>Panel · IESTP Argentina</title><link rel="stylesheet" href="<%: Url.Content("~/estilos.css?v=2") %>"/></head>
<body>
<header><img src="<%: Url.Content("~/escudo.gif?v=2") %>" alt="IESTP Argentina"/>
<div><strong>IESTP Argentina</strong><small>Matrícula y Tesorería</small></div>
<nav><a href="<%: Url.Content("~/Panel") %>">Panel</a><a href="<%: Url.Content("~/Clave.aspx") %>">Contraseña y sesión</a></nav>
<span><%: Model.Nombre %> · <%: Model.Rol %></span></header>
<main>
<h1><%: Model.Titulo %></h1><p class="lead"><%: Model.Descripcion %></p>
<% if (!string.IsNullOrEmpty(Model.Mensaje)) { %><p class="message"><%: Model.Mensaje %></p><% } %>
<div class="metrics">
<% if (Model.Resumen != null) foreach (System.Data.DataRow fila in Model.Resumen.Rows) { %>
<section class="metric"><strong><%: fila["Cantidad"] %></strong><span><%: fila["Estado"] %></span></section>
<% } %>
</div>
<div class="dashboard">
<% foreach (var acceso in Model.Accesos) { %>
<section class="action-card"><h2><%: acceso.Nombre %></h2><p><%: acceso.Descripcion %></p>
<a class="button" href="<%: Url.Content("~/" + acceso.Pagina) %>">Ingresar</a></section>
<% } %>
</div>
</main><footer>IESTP Argentina · Secretaría Académica y Tesorería</footer></body></html>
