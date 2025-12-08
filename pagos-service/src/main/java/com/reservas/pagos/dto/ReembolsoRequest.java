package com.reservas.pagos.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class ReembolsoRequest {

    @NotNull(message = "El ID del pago es obligatorio")
    @Positive(message = "El ID del pago debe ser positivo")
    private Long pagoId;

    @NotBlank(message = "El motivo del reembolso es obligatorio")
    private String motivo;
}
