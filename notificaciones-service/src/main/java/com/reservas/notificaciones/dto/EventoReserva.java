package com.reservas.notificaciones.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

@Data
@NoArgsConstructor
@AllArgsConstructor
public class EventoReserva {
    private String evento; // "reserva.creada", "reserva.modificada", "reserva.cancelada"
    private LocalDateTime timestamp;
    private DatosReserva data;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class DatosReserva {
        private Long reservaId;
        private String clienteEmail;
        private String clienteNombre;
        private String servicioNombre;
        private LocalDateTime fecha;
        private Integer duracion;
        private String codigo;
        private String motivoCancelacion;
    }
}
