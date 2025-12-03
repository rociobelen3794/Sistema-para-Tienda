package modelos;

public class Usuario {
    private int id;
    private String dni; 
    private String username;
    private String password;
    private String rol;
    private double billetera;

    public Usuario(int id, String dni, String username, String password, String rol, double billetera) {
        this.id = id;
        this.dni = dni;
        this.username = username;
        this.password = password;
        this.rol = rol;
        this.billetera = billetera;
    }

    public boolean esEmpleado() {
        return "EMPLEADO".equalsIgnoreCase(this.rol);
    }

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }
    public String getDni() { return dni; }
    public void setDni(String dni) { this.dni = dni; }
    public String getUsername() { return username; }
    public void setUsername(String username) { this.username = username; }
    public String getPassword() { return password; }
    public void setPassword(String password) { this.password = password; }
    public String getRol() { return rol; }
    public void setRol(String rol) { this.rol = rol; }
    public double getBilletera() { return billetera; }
    public void setBilletera(double billetera) { this.billetera = billetera; }

    public String getBilleteraFormateada() {
        return String.format("%,.2f", this.billetera);
    }
}
