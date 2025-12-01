package com.reservas.notificaciones.consumer;

import com.reservas.notificaciones.config.RabbitMQConfig;
import com.reservas.notificaciones.dto.EventoUsuario;
import com.reservas.notificaciones.model.TipoNotificacion;
import com.reservas.notificaciones.service.NotificacionService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.amqp.rabbit.annotation.RabbitListener;
import org.springframework.stereotype.Component;

import java.util.HashMap;
import java.util.Map;

@Component
@RequiredArgsConstructor
@Slf4j
public class UsuarioEventConsumer {

    private final NotificacionService notificacionService;

    @RabbitListener(queues = RabbitMQConfig.QUEUE_NOTIFICACIONES_USUARIOS)
    public void handleUsuarioEvent(EventoUsuario evento) {
        log.info("Evento de usuario recibido: {} para {}", 
                evento.getEvento(), evento.getData().getEmail());

        try {
            Map<String, Object> variables = crearVariablesEmail(evento);

            notificacionService.crearYEnviarNotificacion(
                    TipoNotificacion.EMAIL,
                    evento.getData().getEmail(),
                    "¡Bienvenido a Sistema de Reservas!",
                    "bienvenida-usuario",
                    variables,
                    evento.getData().getUsuarioId(),
                    "USUARIO"
            );

        } catch (Exception e) {
            log.error("Error procesando evento de usuario: {}", e.getMessage(), e);
        }
    }

    private Map<String, Object> crearVariablesEmail(EventoUsuario evento) {
        Map<String, Object> variables = new HashMap<>();
        EventoUsuario.DatosUsuario datos = evento.getData();

        variables.put("nombreCompleto", datos.getUsername());
        variables.put("email", datos.getEmail());
        variables.put("rol", datos.getRol());

        return variables;
    }
}
