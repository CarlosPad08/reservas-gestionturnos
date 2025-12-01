package com.reservas.agenda.controller;

import com.reservas.agenda.dto.ServicioDTO;
import com.reservas.agenda.service.ServicioService;
import org.springframework.http.ResponseEntity;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.*;

import java.net.URI;
import java.util.List;

@RestController
@RequestMapping("/api/servicios")
public class ServicioController {

    private final ServicioService servicioService;

    public ServicioController(ServicioService servicioService) {
        this.servicioService = servicioService;
    }

    @GetMapping
    public List<ServicioDTO> list() {
        return servicioService.listAll();
    }

    @GetMapping("/{id}")
    public ResponseEntity<ServicioDTO> get(@PathVariable Long id) {
        return servicioService.findById(id).map(ResponseEntity::ok).orElse(ResponseEntity.notFound().build());
    }

    @PostMapping
    public ResponseEntity<ServicioDTO> create(@Validated @RequestBody ServicioDTO dto) {
        ServicioDTO created = servicioService.create(dto);
        return ResponseEntity.created(URI.create("/api/servicios/" + created.getId())).body(created);
    }

    @PutMapping("/{id}")
    public ResponseEntity<ServicioDTO> update(@PathVariable Long id, @Validated @RequestBody ServicioDTO dto) {
        return servicioService.update(id, dto).map(ResponseEntity::ok).orElse(ResponseEntity.notFound().build());
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> delete(@PathVariable Long id) {
        servicioService.delete(id);
        return ResponseEntity.noContent().build();
    }
}
