package data;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Comparator;
import java.util.HashSet;
import java.util.List;
import java.util.Set;
import java.util.stream.Collectors;
import modelos.Producto;
import modelos.Usuario;
import modelos.Venta;

public class RepositorioDatos {

    private static RepositorioDatos instance;
    
    private List<Usuario> usuarios;
    private List<Producto> productos;
    private List<Venta> ventas; 
    private int idProdCounter = 1;
    private int idVentaCounter = 1;
    private int idUserCounter = 6; 
    
    private RepositorioDatos() {
        usuarios = new ArrayList<>();
        productos = new ArrayList<>();
        ventas = new ArrayList<>();
        mockData(); 
    }

    public static synchronized RepositorioDatos getInstance() {
    	// Utilizo Singleton
        if (instance == null) {
            instance = new RepositorioDatos();
        }
        return instance;
    }

    //usuarios
    
    public Usuario buscarUsuarioPorDNI(String dni) {
        return usuarios.stream()
                .filter(u -> u.getDni() != null && u.getDni().equals(dni))
                .findFirst().orElse(null);
    }
    
    public Usuario crearUsuario(String dni, String username, String password) {
        if (usuarios.stream().anyMatch(u -> u.getDni().equals(dni) || u.getUsername().equals(username))) {
            return null;
        }
        
        Usuario nuevo = new Usuario(idUserCounter++, dni, username, password, "CLIENTE", 0.0);
        usuarios.add(nuevo);
        return nuevo;
    }
    
    public Usuario buscarUsuario(String username, String password) {
        return usuarios.stream()
                .filter(u -> u.getUsername().equals(username) && u.getPassword().equals(password))
                .findFirst().orElse(null);
    }
    
    public Usuario buscarUsuarioPorId(int id) {
        return usuarios.stream().filter(u -> u.getId() == id).findFirst().orElse(null);
    }
    
    public List<Usuario> getUsuarios() { return usuarios; }

    public void transferirSaldoPorDNI(int idOrigen, String dniDestino, double monto) throws Exception {
        Usuario origen = buscarUsuarioPorId(idOrigen);
        Usuario destino = buscarUsuarioPorDNI(dniDestino);
        
        if(origen == null) throw new Exception("Usuario origen no encontrado");
        if(destino == null) throw new Exception("Usuario destino con DNI " + dniDestino + " no encontrado.");
        if(origen.getId() == destino.getId()) throw new Exception("No puedes transferir dinero a tu propio DNI.");
        if(origen.getBilletera() < monto) throw new Exception("Saldo insuficiente");
        
        origen.setBilletera(origen.getBilletera() - monto);
        destino.setBilletera(destino.getBilletera() + monto);
    }
    
    public String getUsernamePorId(int id) {
        Usuario u = buscarUsuarioPorId(id);
        return u != null ? u.getUsername() : "Usuario Desconocido (ID " + id + ")";
    }

    //productos

    public List<Producto> getProductos() { return productos; }
    
    public List<Producto> getProductosPorCategoria(String categoria) {
        if(categoria == null || categoria.equals("Todas")) return productos;
        return productos.stream()
                .filter(p -> p.getCategoria().equalsIgnoreCase(categoria))
                .collect(Collectors.toList());
    }
    
    public Producto buscarProducto(int id) {
        return productos.stream().filter(p -> p.getId() == id).findFirst().orElse(null);
    }

    public void guardarProducto(Producto p) {
        if(p.getId() == 0) {
            p.setId(idProdCounter++);
            productos.add(p);
        } else {
            Producto existente = buscarProducto(p.getId());
            if(existente != null) {
                existente.setNombre(p.getNombre());
                existente.setDescripcion(p.getDescripcion());
                existente.setPrecio(p.getPrecio());
                existente.setStock(p.getStock());
                existente.setCategoria(p.getCategoria());
                existente.setImagen(p.getImagen());
            }
        }
    }

    public void eliminarProducto(int id) {
        productos.removeIf(p -> p.getId() == id);
    }
    
    public List<String> getCategoriasDisponibles() {
        Set<String> categorias = new HashSet<>();
        // Categorias de maquillajes
        categorias.add("Labios");
        categorias.add("Ojos");
        categorias.add("Rostro");
        categorias.add("Skincare");
        
        for (Producto p : productos) {
            if (p.getCategoria() != null && !p.getCategoria().isEmpty()) {
                categorias.add(p.getCategoria());
            }
        }
        
        List<String> listaOrdenada = new ArrayList<>(categorias);
        Collections.sort(listaOrdenada);
        return listaOrdenada;
    }

    //ventas

    public int registrarVenta(Usuario usuario, String detalle, double total) {
        int idNuevaVenta = idVentaCounter++;
        Venta nueva = new Venta(idNuevaVenta, usuario.getId(), detalle, total, LocalDateTime.now());
        ventas.add(nueva);
        usuario.setBilletera(usuario.getBilletera() - total);
        return idNuevaVenta;
    }

    public List<Venta> getVentasPorUsuario(int usuarioId) {
        return ventas.stream().filter(v -> v.getUsuarioId() == usuarioId).collect(Collectors.toList());
    }
    
    public Venta buscarVenta(int idVenta) {
        return ventas.stream().filter(v -> v.getId() == idVenta).findFirst().orElse(null);
    }

    public List<Venta> getTodasLasVentas() {
        List<Venta> todas = new ArrayList<>(ventas); 
        Collections.sort(todas, Comparator.comparing(Venta::getFecha).reversed());
        return todas;
    }

