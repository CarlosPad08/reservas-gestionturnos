package com.reservas.agenda.model;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "reservas")
@Data
@NoArgsConstructor
@AllArgsConstructor
public class Reserva {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(optional = false)
    @JoinColumn(name = "servicio_id")
    private Servicio servicio;

    @Column(nullable = false, length = 100)
    private String clienteNombre;

    @Column(nullable = false, length = 150)
    private String clienteEmail;

    @Column(nullable = false)
    private LocalDateTime inicio;

    @Column(nullable = false)
    private Integer duracionMinutos;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 20)
    private EstadoReserva estado = EstadoReserva.PENDIENTE;

    @Column(unique = true, length = 20)
    private String codigo;

    @Column(nullable = false)
    private LocalDateTime createdAt = LocalDateTime.now();

    // Método helper para compatibilidad
    public LocalDateTime getFechaHora() {
        return inicio;
    }

    public void setFechaHora(LocalDateTime fechaHora) {
        this.inicio = fechaHora;
    }
}
