package com.reservas.notificaciones.config;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.datatype.jsr310.JavaTimeModule;
import org.springframework.amqp.core.*;
import org.springframework.amqp.rabbit.config.SimpleRabbitListenerContainerFactory;
import org.springframework.amqp.rabbit.connection.ConnectionFactory;
import org.springframework.amqp.support.converter.Jackson2JsonMessageConverter;
import org.springframework.amqp.support.converter.MessageConverter;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

@Configuration
public class RabbitMQConfig {

    public static final String EXCHANGE_RESERVAS = "reservas.events";
    public static final String EXCHANGE_PAGOS = "pagos.events";
    public static final String EXCHANGE_USUARIOS = "usuarios.events";
    
    public static final String QUEUE_NOTIFICACIONES_RESERVAS = "notificaciones.reservas";
    public static final String QUEUE_NOTIFICACIONES_PAGOS = "notificaciones.pagos";
    public static final String QUEUE_NOTIFICACIONES_USUARIOS = "notificaciones.usuarios";
    
    public static final String ROUTING_KEY_RESERVA_CREADA = "reserva.creada";
    public static final String ROUTING_KEY_RESERVA_MODIFICADA = "reserva.modificada";
    public static final String ROUTING_KEY_RESERVA_CANCELADA = "reserva.cancelada";
    public static final String ROUTING_KEY_PAGO_EXITOSO = "pago.exitoso";
    public static final String ROUTING_KEY_REEMBOLSO = "reembolso.procesado";
    public static final String ROUTING_KEY_USUARIO_REGISTRADO = "usuario.registrado";

    // Exchanges
    @Bean
    public TopicExchange reservasExchange() {
        return new TopicExchange(EXCHANGE_RESERVAS);
    }

    @Bean
    public TopicExchange pagosExchange() {
        return new TopicExchange(EXCHANGE_PAGOS);
    }

    @Bean
    public TopicExchange usuariosExchange() {
        return new TopicExchange(EXCHANGE_USUARIOS);
    }

    // Queues
    @Bean
    public Queue notificacionesReservasQueue() {
        return QueueBuilder.durable(QUEUE_NOTIFICACIONES_RESERVAS)
                .withArgument("x-dead-letter-exchange", "dlx.notificaciones")
                .build();
    }

    @Bean
    public Queue notificacionesPagosQueue() {
        return QueueBuilder.durable(QUEUE_NOTIFICACIONES_PAGOS)
                .withArgument("x-dead-letter-exchange", "dlx.notificaciones")
                .build();
    }

    @Bean
    public Queue notificacionesUsuariosQueue() {
        return QueueBuilder.durable(QUEUE_NOTIFICACIONES_USUARIOS)
                .withArgument("x-dead-letter-exchange", "dlx.notificaciones")
                .build();
    }

    // Bindings
    @Bean
    public Binding bindingReservaCreada() {
        return BindingBuilder.bind(notificacionesReservasQueue())
                .to(reservasExchange())
                .with(ROUTING_KEY_RESERVA_CREADA);
    }

    @Bean
    public Binding bindingReservaModificada() {
        return BindingBuilder.bind(notificacionesReservasQueue())
                .to(reservasExchange())
                .with(ROUTING_KEY_RESERVA_MODIFICADA);
    }

    @Bean
    public Binding bindingReservaCancelada() {
        return BindingBuilder.bind(notificacionesReservasQueue())
                .to(reservasExchange())
                .with(ROUTING_KEY_RESERVA_CANCELADA);
    }

    @Bean
    public Binding bindingPagoExitoso() {
        return BindingBuilder.bind(notificacionesPagosQueue())
                .to(pagosExchange())
                .with(ROUTING_KEY_PAGO_EXITOSO);
    }

    @Bean
    public Binding bindingReembolso() {
        return BindingBuilder.bind(notificacionesPagosQueue())
                .to(pagosExchange())
                .with(ROUTING_KEY_REEMBOLSO);
    }

    @Bean
    public Binding bindingUsuarioRegistrado() {
        return BindingBuilder.bind(notificacionesUsuariosQueue())
                .to(usuariosExchange())
                .with(ROUTING_KEY_USUARIO_REGISTRADO);
    }

    // Message Converter
    @Bean
    public MessageConverter jsonMessageConverter() {
        ObjectMapper objectMapper = new ObjectMapper();
        objectMapper.registerModule(new JavaTimeModule());
        return new Jackson2JsonMessageConverter(objectMapper);
    }

    @Bean
    public SimpleRabbitListenerContainerFactory rabbitListenerContainerFactory(ConnectionFactory connectionFactory) {
        SimpleRabbitListenerContainerFactory factory = new SimpleRabbitListenerContainerFactory();
        factory.setConnectionFactory(connectionFactory);
        factory.setMessageConverter(jsonMessageConverter());
        factory.setConcurrentConsumers(3);
        factory.setMaxConcurrentConsumers(10);
        return factory;
    }
}
