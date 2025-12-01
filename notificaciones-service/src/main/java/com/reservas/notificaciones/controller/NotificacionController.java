package com.reservas.notificaciones.controller;

import com.reservas.notificaciones.model.EstadoNotificacion;
import com.reservas.notificaciones.model.Notificacion;
import com.reservas.notificaciones.service.NotificacionService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/notificaciones")
@RequiredArgsConstructor
public class NotificacionController {

    private final NotificacionService notificacionService;

    @GetMapping("/estado/{estado}")
    public ResponseEntity<List<Notificacion>> listarPorEstado(@PathVariable EstadoNotificacion estado) {
        return ResponseEntity.ok(notificacionService.listarPorEstado(estado));
    }

    @GetMapping("/destinatario/{email}")
    public ResponseEntity<List<Notificacion>> listarPorDestinatario(@PathVariable String email) {
        return ResponseEntity.ok(notificacionService.listarPorDestinatario(email));
    }

    @GetMapping("/estadisticas")
    public ResponseEntity<Map<String, Long>> obtenerEstadisticas() {
        return ResponseEntity.ok(notificacionService.obtenerEstadisticas());
    }

    @PostMapping("/{id}/reintentar")
    public ResponseEntity<String> reintentarEnvio(@PathVariable Long id) {
        notificacionService.reintentarEnvio(id);
        return ResponseEntity.ok("Reintento de envío iniciado");
    }
}
