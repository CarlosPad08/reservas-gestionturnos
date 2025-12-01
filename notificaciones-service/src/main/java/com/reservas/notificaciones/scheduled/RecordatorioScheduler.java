package com.reservas.notificaciones.scheduled;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

/**
 * Servicio de tareas programadas para enviar recordatorios
 * de reservas 24 horas antes de la cita
 */
@Component
@RequiredArgsConstructor
@Slf4j
public class RecordatorioScheduler {

    // TODO: Implementar cuando se integre con Agenda Service
    // Por ahora es un placeholder para demostrar la estructura

    /**
     * Se ejecuta cada hora para verificar reservas que necesitan recordatorio
     * Cron: cada hora en el minuto 0
     */
    @Scheduled(cron = "${notificaciones.recordatorios.cron:0 0 * * * *}")
    public void enviarRecordatorios() {
        log.info("Iniciando proceso de envío de recordatorios...");
        
        // TODO: 
        // 1. Consultar Agenda Service para obtener reservas en las próximas 24 horas
        // 2. Filtrar las que no tienen recordatorio enviado
        // 3. Enviar emails usando NotificacionService
        // 4. Marcar reservas como "recordatorio enviado"
        
        log.info("Proceso de recordatorios completado");
    }
}
