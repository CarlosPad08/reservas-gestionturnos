package com.reservas.notificaciones.service;

import com.reservas.notificaciones.model.EstadoNotificacion;
import com.reservas.notificaciones.model.Notificacion;
import com.reservas.notificaciones.model.TipoNotificacion;
import com.reservas.notificaciones.repository.NotificacionRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Service
@RequiredArgsConstructor
@Slf4j
public class NotificacionService {

    private final NotificacionRepository notificacionRepository;
    private final EmailService emailService;

    @Transactional
    public Notificacion crearYEnviarNotificacion(
            TipoNotificacion tipo,
            String destinatario,
            String asunto,
            String template,
            Map<String, Object> variables,
            Long referenciaId,
            String referenciaTipo) {

        // Crear registro de notificación
        Notificacion notificacion = new Notificacion();
        notificacion.setTipo(tipo);
        notificacion.setDestinatario(destinatario);
        notificacion.setAsunto(asunto);
        notificacion.setEstado(EstadoNotificacion.PENDIENTE);
        notificacion.setReferenciaId(referenciaId);
        notificacion.setReferenciaTipo(referenciaTipo);
        notificacion.setIntentos(0);

        notificacion = notificacionRepository.save(notificacion);

        // Intentar enviar
        try {
            if (tipo == TipoNotificacion.EMAIL) {
                emailService.enviarEmail(destinatario, asunto, template, variables);
            }
            // Aquí se pueden agregar más tipos (SMS, PUSH)

            notificacion.setEstado(EstadoNotificacion.ENVIADO);
            notificacion.setEnviadoAt(LocalDateTime.now());
            log.info("Notificación {} enviada exitosamente", notificacion.getId());

        } catch (Exception e) {
            notificacion.setEstado(EstadoNotificacion.FALLIDO);
            notificacion.setErrorMensaje(e.getMessage());
            notificacion.setIntentos(notificacion.getIntentos() + 1);
            log.error("Error al enviar notificación {}: {}", notificacion.getId(), e.getMessage());
        }

        return notificacionRepository.save(notificacion);
    }

    public List<Notificacion> listarPorEstado(EstadoNotificacion estado) {
        return notificacionRepository.findByEstado(estado);
    }

    public List<Notificacion> listarPorDestinatario(String destinatario) {
        return notificacionRepository.findByDestinatario(destinatario);
    }

    public Map<String, Long> obtenerEstadisticas() {
        Map<String, Long> stats = new HashMap<>();
        stats.put("enviados", notificacionRepository.countByEstado(EstadoNotificacion.ENVIADO));
        stats.put("fallidos", notificacionRepository.countByEstado(EstadoNotificacion.FALLIDO));
        stats.put("pendientes", notificacionRepository.countByEstado(EstadoNotificacion.PENDIENTE));
        stats.put("total", notificacionRepository.count());
        return stats;
    }

    @Transactional
    public void reintentarEnvio(Long notificacionId) {
        Notificacion notificacion = notificacionRepository.findById(notificacionId)
                .orElseThrow(() -> new RuntimeException("Notificación no encontrada"));

        if (notificacion.getIntentos() >= 3) {
            log.warn("Notificación {} alcanzó el máximo de intentos", notificacionId);
            return;
        }

        notificacion.setEstado(EstadoNotificacion.REINTENTANDO);
        notificacion.setIntentos(notificacion.getIntentos() + 1);

        try {
            if (notificacion.getTipo() == TipoNotificacion.EMAIL) {
                emailService.enviarEmailSimple(
                        notificacion.getDestinatario(),
                        notificacion.getAsunto(),
                        notificacion.getContenido()
                );
            }

            notificacion.setEstado(EstadoNotificacion.ENVIADO);
            notificacion.setEnviadoAt(LocalDateTime.now());

        } catch (Exception e) {
            notificacion.setEstado(EstadoNotificacion.FALLIDO);
            notificacion.setErrorMensaje(e.getMessage());
        }

        notificacionRepository.save(notificacion);
    }
}
