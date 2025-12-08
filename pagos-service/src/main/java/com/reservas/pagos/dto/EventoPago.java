package com.reservas.pagos.dto;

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
public class EventoPago {

    private String evento; // "pago.exitoso", "reembolso.procesado"
    private LocalDateTime timestamp;
    private DatosPago data;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    @Builder
    public static class DatosPago {
        private Long pagoId;
        private Long reservaId;
        private BigDecimal monto;
        private String metodoPago;
        private String referenciaPago;
        private String clienteEmail;
        private String clienteNombre;
        private String motivoReembolso;
    }
}
