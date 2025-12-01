package com.reservas.notificaciones.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

@Data
@NoArgsConstructor
@AllArgsConstructor
public class EventoUsuario {
    private String evento; // "usuario.registrado"
    private LocalDateTime timestamp;
    private DatosUsuario data;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class DatosUsuario {
        private Long usuarioId;
        private String username;
        private String email;
        private String rol;
    }
}