    //Datos de prueba
    private void mockData() {
        usuarios.add(new Usuario(1, "11111111", "admin", "admin", "EMPLEADO", 0.0)); 
        usuarios.add(new Usuario(2, "22222222", "cliente", "1234", "CLIENTE", 100000.0)); 
        usuarios.add(new Usuario(3, "33333333", "Sofia", "1234", "CLIENTE", 5000.0));
        usuarios.add(new Usuario(4, "44444444", "Gabino", "1234", "CLIENTE", 25000.0));
        usuarios.add(new Usuario(5, "55555555", "Rocio", "pass", "CLIENTE", 1500.0));
        
        String imgLabios = "https://images-ext-1.discordapp.net/external/C9la8d0qkLyPsLC_XTfOqbgf75fNfcdtnxGaAytJdng/https/m.media-amazon.com/images/I/71ntQy2-mYL._SL1500_.jpg?format=webp&width=856&height=856";
        String imgOjos = "https://images-ext-1.discordapp.net/external/m5dhGn5m-i66Jm6XuvtVV2qrR3d4O1kwblQX47mCYaU/https/http2.mlstatic.com/D_NQ_NP_2X_906669-MLA79912698414_102024-F.webp?format=webp&width=951&height=856";
        String imgRostro = "https://images.unsplash.com/photo-1512496015851-a90fb38ba796?auto=format&fit=crop&w=300&q=80";
        String imgSkin = "https://images-ext-1.discordapp.net/external/oM6zOVsxd988ZDiQQVl8WRBd45rsd2leY-Kv9V2UYGs/%3Fv%3D1698430203/https/wildrisingskincare.com/cdn/shop/articles/multiple-product-flat-lay.jpg?format=webp&width=1284&height=856";
        
        productos.add(new Producto(idProdCounter++, "Labial Matte Ruby", "Larga duración color rojo intenso", 15000, 50, "Labios", imgLabios));
        productos.add(new Producto(idProdCounter++, "Gloss Brillo Divino", "Con ácido hialurónico", 12000, 30, "Labios", imgLabios));
        productos.add(new Producto(idProdCounter++, "Delineador de Labios", "Tono nude natural", 8000, 40, "Labios", imgLabios));
        productos.add(new Producto(idProdCounter++, "Bálsamo Hidratante", "Con manteca de karité", 6000, 100, "Labios", imgLabios));
        productos.add(new Producto(idProdCounter++, "Tintura de Labios", "Efecto natural coreano", 11000, 20, "Labios", imgLabios));
        productos.add(new Producto(idProdCounter++, "Paleta Sombras Gold", "12 tonos dorados y tierras", 35000, 15, "Ojos", imgOjos));
        productos.add(new Producto(idProdCounter++, "Máscara Volumen 4D", "Pestañas postizas effect", 18000, 60, "Ojos", imgOjos));
        productos.add(new Producto(idProdCounter++, "Delineador Líquido", "Waterproof negro intenso", 10000, 45, "Ojos", imgOjos));
        productos.add(new Producto(idProdCounter++, "Lápiz de Cejas", "Punta fina con cepillo", 9500, 30, "Ojos", imgOjos));
        productos.add(new Producto(idProdCounter++, "Glitter en Gel", "Para ojos y rostro", 8500, 25, "Ojos", imgOjos));
        productos.add(new Producto(idProdCounter++, "Base Líquida Satin", "Cobertura media acabado natural", 28000, 20, "Rostro", imgRostro));
        productos.add(new Producto(idProdCounter++, "Corrector Ojeras", "Alta cobertura hidratante", 14000, 35, "Rostro", imgRostro));
        productos.add(new Producto(idProdCounter++, "Polvo Volátil", "Matifica y fija el maquillaje", 19000, 25, "Rostro", imgRostro));
        productos.add(new Producto(idProdCounter++, "Rubor en Barra", "Tono durazno glow", 16500, 18, "Rostro", imgRostro));
        productos.add(new Producto(idProdCounter++, "Tónico Facial Equilibrante", "Con niacinamida y zinc", 17000, 40, "Skincare", imgSkin));
        productos.add(new Producto(idProdCounter++, "Serum Vitamina C", "Antioxidante e iluminador", 22000, 10, "Skincare", imgSkin));
        productos.add(new Producto(idProdCounter++, "Crema Hidratante FPS 30", "Protección diaria y nutrición", 25000, 50, "Skincare", imgSkin));
        productos.add(new Producto(idProdCounter++, "Limpiador en Gel", "Para pieles mixtas a grasas", 13000, 60, "Skincare", imgSkin));
        
        ventas.add(new Venta(idVentaCounter++, 2, "Labial Matte Ruby (x1) Unit: $15000.00 - Sub: $15000.00 |", 15000, LocalDateTime.now().minusDays(1)));
        ventas.add(new Venta(idVentaCounter++, 3, "Paleta Sombras Gold (x1) Unit: $35000.00 - Sub: $35000.00 | Máscara Volumen 4D (x2) Unit: $18000.00 - Sub: $36000.00 |", 71000, LocalDateTime.now().minusHours(5)));
        ventas.add(new Venta(idVentaCounter++, 2, "Base Líquida Satin (x1) Unit: $28000.00 - Sub: $28000.00 |", 28000, LocalDateTime.now().minusHours(1)));
    }
}