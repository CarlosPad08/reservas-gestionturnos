package com.reservas.agenda.dto;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import lombok.Data;

import java.time.LocalDateTime;

@Data
public class ReservaRequestDTO {
    @NotNull(message = "El ID del servicio es requerido")
    private Long servicioId;
    
    @NotBlank(message = "El nombre del cliente es requerido")
    private String clienteNombre;
    
    @NotBlank(message = "El email del cliente es requerido")
    @Email(message = "El email debe ser válido")
    private String clienteEmail;
    
    @NotNull(message = "La fecha y hora de inicio es requerida")
    private LocalDateTime inicio;
}
