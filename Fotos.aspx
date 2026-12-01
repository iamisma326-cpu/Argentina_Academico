<%@ Page Title="Fotografías para carné" Language="C#" MasterPageFile="~/Sitio.Master" AutoEventWireup="true" CodeBehind="Fotos.aspx.cs" Inherits="Argentina.PresentacionWeb.Fotos" %>
<asp:Content ID="Main" ContentPlaceHolderID="Contenido" runat="server">
<h1>Fotografías para carné</h1>
<asp:Label ID="Mensaje" runat="server" CssClass="message"/>
<section>
<div class="filters">
<div>
<label>Carrera</label>
<asp:DropDownList ID="Carrera" runat="server"/>
</div>
<div>
<label>Turno</label>
<asp:DropDownList ID="Turno" runat="server">
<asp:ListItem Value="">Ambos</asp:ListItem>
<asp:ListItem>Diurno</asp:ListItem>
<asp:ListItem>Nocturno</asp:ListItem>
</asp:DropDownList>
</div>
<div>
<label>Ciclo</label>
<asp:DropDownList ID="Ciclo" runat="server">
<asp:ListItem Value="0">Todos</asp:ListItem>
<asp:ListItem>1</asp:ListItem>
<asp:ListItem>2</asp:ListItem>
<asp:ListItem>3</asp:ListItem>
<asp:ListItem>4</asp:ListItem>
<asp:ListItem>5</asp:ListItem>
<asp:ListItem>6</asp:ListItem>
</asp:DropDownList>
</div>
<div>
<label>Sección</label>
<asp:TextBox ID="Seccion" runat="server" MaxLength="10"/>
</div>
<div>
<label>Año</label>
<asp:TextBox ID="Anio" runat="server" TextMode="Number"/>
</div>
</div>
<asp:Button ID="Filtrar" runat="server" Text="Filtrar" OnClick="Filtrar_Click"/>
</section>
<asp:Button ID="Lote" runat="server" Text="Descargar lote validado" OnClick="Lote_Click"/>
<asp:DataList ID="Galeria" runat="server" RepeatColumns="3" RepeatDirection="Horizontal" CssClass="cards">
<ItemTemplate>
<div class="card">
<img class="foto" alt="Fotografía del expediente" src='Archivo.aspx?id=<%# Eval("ArchivoId") %>'/>
<h2>
<%#: Eval("Nombre") %>
</h2>
<p>
<%#: Eval("Carrera") %>
</p>
<p>Ciclo <%#: Eval("Ciclo") %> · <%#: Eval("Seccion") %> · <%#: Eval("Turno") %>
</p>
<p>
<%#: Eval("Estado") %>
</p>
<a href='Expediente.aspx?id=<%# Eval("Id") %>'>Expediente</a> · <a href='Archivo.aspx?id=<%# Eval("ArchivoId") %>&amp;descargar=1'>Descargar foto</a>
</div>
</ItemTemplate>
</asp:DataList>
</asp:Content>