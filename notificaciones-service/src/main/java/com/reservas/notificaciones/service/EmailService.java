package com.reservas.notificaciones.service;

import com.reservas.notificaciones.config.NotificacionesProperties;
import jakarta.mail.MessagingException;
import jakarta.mail.internet.MimeMessage;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.mail.javamail.MimeMessageHelper;
import org.springframework.stereotype.Service;
import org.thymeleaf.TemplateEngine;
import org.thymeleaf.context.Context;

import java.util.Map;

@Service
@RequiredArgsConstructor
@Slf4j
public class EmailService {

    private final JavaMailSender mailSender;
    private final TemplateEngine templateEngine;
    private final NotificacionesProperties properties;

    /**
     * Envía un email usando una plantilla Thymeleaf
     */
    public void enviarEmail(String destinatario, String asunto, String template, Map<String, Object> variables) {
        try {
            MimeMessage message = mailSender.createMimeMessage();
            MimeMessageHelper helper = new MimeMessageHelper(message, true, "UTF-8");

            helper.setFrom(properties.getEmail().getFrom(), properties.getEmail().getFromName());
            helper.setTo(destinatario);
            helper.setSubject(asunto);

            // Procesar plantilla con variables
            Context context = new Context();
            context.setVariables(variables);
            String contenidoHtml = templateEngine.process(template, context);

            helper.setText(contenidoHtml, true);

            mailSender.send(message);
            log.info("Email enviado exitosamente a: {}", destinatario);

        } catch (MessagingException e) {
            log.error("Error al enviar email a {}: {}", destinatario, e.getMessage());
            throw new RuntimeException("Error al enviar email", e);
        } catch (Exception e) {
            log.error("Error inesperado al enviar email: {}", e.getMessage());
            throw new RuntimeException("Error inesperado al enviar email", e);
        }
    }

    /**
     * Envía un email simple sin plantilla
     */
    public void enviarEmailSimple(String destinatario, String asunto, String contenido) {
        try {
            MimeMessage message = mailSender.createMimeMessage();
            MimeMessageHelper helper = new MimeMessageHelper(message, true, "UTF-8");

            helper.setFrom(properties.getEmail().getFrom(), properties.getEmail().getFromName());
            helper.setTo(destinatario);
            helper.setSubject(asunto);
            helper.setText(contenido, false);

            mailSender.send(message);
            log.info("Email simple enviado exitosamente a: {}", destinatario);

        } catch (Exception e) {
            log.error("Error al enviar email simple a {}: {}", destinatario, e.getMessage());
            throw new RuntimeException("Error al enviar email simple", e);
        }
    }
}
