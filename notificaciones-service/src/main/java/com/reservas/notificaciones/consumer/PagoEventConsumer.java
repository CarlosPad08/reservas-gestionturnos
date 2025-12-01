package com.reservas.notificaciones.consumer;

import com.reservas.notificaciones.config.RabbitMQConfig;
import com.reservas.notificaciones.dto.EventoPago;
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
public class PagoEventConsumer {

    private final NotificacionService notificacionService;

    @RabbitListener(queues = RabbitMQConfig.QUEUE_NOTIFICACIONES_PAGOS)
    public void handlePagoEvent(EventoPago evento) {
        log.info("Evento de pago recibido: {} para usuario {}", 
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
                    evento.getData().getPagoId(),
                    "PAGO"
            );

        } catch (Exception e) {
            log.error("Error procesando evento de pago: {}", e.getMessage(), e);
        }
    }

    private Map<String, Object> crearVariablesEmail(EventoPago evento) {
        Map<String, Object> variables = new HashMap<>();
        EventoPago.DatosPago datos = evento.getData();

        variables.put("nombreUsuario", datos.getClienteNombre());
        variables.put("monto", String.format("%.2f", datos.getMonto()));
        variables.put("metodoPago", datos.getMetodoPago());
        variables.put("transaccionId", "TXN" + datos.getPagoId());
        variables.put("pagoId", datos.getPagoId());

        return variables;
    }

    private String seleccionarTemplate(String tipoEvento) {
        return switch (tipoEvento) {
            case "pago.exitoso" -> "confirmacion-pago";
            case "reembolso.procesado" -> "confirmacion-reembolso";
            default -> "confirmacion-pago";
        };
    }

    private String crearAsunto(String tipoEvento) {
        return switch (tipoEvento) {
            case "pago.exitoso" -> "Confirmación de Pago";
            case "reembolso.procesado" -> "Reembolso Procesado";
            default -> "Notificación de Pago";
        };
    }
}
