package com.reservas.gateway.controller;

import lombok.extern.slf4j.Slf4j;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.time.LocalDateTime;
import java.util.HashMap;
import java.util.Map;

@RestController
@RequestMapping("/fallback")
@Slf4j
public class FallbackController {

    @GetMapping("/agenda")
    public ResponseEntity<Map<String, Object>> agendaFallback() {
        log.warn("Circuit breaker activado para Agenda Service");
        return buildFallbackResponse("Agenda Service", 
                "El servicio de agenda no está disponible temporalmente. Por favor, intenta más tarde.");
    }

    @GetMapping("/pagos")
    public ResponseEntity<Map<String, Object>> pagosFallback() {
        log.warn("Circuit breaker activado para Pagos Service");
        return buildFallbackResponse("Pagos Service", 
                "El servicio de pagos no está disponible temporalmente. Por favor, intenta más tarde.");
    }

    @GetMapping("/notificaciones")
    public ResponseEntity<Map<String, Object>> notificacionesFallback() {
        log.warn("Circuit breaker activado para Notificaciones Service");
        return buildFallbackResponse("Notificaciones Service", 
                "El servicio de notificaciones no está disponible temporalmente.");
    }

    @GetMapping("/{service}")
    public ResponseEntity<Map<String, Object>> genericFallback(@PathVariable String service) {
        log.warn("Circuit breaker activado para servicio: {}", service);
        return buildFallbackResponse(service, 
                "El servicio solicitado no está disponible temporalmente. Por favor, intenta más tarde.");
    }

    private ResponseEntity<Map<String, Object>> buildFallbackResponse(String service, String message) {
        Map<String, Object> response = new HashMap<>();
        response.put("service", service);
        response.put("status", "SERVICE_UNAVAILABLE");
        response.put("message", message);
        response.put("timestamp", LocalDateTime.now().toString());
        response.put("suggestion", "El servicio se está recuperando. Intenta nuevamente en unos momentos.");
        
        return ResponseEntity.status(HttpStatus.SERVICE_UNAVAILABLE).body(response);
    }
}
