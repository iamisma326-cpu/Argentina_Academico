<%@ Page Language="C#" Inherits="System.Web.Mvc.ViewPage<Argentina.PresentacionWeb.Models.PanelModelo>" %>
<!doctype html>
<html lang="es">
<head>
<meta charset="utf-8"/>
<meta name="viewport" content="width=device-width,initial-scale=1"/>
<title>Panel · IESTP Argentina</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet" integrity="sha384-QWTKZyjpPEjISv5WaRU9OFeRpok6YctnYmDr5pNlyT2bRjXh0JMhjY6hW+ALEwIH" crossorigin="anonymous"/>
<link rel="stylesheet" href="<%: Url.Content("~/estilos.css?v=3") %>"/>
</head>
<body>
<header class="site-header">
  <div class="brand">
    <img src="<%: Url.Content("~/escudo.png") %>" alt="IESTP Argentina" class="logo"/>
    <div class="brand-text">
      <strong>IESTP Argentina</strong>
      <small>Matrícula y Tesorería</small>
    </div>
  </div>
  <nav class="main-nav">
    <a href="<%: Url.Content("~/Panel") %>">Panel</a>
    <a href="<%: Url.Content("~/Clave.aspx") %>">Contraseña</a>
  </nav>
  <div class="user-box">
    <span class="user-name"><%: Model.Nombre %> · <%: Model.Rol %></span>
  </div>
</header>
<main class="site-main">
  <div class="page-hero">
    <div>
      <h1><%: Model.Titulo %></h1>
      <p class="lead"><%: Model.Descripcion %></p>
    </div>
    <span class="chip">Sesión activa</span>
  </div>
  <% if (!string.IsNullOrEmpty(Model.Mensaje)) { %><p class="message"><%: Model.Mensaje %></p><% } %>
  <div class="metrics">
  <% if (Model.Resumen != null) foreach (System.Data.DataRow fila in Model.Resumen.Rows) { %>
    <section class="metric">
      <strong><%: fila["Cantidad"] %></strong>
      <span><%: fila["Estado"] %></span>
    </section>
  <% } %>
  </div>
  <div class="dashboard">
  <% foreach (var acceso in Model.Accesos) { %>
    <section class="action-card">
      <h2><%: acceso.Nombre %></h2>
      <p><%: acceso.Descripcion %></p>
      <a class="button" href="<%: Url.Content("~/" + acceso.Pagina) %>">Ingresar</a>
    </section>
  <% } %>
  </div>
</main>
<footer class="site-footer">
  <span>IESTP Público «Argentina» · Secretaría Académica y Tesorería</span>
</footer>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js" integrity="sha384-YvpcrYf0tY3lHB60NNkmXc5s9fDVZLESaAA55NDzOxhy9GkcIdslK1eN7N6jIeHz" crossorigin="anonymous"></script>
</body>
</html>
