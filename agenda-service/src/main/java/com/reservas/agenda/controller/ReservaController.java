package com.reservas.agenda.controller;

import com.reservas.agenda.dto.ReservaDTO;
import com.reservas.agenda.dto.ReservaRequestDTO;
import com.reservas.agenda.service.ReservaService;
import org.springframework.http.ResponseEntity;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.*;

import java.net.URI;
import java.util.List;

@RestController
@RequestMapping("/api/reservas")
public class ReservaController {

    private final ReservaService reservaService;

    public ReservaController(ReservaService reservaService) {
        this.reservaService = reservaService;
    }

    @PostMapping
    public ResponseEntity<?> create(@Validated @RequestBody ReservaRequestDTO req) {
        try {
            ReservaDTO created = reservaService.createReserva(req);
            return ResponseEntity.created(URI.create("/api/reservas/" + created.getId())).body(created);
        } catch (IllegalStateException | IllegalArgumentException ex) {
            return ResponseEntity.badRequest().body(ex.getMessage());
        }
    }

    @GetMapping("/servicio/{servicioId}")
    public List<ReservaDTO> listByServicio(@PathVariable Long servicioId) {
        return reservaService.listByServicio(servicioId);
    }

    @GetMapping("/cliente")
    public List<ReservaDTO> listByCliente(@RequestParam String cliente) {
        return reservaService.listByCliente(cliente);
    }

    @GetMapping("/{id}")
    public ResponseEntity<ReservaDTO> get(@PathVariable Long id) {
        return reservaService.findById(id).map(ResponseEntity::ok).orElse(ResponseEntity.notFound().build());
    }

    @PostMapping("/{id}/cancelar")
    public ResponseEntity<?> cancelar(@PathVariable Long id) {
        try {
            reservaService.cancelarReserva(id);
            return ResponseEntity.ok().build();
        } catch (IllegalArgumentException ex) {
            return ResponseEntity.notFound().build();
        }
    }
}
