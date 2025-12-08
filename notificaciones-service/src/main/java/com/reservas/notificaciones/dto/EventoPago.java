package com.reservas.notificaciones.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Data
@NoArgsConstructor
@AllArgsConstructor
public class EventoPago {
    private String evento; // "pago.exitoso", "reembolso.procesado"
    private LocalDateTime timestamp;
    private DatosPago data;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class DatosPago {
        private Long pagoId;
        private Long reservaId;
        private String clienteEmail;
        private String clienteNombre;
        private BigDecimal monto;
        private String moneda;
        private String metodoPago;
        private String servicioNombre;
        private LocalDateTime fechaReserva;
        private String referenciaPago;
        private String motivoReembolso;
    }
}
