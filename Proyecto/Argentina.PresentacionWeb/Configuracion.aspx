<%@ Page Title="Periodo académico" Language="C#" MasterPageFile="~/Sitio.Master" AutoEventWireup="true" CodeBehind="Configuracion.aspx.cs" Inherits="Argentina.PresentacionWeb.Configuracion" %>
<asp:Content ID="Main" ContentPlaceHolderID="Contenido" runat="server">
<h1>Periodo académico</h1>
<asp:Label ID="Mensaje" runat="server" CssClass="message"/>
<section>
<label>Inicio</label>
<asp:TextBox ID="Inicio" runat="server" TextMode="Date"/>
<label>Cierre</label>
<asp:TextBox ID="Fin" runat="server" TextMode="Date"/>
<label>Tarifa de matrícula (S/)</label>
<asp:TextBox ID="Tarifa" runat="server"/>
<asp:Button ID="Guardar" runat="server" Text="Guardar" OnClick="Guardar_Click"/>
</section>
</asp:Content>