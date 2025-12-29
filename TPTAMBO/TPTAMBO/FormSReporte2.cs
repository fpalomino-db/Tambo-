using Datos.Clases;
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
    public partial class FormSReporte2 : Form
    {
        private static FormSReporte2 instancia = null;
        private NSucursal nSucursal = new NSucursal();
        public static FormSReporte2 Windows_Unique()
        {
            if (instancia == null)
            {
                instancia = new FormSReporte2();
                return instancia;
            }
            return instancia;
        }
        public FormSReporte2()
        {
            InitializeComponent();
            MostrarSucursalesConMasVentas(nSucursal.ListarSucursalesConMasVentas());
        }
        private void MostrarSucursalesConMasVentas(List<CSucursalVenta> sucursales)
        {
            dgSucursales.DataSource = null;
            if (sucursales.Count == 0)
            {
                return;
            }
            else
            {
                dgSucursales.DataSource = sucursales;
            }
        }
        private void btnSalir_Click(object sender, EventArgs e)
        {
            this.Hide();
        }
    }
}
