package controladores;

import java.io.IOException;
import java.io.PrintWriter;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import data.RepositorioDatos;
import modelos.ItemCarrito;
import modelos.Producto;
import modelos.Usuario;
import modelos.Venta;

@WebServlet("/tienda")
public class TiendaServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private RepositorioDatos repo = RepositorioDatos.getInstance();

    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession();
        Usuario user = (Usuario) session.getAttribute("userLogueado");
        
     // Se necesita estar loggeado
        if (user == null) { 
            response.sendRedirect("login"); 
            return;
        }

        String accion = request.getParameter("action");
        if (accion == null) accion = "listar";

        switch (accion) {
            case "carrito":
                request.getRequestDispatcher("views/carrito.jsp").forward(request, response);
                break;
                
            case "agregar":
                agregarAlCarrito(request, response);
                break;
                
            case "actualizar": 
                actualizarCantidad(request, response);
                break;
                
            case "eliminar_item":
                eliminarDelCarrito(request, response);
                break;
                
            case "vaciar":
                session.setAttribute("carrito", new ArrayList<ItemCarrito>());
                response.sendRedirect("tienda?action=carrito");
                break;
                
            case "checkout":
                procesarCompra(request, response, user);
                break;
            
            case "descargar_factura": 
                generarFacturaTxt(request, response, user);
                break;

            default: 
                String categoria = request.getParameter("categoria");
                List<Producto> listaProductos;
                
                if (categoria != null && !categoria.isEmpty()) {
                    listaProductos = repo.getProductosPorCategoria(categoria);
                } else {
                    listaProductos = repo.getProductos();
                }

                request.setAttribute("catSeleccionada", categoria);
                request.setAttribute("productos", listaProductos);
                request.getRequestDispatcher("views/catalogo.jsp").forward(request, response);
                break;
        }
    }


    @SuppressWarnings("unchecked")
    private void agregarAlCarrito(HttpServletRequest request, HttpServletResponse response) throws IOException {
        String idStr = request.getParameter("id");
        if(idStr == null) return;
        
        int id = Integer.parseInt(idStr);
        int cantidad = 1; 
        
        HttpSession session = request.getSession();
        List<ItemCarrito> carrito = (List<ItemCarrito>) session.getAttribute("carrito");
        if (carrito == null) carrito = new ArrayList<>();

        Producto p = repo.buscarProducto(id);
        
     // Verifico el stock
        if (p != null && p.getStock() >= cantidad) {
            boolean existe = false;
            for(ItemCarrito item : carrito) {
                if(item.getProducto().getId() == id) {
                    if (item.getCantidad() + 1 <= p.getStock()) {
                        item.setCantidad(item.getCantidad() + 1);
                        existe = true;
                    } 
                    break;
                }
            }
            if(!existe) {
                carrito.add(new ItemCarrito(p, cantidad));
            }
            session.setAttribute("carrito", carrito);
            
            response.sendRedirect("tienda?msg=agregado");
        } else {
            response.sendRedirect("tienda?error=stock_insuficiente");
        }
    }

    @SuppressWarnings("unchecked")
    private void actualizarCantidad(HttpServletRequest request, HttpServletResponse response) throws IOException {
        try {
            int id = Integer.parseInt(request.getParameter("id"));
            int cantidad = Integer.parseInt(request.getParameter("cantidad"));
            
            HttpSession session = request.getSession();
            List<ItemCarrito> carrito = (List<ItemCarrito>) session.getAttribute("carrito");
            
            if (carrito != null) {
                Producto pReal = repo.buscarProducto(id);
                for (ItemCarrito item : carrito) {
                    if (item.getProducto().getId() == id) {
                        if (cantidad > 0 && cantidad <= pReal.getStock()) {
                            item.setCantidad(cantidad);
                        }
                        break;
                    }
                }
            }
        } catch (NumberFormatException e) {
        }
        response.sendRedirect("tienda?action=carrito");
    }

    @SuppressWarnings("unchecked")
    private void eliminarDelCarrito(HttpServletRequest request, HttpServletResponse response) throws IOException {
        try {
            int id = Integer.parseInt(request.getParameter("id"));
            HttpSession session = request.getSession();
            List<ItemCarrito> carrito = (List<ItemCarrito>) session.getAttribute("carrito");
            
            if (carrito != null) {
                carrito.removeIf(item -> item.getProducto().getId() == id);
            }
        } catch (Exception e) {
        	e.printStackTrace();
        }
        response.sendRedirect("tienda?action=carrito");
    }

    @SuppressWarnings("unchecked")
    private void procesarCompra(HttpServletRequest req, HttpServletResponse resp, Usuario user) throws IOException {
        HttpSession session = req.getSession();
        List<ItemCarrito> carrito = (List<ItemCarrito>) session.getAttribute("carrito");
        
        if (carrito == null || carrito.isEmpty()) {
            resp.sendRedirect("tienda");
            return;
        }

        double total = carrito.stream().mapToDouble(ItemCarrito::getSubtotal).sum();
        
     //Verifico el saldo
        if (user.getBilletera() >= total) {
            StringBuilder detalle = new StringBuilder();
            
            for (ItemCarrito item : carrito) {
                Producto pReal = repo.buscarProducto(item.getProducto().getId());
                if(pReal.getStock() < item.getCantidad()) {
                    resp.sendRedirect("tienda?action=carrito&error=stock");
                    return;
                }
            }
            
         //Proceso la venta:
            for (ItemCarrito item : carrito) {
                Producto pReal = repo.buscarProducto(item.getProducto().getId());
                pReal.setStock(pReal.getStock() - item.getCantidad());
                
                String unitarioFmt = String.format("%.2f", item.getProducto().getPrecio());
                String subtotalFmt = String.format("%.2f", item.getSubtotal());

                detalle.append(item.getProducto().getNombre())
                       .append(" (x").append(item.getCantidad()).append(")")
                       .append(" Unit: $").append(unitarioFmt)
                       .append(" - Sub: $").append(subtotalFmt)
                       .append(" | ");
            }
            
            int idVenta = repo.registrarVenta(user, detalle.toString(), total);
            
            session.setAttribute("carrito", new ArrayList<ItemCarrito>());
            
            resp.sendRedirect("perfil?msg=compra_exito&idVenta=" + idVenta);
        } else {
            resp.sendRedirect("tienda?action=carrito&error=saldo_insuficiente");
        }
    }

    private void generarFacturaTxt(HttpServletRequest req, HttpServletResponse resp, Usuario user) throws IOException {
        String idVentaStr = req.getParameter("id");
        if (idVentaStr == null) return;
        
        int idVenta = Integer.parseInt(idVentaStr);
        Venta venta = repo.buscarVenta(idVenta); 
        
        if (venta == null || venta.getUsuarioId() != user.getId()) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "No tienes permiso para ver esta factura.");
            return;
        }

     //Descarga como txt
        resp.setContentType("text/plain");
        resp.setHeader("Content-Disposition", "attachment; filename=\"Factura_DivinaBeauty_" + idVenta + ".txt\"");
        
        try (PrintWriter out = resp.getWriter()) {
            out.println("========================================");
            out.println("           DIVINA BEAUTY - FACTURA      ");
            out.println("========================================");
            out.println("Nro. Venta: " + venta.getId());
            
            if(venta.getFecha() != null) {
                out.println("Fecha: " + venta.getFecha().format(DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm:ss")));
            }
            
            out.println("Cliente: " + user.getUsername());
            out.println("----------------------------------------");
            out.println("DETALLE DE PRODUCTOS:");
            out.println("");
            
            String[] items = venta.getDetalle().split("\\|");
            for (String item : items) {
                if(!item.trim().isEmpty()) {
                    out.println(" * " + item.trim());
                }
            }
            
            out.println("");
            out.println("----------------------------------------");
            out.println("TOTAL PAGADO: $" + String.format("%.2f", venta.getTotal()));
            out.println("========================================");
            out.println("    ¡Gracias por tu compra, reina!      ");
        }
    }
}