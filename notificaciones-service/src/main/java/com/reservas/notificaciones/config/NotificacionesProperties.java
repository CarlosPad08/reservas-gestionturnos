package com.reservas.notificaciones.config;

import lombok.Data;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.context.annotation.Configuration;

@Configuration
@ConfigurationProperties(prefix = "notificaciones")
@Data
public class NotificacionesProperties {
    
    private Email email = new Email();
    private Recordatorios recordatorios = new Recordatorios();

    @Data
    public static class Email {
        private String from;
        private String fromName;
    }

    @Data
    public static class Recordatorios {
        private Integer horasAnticipacion;
        private String cron;
    }
}
