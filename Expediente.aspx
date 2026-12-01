<%@ Page Title="Expediente" Language="C#" MasterPageFile="~/Sitio.Master" AutoEventWireup="true" CodeBehind="Expediente.aspx.cs" Inherits="Argentina.PresentacionWeb.Expediente" %>
<asp:Content ID="Main" ContentPlaceHolderID="Contenido" runat="server">
<h1>Expediente</h1>
<asp:Label ID="Mensaje" runat="server" CssClass="message"/>
<asp:Panel ID="Ficha" runat="server">
<section>
<asp:Literal ID="Cabecera" runat="server"/>
<asp:Repeater ID="Documentos" runat="server">
<ItemTemplate>
<p>
<a target="_blank" href='Archivo.aspx?id=<%# Eval("Id") %>'>
<%#: Eval("Clase") %> · <%#: Eval("Nombre") %>
</a>
</p>
</ItemTemplate>
</asp:Repeater>
<asp:Literal ID="VistaFoto" runat="server"/>
<asp:GridView ID="Seleccion" runat="server" AutoGenerateColumns="false" EmptyDataText="">
<Columns>
<asp:BoundField DataField="Nombre" HeaderText="Unidad didáctica"/>
<asp:BoundField DataField="Creditos" HeaderText="Créditos"/>
</Columns>
</asp:GridView>
</section>
<asp:Panel ID="PagoForm" runat="server">
<section>
<h2>Adjuntar voucher</h2>
<label>Número de operación</label>
<asp:TextBox ID="Operacion" runat="server" MaxLength="40"/>
<label>Fecha del depósito</label>
<asp:TextBox ID="FechaDeposito" runat="server" TextMode="Date"/>
<label>Importe (S/)</label>
<asp:TextBox ID="Monto" runat="server"/>
<label>Canal</label>
<asp:DropDownList ID="Canal" runat="server">
<asp:ListItem>Banco de la Nación</asp:ListItem>
<asp:ListItem>Agente MultiRed</asp:ListItem>
</asp:DropDownList>
<label>Voucher PDF · hasta 5 MB</label>
<asp:FileUpload ID="VoucherPdf" runat="server" accept=".pdf"/>
<asp:Button ID="EnviarVoucher" runat="server" Text="Enviar voucher" OnClick="Voucher_Click"/>
</section>
</asp:Panel>
<asp:Panel ID="TesForm" runat="server">
<section>
<h2>Revisión de Tesorería</h2>
<asp:Literal ID="Visores" runat="server"/>
<p>
<asp:CheckBox ID="Cotejo" runat="server" Text="Cotejé operación, fecha, importe y cuenta con el registro bancario."/>
</p>
<p>
<asp:CheckBox ID="BoletaRevisada" runat="server" Text="Revisé la boleta y corresponde al alumno."/>
</p>
<label>Motivo de observación</label>
<asp:TextBox ID="MotivoPago" runat="server" TextMode="MultiLine" MaxLength="1000"/>
<asp:Button ID="Validar" runat="server" Text="Validar pago" CommandArgument="1" OnClick="Validar_Click"/>
<asp:Button ID="ObservarPago" runat="server" Text="Observar" CommandArgument="0" OnClick="Validar_Click"/>
</section>
</asp:Panel>
<asp:Panel ID="MatForm" runat="server">
<section>
<h2>Completar matrícula</h2>
<p>Selecciona hasta 24 créditos.</p>
<asp:CheckBoxList ID="Unidades" runat="server"/>
<label>Fotografía para carné · JPG/PNG hasta 2 MB</label>
<asp:FileUpload ID="Foto" runat="server" accept=".jpg,.jpeg,.png"/>
<p>Rostro de frente, imagen nítida y fondo uniforme.</p>
<asp:Button ID="EnviarMatricula" runat="server" Text="Enviar matrícula y foto" OnClick="Matricula_Click"/>
</section>
</asp:Panel>
<asp:Panel ID="SecForm" runat="server">
<section>
<h2>Revisión de Secretaría</h2>
<p>
<asp:CheckBox ID="DocumentosOk" runat="server" Text="Documentos conformes."/>
</p>
<p>
<asp:CheckBox ID="FotoOk" runat="server" Text="Fotografía conforme."/>
</p>
<p>
<asp:CheckBox ID="AcademicoOk" runat="server" Text="Requisitos académicos e historial verificados."/>
</p>
<label>Motivo de observación o rechazo</label>
<asp:TextBox ID="MotivoAcademico" runat="server" TextMode="MultiLine" MaxLength="1000"/>
<asp:Button ID="Confirmar" runat="server" Text="Confirmar matrícula" CommandArgument="Confirmar" OnClick="Resolver_Click"/>
<asp:Button ID="Observar" runat="server" Text="Observar" CommandArgument="Observar" OnClick="Resolver_Click"/>
<asp:Button ID="Rechazar" runat="server" Text="Rechazar" CommandArgument="Rechazar" OnClick="Resolver_Click"/>
</section>
</asp:Panel>
<asp:Panel ID="CorregirForm" runat="server">
<section>
<h2>Corregir documento</h2>
<label>Documento observado</label>
<asp:DropDownList ID="ClaseCorreccion" runat="server">
<asp:ListItem Value="Boleta">Boleta / documento académico</asp:ListItem>
<asp:ListItem Value="Foto">Fotografía</asp:ListItem>
</asp:DropDownList>
<asp:FileUpload ID="Correccion" runat="server"/>
<p>Guarda los documentos solicitados. Después, reenvía el voucher a Tesorería o envía las correcciones a Secretaría.</p>
<asp:Button ID="Corregir" runat="server" Text="Guardar documento corregido" OnClick="Corregir_Click"/>
<asp:Button ID="Reenviar" runat="server" Text="Enviar correcciones a Secretaría" OnClick="Reenviar_Click"/>
</section>
</asp:Panel>
<asp:Panel ID="Cierre" runat="server">
<section>
<h2>Matrícula confirmada</h2>
<asp:HyperLink ID="Cargo" runat="server" Text="Descargar cargo PDF" CssClass="button"/>
<asp:Panel ID="ReferenciaForm" runat="server">
<label>Referencia de REGISTRA realizada externamente</label>
<asp:TextBox ID="Referencia" runat="server" MaxLength="150"/>
<asp:Button ID="GuardarReferencia" runat="server" Text="Guardar referencia" OnClick="Referencia_Click"/>
</asp:Panel>
</section>
</asp:Panel>
<section>
<h2>Historial</h2>
<ul class="timeline">
<asp:Repeater ID="Historial" runat="server">
<ItemTemplate>
<li>
<strong>
<%#: Eval("Accion") %>
</strong>
<small>
<%#: Eval("Fecha","{0:dd/MM/yyyy HH:mm}") %> UTC · <%#: Eval("Responsable") %>
</small>
<span>
<%#: Eval("Detalle") %>
</span>
</li>
</ItemTemplate>
</asp:Repeater>
</ul>
</section>
</asp:Panel>
</asp:Content>