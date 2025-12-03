package modelos;
import java.time.LocalDateTime;

public class Venta {

	private int id;
    private int usuarioId;
    private String detalle;
    private double total;
    private LocalDateTime fecha;

    public Venta(int id, int usuarioId, String detalle, double total, LocalDateTime fecha) {
        this.id = id;
        this.usuarioId = usuarioId;
        this.detalle = detalle;
        this.total = total;
        this.fecha = fecha;
    }

    public int getId() { return id; }
    public int getUsuarioId() { return usuarioId; }
    public String getDetalle() { return detalle; }
    public double getTotal() { return total; }
    public LocalDateTime getFecha() { return fecha; }
	
}
