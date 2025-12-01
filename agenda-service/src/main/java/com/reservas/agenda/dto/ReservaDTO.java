package com.reservas.agenda.dto;

import lombok.Data;

import java.time.LocalDateTime;

@Data
public class ReservaDTO {
    private Long id;
    private Long servicioId;
    private String servicioNombre;
    private String clienteNombre;
    private String clienteEmail;
    private String codigo;
    private LocalDateTime inicio;
    private Integer duracionMinutos;
    private String estado;
    private LocalDateTime createdAt;
}
