package com.reservas.agenda.dto;

import lombok.Data;

import java.math.BigDecimal;

@Data
public class ServicioDTO {
    private Long id;
    private String nombre;
    private Integer duracionMinutos;
    private BigDecimal precio;
    private String descripcion;
    private boolean activo = true;
}
