<%@ Page Language="C#" MasterPageFile="~/Sitio.Master" AutoEventWireup="true" CodeBehind="Tramites.aspx.cs" Inherits="Argentina.PresentacionWeb.Tramites" %>
<asp:Content ID="Main" ContentPlaceHolderID="Contenido" runat="server">
<h1>Trámites y pagos</h1>
<asp:Label ID="Mensaje" runat="server"/>
<asp:Panel ID="Nuevo" runat="server">
<details>
<summary>Iniciar un nuevo trámite</summary>
<section>
<h2>Nueva solicitud TUPA</h2>
<p>Si necesitas fraccionamiento o media beca, resuélvelo antes de iniciar tu matrícula.</p>
<asp:DropDownList ID="Concepto" runat="server" AutoPostBack="true" OnSelectedIndexChanged="Elegir"/>
<asp:Literal ID="Requisitos" runat="server"/>
<label>Expediente documental · Un PDF con los requisitos, hasta 5 MB</label>
<asp:FileUpload ID="Adjunto" runat="server" accept=".pdf"/>
<asp:CheckBox ID="Declaracion" runat="server" Text="Adjunto los requisitos indicados para este procedimiento"/>
<asp:Button ID="Crear" runat="server" Text="Presentar solicitud" OnClick="Presentar"/>
</section>
</details>
<p>La matrícula y su fotografía se tramitan en <a href="Solicitud.aspx">Nueva matrícula</a>.</p>
</asp:Panel>
<section>
<div class="filters">
<div>
<label>Estado</label>
<asp:DropDownList ID="Estado" runat="server"/>
</div>
<div>
<label>Trámite o solicitante</label>
<asp:TextBox ID="Buscar" runat="server" MaxLength="150"/>
</div>
</div>
<asp:Button runat="server" Text="Filtrar" OnClick="Filtrar"/>
</section>
<section class="grid">
<asp:GridView ID="Grilla" runat="server" AutoGenerateColumns="false" AllowPaging="true" PageSize="12" OnPageIndexChanging="Paginar" EmptyDataText="No hay solicitudes en esta bandeja.">
<Columns>
<asp:BoundField DataField="Id" HeaderText="N.º"/>
<asp:BoundField DataField="Nombre" HeaderText="Solicitante"/>
<asp:BoundField DataField="Concepto" HeaderText="Trámite"/>
<asp:BoundField DataField="Estado" HeaderText="Estado"/>
<asp:BoundField DataField="Entrada" HeaderText="Entrada a cola (Perú)" DataFormatString="{0:dd/MM HH:mm}"/>
<asp:BoundField DataField="Vence" HeaderText="Vencimiento" DataFormatString="{0:dd/MM/yyyy}"/>
<asp:HyperLinkField Text="Abrir" DataNavigateUrlFields="Id" DataNavigateUrlFormatString="Tramite.aspx?id={0}"/>
</Columns>
</asp:GridView>
</section>
</asp:Content>
