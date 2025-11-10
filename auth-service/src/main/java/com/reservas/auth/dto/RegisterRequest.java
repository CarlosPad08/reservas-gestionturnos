package com.reservas.auth.dto;

import com.reservas.auth.model.Rol;
import lombok.Data;

@Data
public class RegisterRequest {
    private String username;
    private String email;
    private String password;
    private Rol rol;
}
