package com.reservas.agenda.service;

import com.reservas.agenda.dto.ReservaDTO;
import com.reservas.agenda.dto.ReservaRequestDTO;
import com.reservas.agenda.model.Reserva;
import com.reservas.agenda.model.Servicio;
import com.reservas.agenda.repository.ReservaRepository;
import com.reservas.agenda.repository.ServicioRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;
import java.util.stream.Collectors;

@Service
public class ReservaService {

    private final ReservaRepository reservaRepository;
    private final ServicioRepository servicioRepository;
    private final EventPublisher eventPublisher;

    public ReservaService(ReservaRepository reservaRepository, 
                         ServicioRepository servicioRepository,
                         EventPublisher eventPublisher) {
        this.reservaRepository = reservaRepository;
        this.servicioRepository = servicioRepository;
        this.eventPublisher = eventPublisher;
    }

    public ReservaDTO toDto(Reserva r) {
        ReservaDTO d = new ReservaDTO();
        d.setId(r.getId());
        d.setServicioId(r.getServicio().getId());
        d.setServicioNombre(r.getServicio().getNombre());
        d.setClienteNombre(r.getClienteNombre());
        d.setClienteEmail(r.getClienteEmail());
        d.setCodigo(r.getCodigo());
        d.setInicio(r.getInicio());
        d.setDuracionMinutos(r.getDuracionMinutos());
        d.setEstado(r.getEstado().name());
        d.setCreatedAt(r.getCreatedAt());
        return d;
    }

    @Transactional
    public ReservaDTO createReserva(ReservaRequestDTO request) {
        Servicio servicio = servicioRepository.findById(request.getServicioId())
                .orElseThrow(() -> new IllegalArgumentException("Servicio no encontrado"));

        int duracion = servicio.getDuracionMinutos();
        LocalDateTime inicio = request.getInicio();
        LocalDateTime end = inicio.plusMinutes(duracion);

        // Simple overlap check in Java
        List<Reserva> existing = reservaRepository.findByServicio(servicio).stream()
                .filter(r -> r.getEstado() != null && r.getEstado().name() != "CANCELADA")
                .filter(r -> {
                    LocalDateTime rStart = r.getInicio();
                    LocalDateTime rEnd = rStart.plusMinutes(r.getDuracionMinutos());
                    return rStart.isBefore(end) && rEnd.isAfter(inicio);
                }).collect(Collectors.toList());

        if (!existing.isEmpty()) {
            throw new IllegalStateException("Horario no disponible para el servicio");
        }

        Reserva r = new Reserva();
        r.setServicio(servicio);
        r.setClienteNombre(request.getClienteNombre());
        r.setClienteEmail(request.getClienteEmail());
        r.setInicio(inicio);
        r.setDuracionMinutos(duracion);
        r.setEstado(com.reservas.agenda.model.EstadoReserva.PENDIENTE);
        r.setCodigo(generarCodigo());

        Reserva saved = reservaRepository.save(r);
        
        // Publicar evento a RabbitMQ
        eventPublisher.publicarReservaCreada(
            saved, 
            servicio, 
            request.getClienteEmail(), 
            request.getClienteNombre()
        );
        
        return toDto(saved);
    }

    public List<ReservaDTO> listByServicio(Long servicioId) {
        return reservaRepository.findByServicioId(servicioId).stream().map(this::toDto).collect(Collectors.toList());
    }

    public List<ReservaDTO> listByCliente(String clienteNombre) {
        return reservaRepository.findByClienteNombre(clienteNombre).stream().map(this::toDto).collect(Collectors.toList());
    }

    public Optional<ReservaDTO> findById(Long id) {
        return reservaRepository.findById(id).map(this::toDto);
    }

    @Transactional
    public void cancelarReserva(Long id) {
        Reserva r = reservaRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Reserva no encontrada"));
        
        r.setEstado(com.reservas.agenda.model.EstadoReserva.CANCELADA);
        Reserva saved = reservaRepository.save(r);
        
        // Publicar evento de cancelación
        eventPublisher.publicarReservaCancelada(
            saved,
            r.getServicio(),
            r.getClienteEmail(),
            r.getClienteNombre(),
            "Cancelación solicitada por el usuario"
        );
    }
    
    /**
     * Genera un código único para la reserva
     */
    private String generarCodigo() {
        return "RES-" + System.currentTimeMillis();
    }
}
