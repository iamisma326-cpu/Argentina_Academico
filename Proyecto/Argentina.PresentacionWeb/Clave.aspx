<%@ Page Language="C#" MasterPageFile="~/Sitio.Master" AutoEventWireup="true" CodeBehind="Clave.aspx.cs" Inherits="Argentina.PresentacionWeb.Clave" %>
<asp:Content ID="Main" ContentPlaceHolderID="Contenido" runat="server">
<h1>Cambia tu contraseña</h1>
<asp:Label ID="Mensaje" runat="server"/>
<section>
<label>Contraseña actual</label>
<asp:TextBox ID="Anterior" runat="server" TextMode="Password"/>
<label>Nueva contraseña</label>
<asp:TextBox ID="NuevaClave" runat="server" TextMode="Password"/>
<label>Repite la nueva contraseña</label>
<asp:TextBox ID="Confirmar" runat="server" TextMode="Password"/>
<p>Usa al menos 12 caracteres, con letras y números. No se exige símbolo. Si no aparece la confirmación de guardado, tu contraseña anterior sigue vigente.</p>
<asp:Button runat="server" Text="Guardar contraseña" OnClick="Guardar"/>
</section>
</asp:Content>
