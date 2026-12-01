<%@ Page Title="Mis expedientes" Language="C#" MasterPageFile="~/Sitio.Master" AutoEventWireup="true" CodeBehind="Inicio.aspx.cs" Inherits="Argentina.PresentacionWeb.Inicio" %>
<asp:Content ID="Main" ContentPlaceHolderID="Contenido" runat="server">
<h1>
<asp:Literal ID="TituloRol" runat="server"/>
</h1>
<div class="hero">
<div>
<strong>
<asp:Literal ID="AccionRol" runat="server"/>
</strong>
<p>Consulta el estado de cada expediente y abre los que requieren atención.</p>
</div>
<span>PERIODO ACADÉMICO</span>
</div>
<asp:Label ID="Mensaje" runat="server" CssClass="message"/>
<asp:Panel ID="FiltrosPersonal" runat="server">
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
<label>Año (vacío: todos)</label>
<asp:TextBox ID="Anio" runat="server" TextMode="Number"/>
</div>
</div>
<div class="filters">
<div>
<label>Estado</label>
<asp:DropDownList ID="EstadoFiltro" runat="server"/>
</div>
<div>
<label>Alumno o DNI</label>
<asp:TextBox ID="Buscar" runat="server" MaxLength="150"/>
</div>
</div>
<asp:Button runat="server" Text="Limpiar filtros" OnClick="Limpiar_Click" CausesValidation="false"/>
<asp:Button ID="Filtrar" runat="server" Text="Filtrar" OnClick="Filtrar_Click"/>
</section>
</asp:Panel>
<p class="muted">Los filtros no cambian el orden de atención. Usa «Limpiar filtros» para consultar la cola completa.</p>
<asp:Label ID="Resumen" runat="server" CssClass="summary"/>
<section class="grid">
<asp:GridView ID="Grilla" runat="server" AutoGenerateColumns="false" AllowPaging="true" PageSize="12" OnPageIndexChanging="Paginar" EmptyDataText="No hay expedientes con estos filtros.">
<Columns>
<asp:BoundField DataField="EntradaCola" HeaderText="Entrada a revisión (Perú)" DataFormatString="{0:dd/MM HH:mm}"/>
<asp:BoundField DataField="Id" HeaderText="Exp."/>
<asp:BoundField DataField="Nombre" HeaderText="Alumno"/>
<asp:BoundField DataField="Carrera" HeaderText="Carrera"/>
<asp:BoundField DataField="Ciclo" HeaderText="Ciclo"/>
<asp:BoundField DataField="Seccion" HeaderText="Sección"/>
<asp:BoundField DataField="Turno" HeaderText="Turno"/>
<asp:BoundField DataField="Estado" HeaderText="Estado"/>
<asp:HyperLinkField Text="Abrir" DataNavigateUrlFields="Id" DataNavigateUrlFormatString="Expediente.aspx?id={0}"/>
</Columns>
</asp:GridView>
</section>
</asp:Content>
