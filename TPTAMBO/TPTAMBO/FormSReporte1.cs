using Datos.Clases;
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
    public partial class FormSReporte1 : Form
    {
        private static FormSReporte1 instancia = null;
        private NProducto nProducto = new NProducto();
        private NSucursal nSucursal = new NSucursal();
        public static FormSReporte1 Windows_Unique()
        {
            if (instancia == null)
            {
                instancia = new FormSReporte1();
                return instancia;
            }
            return instancia;
        }
        public FormSReporte1()
        {
            InitializeComponent();
            MostrarSucursales(nSucursal.ListarTodoLogico());
        }
        private void MostrarProductoVendidos(List<CProductoVendido> cProductoVendidos)
        {
            dgProductos.DataSource = null;
            if (cProductoVendidos.Count == 0)
            {
                return;
            }
            else
            {
                dgProductos.DataSource = cProductoVendidos;
            }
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

        private void btnSalir_Click(object sender, EventArgs e)
        {
            this.Hide();
        }

        private void btnListar_Click(object sender, EventArgs e)
        {
            if (cbSucursal.Text == "")
            {
                MessageBox.Show("Ingrese los campos requeridos");
                return;
            }
            int idSucursal = int.Parse(cbSucursal.SelectedValue.ToString());
            MostrarProductoVendidos(nProducto.ListarProductoMasVendidos(idSucursal));
        }
    }
}
