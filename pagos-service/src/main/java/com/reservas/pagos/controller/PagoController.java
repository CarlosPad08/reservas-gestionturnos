package com.reservas.pagos.controller;

import com.reservas.pagos.dto.*;
import com.reservas.pagos.service.PagoService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/pagos")
@RequiredArgsConstructor
@Slf4j
public class PagoController {

    private final PagoService pagoService;

    @PostMapping("/procesar")
    public ResponseEntity<PagoResponse> procesarPago(@Valid @RequestBody PagoRequest request) {
        log.info("POST /api/pagos/procesar - Reserva ID: {}", request.getReservaId());
        try {
            PagoResponse response = pagoService.procesarPago(request);
            return ResponseEntity.status(HttpStatus.CREATED).body(response);
        } catch (IllegalStateException e) {
            log.warn("Error al procesar pago: {}", e.getMessage());
            return ResponseEntity.badRequest().build();
        }
    }

    @PostMapping("/reembolso")
    public ResponseEntity<PagoResponse> procesarReembolso(@Valid @RequestBody ReembolsoRequest request) {
        log.info("POST /api/pagos/reembolso - Pago ID: {}", request.getPagoId());
        try {
            PagoResponse response = pagoService.procesarReembolso(request);
            return ResponseEntity.ok(response);
        } catch (IllegalArgumentException | IllegalStateException e) {
            log.warn("Error al procesar reembolso: {}", e.getMessage());
            return ResponseEntity.badRequest().build();
        }
    }

    @GetMapping("/{id}")
    public ResponseEntity<PagoResponse> obtenerPorId(@PathVariable Long id) {
        log.info("GET /api/pagos/{}", id);
        try {
            PagoResponse response = pagoService.obtenerPorId(id);
            return ResponseEntity.ok(response);
        } catch (IllegalArgumentException e) {
            return ResponseEntity.notFound().build();
        }
    }

    @GetMapping("/reserva/{reservaId}")
    public ResponseEntity<PagoResponse> obtenerPorReserva(@PathVariable Long reservaId) {
        log.info("GET /api/pagos/reserva/{}", reservaId);
        try {
            PagoResponse response = pagoService.obtenerPorReserva(reservaId);
            return ResponseEntity.ok(response);
        } catch (IllegalArgumentException e) {
            return ResponseEntity.notFound().build();
        }
    }

    @GetMapping("/referencia/{referencia}")
    public ResponseEntity<PagoResponse> obtenerPorReferencia(@PathVariable String referencia) {
        log.info("GET /api/pagos/referencia/{}", referencia);
        try {
            PagoResponse response = pagoService.obtenerPorReferencia(referencia);
            return ResponseEntity.ok(response);
        } catch (IllegalArgumentException e) {
            return ResponseEntity.notFound().build();
        }
    }

    @GetMapping("/cliente/{email}")
    public ResponseEntity<List<PagoResponse>> obtenerPorCliente(@PathVariable String email) {
        log.info("GET /api/pagos/cliente/{}", email);
        List<PagoResponse> pagos = pagoService.obtenerPorCliente(email);
        return ResponseEntity.ok(pagos);
    }

    @GetMapping
    public ResponseEntity<List<PagoResponse>> listarTodos() {
        log.info("GET /api/pagos");
        List<PagoResponse> pagos = pagoService.listarTodos();
        return ResponseEntity.ok(pagos);
    }

    @GetMapping("/estadisticas")
    public ResponseEntity<EstadisticasPagosResponse> obtenerEstadisticas() {
        log.info("GET /api/pagos/estadisticas");
        EstadisticasPagosResponse estadisticas = pagoService.obtenerEstadisticas();
        return ResponseEntity.ok(estadisticas);
    }
}
