package com.reservas.notificaciones.consumer;

import com.reservas.notificaciones.config.RabbitMQConfig;
import com.reservas.notificaciones.dto.EventoReserva;
import com.reservas.notificaciones.model.TipoNotificacion;
import com.reservas.notificaciones.service.NotificacionService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.amqp.rabbit.annotation.RabbitListener;
import org.springframework.stereotype.Component;

import java.time.format.DateTimeFormatter;
import java.util.HashMap;
import java.util.Map;

@Component
@RequiredArgsConstructor
@Slf4j
public class ReservaEventConsumer {

    private final NotificacionService notificacionService;

    @RabbitListener(queues = RabbitMQConfig.QUEUE_NOTIFICACIONES_RESERVAS)
    public void handleReservaEvent(EventoReserva evento) {
        log.info("Evento de reserva recibido: {} para usuario {}", 
                evento.getEvento(), evento.getData().getClienteEmail());

        try {
            Map<String, Object> variables = crearVariablesEmail(evento);
            String template = seleccionarTemplate(evento.getEvento());
            String asunto = crearAsunto(evento.getEvento());

            notificacionService.crearYEnviarNotificacion(
                    TipoNotificacion.EMAIL,
                    evento.getData().getClienteEmail(),
                    asunto,
                    template,
                    variables,
                    evento.getData().getReservaId(),
                    "RESERVA"
            );

        } catch (Exception e) {
            log.error("Error procesando evento de reserva: {}", e.getMessage(), e);
            // No relanzamos la excepción para que RabbitMQ no reintente indefinidamente
        }
    }

    private Map<String, Object> crearVariablesEmail(EventoReserva evento) {
        Map<String, Object> variables = new HashMap<>();
        EventoReserva.DatosReserva datos = evento.getData();

        variables.put("nombreUsuario", datos.getClienteNombre());
        variables.put("nombreServicio", datos.getServicioNombre());
        variables.put("fechaHora", datos.getFecha().format(DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm")));
        variables.put("duracionMinutos", datos.getDuracion());
        variables.put("precio", "0.00");
        variables.put("reservaId", datos.getReservaId());

        return variables;
    }

    private String seleccionarTemplate(String tipoEvento) {
        return switch (tipoEvento) {
            case "reserva.creada" -> "confirmacion-reserva";
            case "reserva.modificada" -> "modificacion-reserva";
            case "reserva.cancelada" -> "cancelacion-reserva";
            default -> "confirmacion-reserva";
        };
    }

    private String crearAsunto(String tipoEvento) {
        return switch (tipoEvento) {
            case "reserva.creada" -> "Confirmación de Reserva";
            case "reserva.modificada" -> "Tu Reserva ha sido Modificada";
            case "reserva.cancelada" -> "Reserva Cancelada";
            default -> "Notificación de Reserva";
        };
    }
}
