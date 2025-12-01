package com.reservas.agenda.service;

import com.reservas.agenda.config.RabbitMQConfig;
import com.reservas.agenda.dto.EventoReserva;
import com.reservas.agenda.model.Reserva;
import com.reservas.agenda.model.Servicio;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.amqp.rabbit.core.RabbitTemplate;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;

@Service
@RequiredArgsConstructor
@Slf4j
public class EventPublisher {

    private final RabbitTemplate rabbitTemplate;

    /**
     * Publica evento cuando se crea una reserva
     */
    public void publicarReservaCreada(Reserva reserva, Servicio servicio, String clienteEmail, String clienteNombre) {
        try {
            EventoReserva evento = crearEvento("reserva.creada", reserva, servicio, clienteEmail, clienteNombre, null);
            
            rabbitTemplate.convertAndSend(
                    RabbitMQConfig.EXCHANGE_RESERVAS,
                    RabbitMQConfig.ROUTING_KEY_RESERVA_CREADA,
                    evento
            );
            
            log.info("Evento publicado: reserva.creada - Reserva ID: {}, Email: {}", 
                    reserva.getId(), clienteEmail);
        } catch (Exception e) {
            log.error("Error al publicar evento de reserva creada: {}", e.getMessage(), e);
            // No lanzamos excepción para que no falle la creación de la reserva
        }
    }

    /**
     * Publica evento cuando se modifica una reserva
     */
    public void publicarReservaModificada(Reserva reserva, Servicio servicio, String clienteEmail, String clienteNombre) {
        try {
            EventoReserva evento = crearEvento("reserva.modificada", reserva, servicio, clienteEmail, clienteNombre, null);
            
            rabbitTemplate.convertAndSend(
                    RabbitMQConfig.EXCHANGE_RESERVAS,
                    RabbitMQConfig.ROUTING_KEY_RESERVA_MODIFICADA,
                    evento
            );
            
            log.info("Evento publicado: reserva.modificada - Reserva ID: {}", reserva.getId());
        } catch (Exception e) {
            log.error("Error al publicar evento de reserva modificada: {}", e.getMessage(), e);
        }
    }

    /**
     * Publica evento cuando se cancela una reserva
     */
    public void publicarReservaCancelada(Reserva reserva, Servicio servicio, String clienteEmail, String clienteNombre, String motivo) {
        try {
            EventoReserva evento = crearEvento("reserva.cancelada", reserva, servicio, clienteEmail, clienteNombre, motivo);
            
            rabbitTemplate.convertAndSend(
                    RabbitMQConfig.EXCHANGE_RESERVAS,
                    RabbitMQConfig.ROUTING_KEY_RESERVA_CANCELADA,
                    evento
            );
            
            log.info("Evento publicado: reserva.cancelada - Reserva ID: {}, Motivo: {}", 
                    reserva.getId(), motivo);
        } catch (Exception e) {
            log.error("Error al publicar evento de reserva cancelada: {}", e.getMessage(), e);
        }
    }

    /**
     * Crea el objeto EventoReserva con todos los datos
     */
    private EventoReserva crearEvento(String tipoEvento, Reserva reserva, Servicio servicio, 
                                       String clienteEmail, String clienteNombre, String motivoCancelacion) {
        EventoReserva evento = new EventoReserva();
        evento.setEvento(tipoEvento);
        evento.setTimestamp(LocalDateTime.now());

        EventoReserva.DatosReserva datos = new EventoReserva.DatosReserva();
        datos.setReservaId(reserva.getId());
        datos.setClienteEmail(clienteEmail);
        datos.setClienteNombre(clienteNombre);
        datos.setServicioNombre(servicio.getNombre());
        datos.setFecha(reserva.getFechaHora());
        datos.setDuracion(servicio.getDuracionMinutos());
        datos.setCodigo(reserva.getCodigo());
        datos.setMotivoCancelacion(motivoCancelacion);

        evento.setData(datos);

        return evento;
    }
}
