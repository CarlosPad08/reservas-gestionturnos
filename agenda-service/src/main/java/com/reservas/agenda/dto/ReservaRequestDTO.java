package com.reservas.agenda.dto;

import lombok.Data;

import java.time.LocalDateTime;

@Data
public class ReservaRequestDTO {
    private Long servicioId;
    private String clienteNombre;
    private LocalDateTime inicio;
}
