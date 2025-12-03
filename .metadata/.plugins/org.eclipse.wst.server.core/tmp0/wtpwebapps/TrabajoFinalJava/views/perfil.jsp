<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html>
<head>
    <title>Mi Perfil - Divina Beauty</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <style>
        .header-profile { background: #C71585; color: white; padding: 20px; border-radius: 10px; margin-bottom: 20px; }
        .btn-gold { background-color: #DAA520; color: white; border: none; }
        .btn-gold:hover { background-color: #b8860b; color: white; }
    </style>
</head>
<body class="bg-light">
    <div class="container mt-4">
        <a href="tienda" class="text-decoration-none text-muted mb-3 d-inline-block">
            <i class="fas fa-arrow-left"></i> Volver a la Tienda
        </a>
        
        <c:if test="${param.msg == 'carga_exito'}">
            <div class="alert alert-success">¡Saldo cargado correctamente! &#10024;</div>
        </c:if>
        <c:if test="${param.msg == 'transferencia_exito'}">
            <div class="alert alert-success">Transferencia realizada con éxito.</div>
        </c:if>
        <c:if test="${param.msg == 'compra_exito'}">
            <div class="alert alert-success text-center">
                <h4>¡Gracias por tu compra, reina! &#128132;</h4>
                <p>Tu pedido ha sido procesado correctamente.</p>
                <c:if test="${not empty param.idVenta}">
                    <a href="tienda?action=descargar_factura&id=${param.idVenta}" class="btn btn-outline-success mt-2">
                        <i class="fas fa-file-invoice me-2"></i> Descargar Factura (TXT)
                    </a>
                </c:if>
            </div>
        </c:if>
        
        <c:if test="${param.error != null}">
            <div class="alert alert-danger" role="alert">
                <strong>Error de Transacción:</strong> 
                <c:choose>
                    <c:when test="${param.error == 'dni_inexistente'}">
                        Usuario inexistente o datos incorrectos.
                    </c:when>
                    <c:when test="${param.error == 'transferencia_propia'}">
                        No puedes transferir dinero a tu propio DNI.
                    </c:when>
                    <c:when test="${param.error == 'saldo_insuficiente'}">
                        Tu saldo es insuficiente para esta transferencia.
                    </c:when>
                    <c:when test="${param.error == 'monto_obligatorio'}">
                        El monto de la operación es obligatorio.
                    </c:when>
                    <c:when test="${param.error == 'formato_invalido'}">
                        El formato del monto es inválido. Use números.
                    </c:when>
                    <c:when test="${param.error == 'monto_no_positivo'}">
                        El monto debe ser un valor positivo.
                    </c:when>
                    <c:when test="${param.error == 'dni_obligatorio'}">
                        El DNI del destinatario es obligatorio para transferir.
                    </c:when>
                    <c:otherwise>
                        Ocurrió un error general en la operación.
                    </c:otherwise>
                </c:choose>
            </div>
        </c:if>

        <div class="row">
            <div class="col-md-4">
                <div class="card shadow-sm mb-4">
                    <div class="header-profile text-center">
                        <i class="fas fa-wallet fa-2x mb-2"></i>
                        <h4>Mi Billetera</h4>
                        <h2 class="fw-bold">$${userLogueado.billeteraFormateada}</h2> 
                    </div>
                    <div class="card-body">
                        <label class="fw-bold text-muted">Cargar Saldo</label>
                        <form action="perfil" method="post" class="mb-4 mt-2">
                            <input type="hidden" name="accion" value="cargar">
                            <div class="input-group">
                                <span class="input-group-text">$</span>
                                <input type="number" step="0.01" name="monto" class="form-control" placeholder="0.00" required>
								<button class="btn btn-secondary" type="submit">Cargar</button>
                            </div>
                        </form>
                        
                        <hr>
                        
                        <label class="fw-bold text-muted">Transferir Dinero por DNI</label>
                        <form action="perfil" method="post" class="mt-2" id="formTransferir">
                            <input type="hidden" name="accion" value="transferir">
                            
                            <div class="mb-3">
                                <label for="dniDestino" class="form-label small">DNI del Destinatario</label>
                                <input type="text" name="dniDestino" id="dniDestino" class="form-control form-control-sm" placeholder="Ej: 99888777" required>
                                <small id="nombreDestino" class="text-info fst-italic d-block mt-1"></small>
                            </div>
                            
                            <div class="mb-3">
                                <label for="montoTransferir" class="form-label small">Monto a Transferir</label>
                                <div class="input-group">
                                    <span class="input-group-text">$</span>
                                    <input type="number" step="0.01" name="monto" id="montoTransferir" class="form-control form-control-sm" placeholder="Monto" required>
                                </div>
                            </div>
                            
                            <button class="btn btn-gold w-100" type="submit" id="btnTransferir" disabled>
                                Enviar Dinero <i class="fas fa-paper-plane ms-1"></i>
                            </button>
                        </form>
                    </div>
                </div>
            </div>

            <div class="col-md-8">
                <div class="card shadow-sm border-0">
                    <div class="card-header bg-white border-bottom-0 pt-4">
                        <h4 class="text-secondary"><i class="fas fa-history me-2"></i>Historial de Compras</h4>
                    </div>
                    <div class="card-body">
                        <table class="table table-hover align-middle">
                            <thead class="table-light">
                                <tr>
                                    <th>Fecha</th>
                                    <th>Productos</th>
                                    <th>Total</th>
                                    <th>Factura</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach items="${historial}" var="v">
                                    <tr>
                                        <td class="small text-muted">${v.fecha.toLocalDate()}</td>
                                        <td class="small">${v.detalle}</td>
                                        <td class="text-danger fw-bold">-$<fmt:formatNumber value="${v.total}" pattern="#,##0.00"/></td>
                                        <td>
                                            <a href="tienda?action=descargar_factura&id=${v.id}" class="btn btn-sm btn-link text-success" title="Descargar Factura">
                                                <i class="fas fa-file-download"></i>
                                            </a>
                                        </td>
                                    </tr>
                                </c:forEach>
                            </tbody>
                        </table>
                        <c:if test="${empty historial}">
                            <div class="text-center py-5 text-muted">
                                <i class="fas fa-shopping-basket fa-3x mb-3 text-light"></i>
                                <p>Aún no realizaste ninguna compra, volvé luego!</p>
                            </div>
                        </c:if>
                    </div>
                </div>
            </div>
        </div>
    </div>
    
<script>
const dniInput = document.getElementById("dniDestino");
const nombreDestino = document.getElementById("nombreDestino");
const btnTransferir = document.getElementById("btnTransferir");

btnTransferir.disabled = true;
let timeoutId = null;

dniInput.addEventListener("input", function () {
    const dni = dniInput.value.trim();

    nombreDestino.textContent = "";
    nombreDestino.className = "text-info fst-italic d-block mt-1";
    btnTransferir.disabled = true;

    if (dni.length < 7) return;

    clearTimeout(timeoutId);
    timeoutId = setTimeout(() => {
        buscarDni(dni);
    }, 400);
});

function buscarDni(dni) {
    nombreDestino.textContent = "Buscando destinatario...";
    nombreDestino.className = "text-warning fst-italic d-block mt-1";

    fetch("perfil?action=buscarDNI&dni=" + encodeURIComponent(dni))
        .then(res => res.json())
        .then(data => {
            if (data.error) {
                nombreDestino.textContent = data.message;
                nombreDestino.className = "text-danger fst-italic d-block mt-1";
                btnTransferir.disabled = true;
            } else if (data.username) {
                nombreDestino.textContent = "Destinatario: " + data.username;
                nombreDestino.className = "text-success fst-italic d-block mt-1";
                btnTransferir.disabled = false;
            }
        })
        .catch(() => {
            nombreDestino.textContent = "Error al buscar DNI";
            nombreDestino.className = "text-danger fst-italic d-block mt-1";
            btnTransferir.disabled = true;
        });
}
</script>

</body>
</html>
