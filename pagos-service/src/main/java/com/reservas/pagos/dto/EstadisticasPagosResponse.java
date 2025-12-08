package com.reservas.pagos.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;

@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class EstadisticasPagosResponse {

    private Long totalPagos;
    private Long pagosExitosos;
    private Long pagosPendientes;
    private Long pagosFallidos;
    private Long pagosReembolsados;
    private BigDecimal totalIngresos;
    private BigDecimal totalReembolsado;
}
