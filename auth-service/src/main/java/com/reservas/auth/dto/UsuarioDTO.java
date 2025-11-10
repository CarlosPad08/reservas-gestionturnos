package com.reservas.auth.dto;

import com.reservas.auth.model.Rol;
import lombok.Data;

import java.time.LocalDateTime;

@Data
public class UsuarioDTO {
    private Long id;
    private String username;
    private String email;
    private Rol rol;
    private LocalDateTime createdAt;
    private boolean activo;
}
