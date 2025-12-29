using Datos;
using Negocio;
using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Data;
using System.Drawing;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Windows.Forms;

namespace TPTAMBO
{
    public partial class FormLBoletas : Form
    {
        private static FormLBoletas instancia = null;
        private NBoleta nBoleta = new NBoleta();
        private NDetalleBoleta nDetalleBoleta = new NDetalleBoleta();
        private NSucursal nSucursal = new NSucursal();
        public static FormLBoletas Windows_Unique()
        {
            if (instancia == null)
            {
                instancia = new FormLBoletas();
                return instancia;
            }
            return instancia;
        }
        public FormLBoletas()
        {
            InitializeComponent();
            MostrarBoletas(nBoleta.ListarTodoFisico());
            MostrarSucursales(nSucursal.ListarTodoLogico());
        }
        private void MostrarSucursales(List<Sucursal> sucursales)
        {
            cbSucursal.DataSource = null;
            if (sucursales.Count == 0)
            {
                return;
            }
            else
            {
                cbSucursal.DataSource = sucursales;
                cbSucursal.ValueMember = "idSucursal";
                cbSucursal.DisplayMember = "Nombre";
            }
        }
        private void MostrarBoletas(List<Boleta> boletas)
        {
            dgBoleta.DataSource = null;
            if (boletas.Count == 0)
            {
                return;
            }
            else
            {
                dgBoleta.DataSource = boletas;
                dgBoleta.Columns["Sucursal"].Visible = false;
                dgBoleta.Columns["DetalleBoleta"].Visible = false;
            }
        }
        private void MostrarDetalleBoleta(List<DetalleBoleta> detalleBoletas)
        {
            dgDetalleBoleta.DataSource = null;
            if (detalleBoletas.Count == 0)
            {
                return;
            }
            else
            {
                dgDetalleBoleta.DataSource = detalleBoletas;
            }
        }
        private void btnRegistrar_Click(object sender, EventArgs e)
        {
            if (dpFechaEmision.Text == "" || cbSucursal.Text == "")
            {
                MessageBox.Show("Ingrese los campos requeridos");
                return;
            }


            int idSucursal = int.Parse(cbSucursal.SelectedValue.ToString());
            int idTrabajadorLogueado = NTrabajador.trabajadorLogueado.idTrabajador;
            if (idTrabajadorLogueado <= 0)
            {
                MessageBox.Show("El usuario logueado no es válido.");
                return;
            }


            Decimal total = 0;
            Boleta boleta = new Boleta();
            boleta.FechaEmision = dpFechaEmision.Value.Date;
            boleta.idSucursal = idSucursal;
            boleta.Eliminado = false;
            boleta.Total = total;
            boleta.UsuarioCreadorId = NTrabajador.trabajadorLogueado.idTrabajador;
            boleta.FechaCreacion = DateTime.Now;
            boleta.idTrabajador = idTrabajadorLogueado;
            boleta.UsuarioModificadorId = NTrabajador.trabajadorLogueado.idTrabajador;
            boleta.FechaModificacion = DateTime.Now;

            int registrado = nBoleta.Registrar(boleta);
            if (registrado == -1)
            {
                MessageBox.Show("Se produjo un error");
                return;
            }

            if (registrado > 0)
            {
                MessageBox.Show("Registrado correctamente");
            }

            MostrarBoletas(nBoleta.ListarTodoFisico());
        }

        private void btnEliminar_Click(object sender, EventArgs e)
        {
            if (dgBoleta.SelectedRows.Count == 0)
            {
                MessageBox.Show("Seleccione una boleta");
                return;
            }
            int boletaId = int.Parse(dgBoleta.SelectedRows[0].Cells[0].Value.ToString());
            String mensaje = nBoleta.EliminarFisico(boletaId);
            MessageBox.Show(mensaje);

            MostrarBoletas(nBoleta.ListarTodoFisico());
        }

        

        private void btnAgregarProducto_Click(object sender, EventArgs e)
        {
            if (dgBoleta.SelectedRows.Count == 0)
            {
                MessageBox.Show("Seleccione una boleta");
                return;
            }
            int boletaId = int.Parse(dgBoleta.SelectedRows[0].Cells[0].Value.ToString());
            int idSucursal = nBoleta.ObtenerBoleta(boletaId).idSucursal;
            FormDetalleBoleta form = new FormDetalleBoleta(boletaId, idSucursal);
            form.MdiParent = this.MdiParent;
            form.Show();        
            this.Hide();
        }


        private void FormLBoletas_Load(object sender, EventArgs e)
        {

        }

        private void btnSalir_Click(object sender, EventArgs e)
        {
            this.Hide();
        }

        private void groupBox2_Enter(object sender, EventArgs e)
        {

        }

        private void dgBoleta_CellClick(object sender, DataGridViewCellEventArgs e)
        {
            if (e.RowIndex >= 0)
            {
                if (dgBoleta.SelectedRows.Count == 0)
                {
                    MessageBox.Show("Seleccione una boleta");
                    return;
                }
                int boletaId = int.Parse(dgBoleta.SelectedRows[0].Cells[0].Value.ToString());
                MostrarDetalleBoleta(nDetalleBoleta.ListarTodoFisico(boletaId));
                Boleta boleta = nBoleta.ObtenerBoleta(boletaId);
                boleta.Total = nDetalleBoleta.CalcularTotal(boleta, boletaId);
                lblTotal.Text = boleta.Total.ToString();
            }
        }
    }
}
