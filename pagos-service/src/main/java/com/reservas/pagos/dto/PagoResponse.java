package com.reservas.pagos.dto;

import com.reservas.pagos.model.Pago.EstadoPago;
import com.reservas.pagos.model.Pago.MetodoPago;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class PagoResponse {

    private Long id;
    private Long reservaId;
    private BigDecimal monto;
    private MetodoPago metodoPago;
    private EstadoPago estado;
    private String referenciaPago;
    private String descripcion;
    private LocalDateTime createdAt;
    private LocalDateTime procesadoAt;
    private String clienteEmail;
    private String clienteNombre;
    private String motivoReembolso;
    private LocalDateTime reembolsadoAt;
}
