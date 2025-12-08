package com.reservas.pagos.service;

import com.reservas.pagos.config.RabbitMQConfig;
import com.reservas.pagos.dto.EventoPago;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.amqp.rabbit.core.RabbitTemplate;
import org.springframework.stereotype.Service;

@Service
@RequiredArgsConstructor
@Slf4j
public class EventPublisher {

    private final RabbitTemplate rabbitTemplate;

    public void publicarPagoExitoso(EventoPago evento) {
        try {
            rabbitTemplate.convertAndSend(
                    RabbitMQConfig.EXCHANGE_PAGOS,
                    RabbitMQConfig.ROUTING_KEY_PAGO_EXITOSO,
                    evento
            );
            log.info("Evento publicado: pago.exitoso - Pago ID: {}, Email: {}",
                    evento.getData().getPagoId(), evento.getData().getClienteEmail());
        } catch (Exception e) {
            log.error("Error al publicar evento de pago exitoso: {}", e.getMessage(), e);
        }
    }

    public void publicarReembolsoProcesado(EventoPago evento) {
        try {
            rabbitTemplate.convertAndSend(
                    RabbitMQConfig.EXCHANGE_PAGOS,
                    RabbitMQConfig.ROUTING_KEY_REEMBOLSO,
                    evento
            );
            log.info("Evento publicado: reembolso.procesado - Pago ID: {}, Email: {}",
                    evento.getData().getPagoId(), evento.getData().getClienteEmail());
        } catch (Exception e) {
            log.error("Error al publicar evento de reembolso: {}", e.getMessage(), e);
        }
    }
}
