package com.reservas.notificaciones.model;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

@Entity
@Table(name = "notificaciones")
@Data
@NoArgsConstructor
@AllArgsConstructor
public class Notificacion {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false)
    @Enumerated(EnumType.STRING)
    private TipoNotificacion tipo;

    @Column(nullable = false)
    private String destinatario; // email o teléfono

    @Column(nullable = false, length = 200)
    private String asunto;

    @Column(columnDefinition = "TEXT")
    private String contenido;

    @Column(nullable = false)
    @Enumerated(EnumType.STRING)
    private EstadoNotificacion estado;

    private String errorMensaje;

    private Integer intentos = 0;

    // Referencia al objeto relacionado
    private Long referenciaId;
    
    @Column(length = 50)
    private String referenciaTipo; // "RESERVA", "PAGO", "USUARIO"

    @Column(nullable = false, updatable = false)
    private LocalDateTime createdAt = LocalDateTime.now();

    private LocalDateTime enviadoAt;
}
