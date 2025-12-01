package com.reservas.agenda.service;

import com.reservas.agenda.dto.ServicioDTO;
import com.reservas.agenda.model.Servicio;
import com.reservas.agenda.repository.ServicioRepository;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Optional;
import java.util.stream.Collectors;

@Service
public class ServicioService {

    private final ServicioRepository servicioRepository;

    public ServicioService(ServicioRepository servicioRepository) {
        this.servicioRepository = servicioRepository;
    }

    public ServicioDTO toDto(Servicio s) {
        ServicioDTO d = new ServicioDTO();
        d.setId(s.getId());
        d.setNombre(s.getNombre());
        d.setDuracionMinutos(s.getDuracionMinutos());
        d.setPrecio(s.getPrecio());
        d.setDescripcion(s.getDescripcion());
        d.setActivo(s.isActivo());
        return d;
    }

    public Servicio toEntity(ServicioDTO d) {
        Servicio s = new Servicio();
        s.setId(d.getId());
        s.setNombre(d.getNombre());
        s.setDuracionMinutos(d.getDuracionMinutos());
        s.setPrecio(d.getPrecio());
        s.setDescripcion(d.getDescripcion());
        s.setActivo(d.isActivo());
        return s;
    }

    public ServicioDTO create(ServicioDTO dto) {
        Servicio saved = servicioRepository.save(toEntity(dto));
        return toDto(saved);
    }

    public List<ServicioDTO> listAll() {
        return servicioRepository.findAll().stream().map(this::toDto).collect(Collectors.toList());
    }

    public Optional<ServicioDTO> findById(Long id) {
        return servicioRepository.findById(id).map(this::toDto);
    }

    public Optional<ServicioDTO> update(Long id, ServicioDTO dto) {
        return servicioRepository.findById(id).map(existing -> {
            existing.setNombre(dto.getNombre());
            existing.setDuracionMinutos(dto.getDuracionMinutos());
            existing.setPrecio(dto.getPrecio());
            existing.setDescripcion(dto.getDescripcion());
            existing.setActivo(dto.isActivo());
            return toDto(servicioRepository.save(existing));
        });
    }

    public void delete(Long id) {
        servicioRepository.deleteById(id);
    }
}
