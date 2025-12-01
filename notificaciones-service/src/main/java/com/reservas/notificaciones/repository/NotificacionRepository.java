package com.reservas.notificaciones.repository;

import com.reservas.notificaciones.model.EstadoNotificacion;
import com.reservas.notificaciones.model.Notificacion;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.time.LocalDateTime;
import java.util.List;

@Repository
public interface NotificacionRepository extends JpaRepository<Notificacion, Long> {
    
    List<Notificacion> findByEstado(EstadoNotificacion estado);
    
    List<Notificacion> findByDestinatario(String destinatario);
    
    List<Notificacion> findByReferenciaIdAndReferenciaTipo(Long referenciaId, String referenciaTipo);
    
    List<Notificacion> findByCreatedAtBetween(LocalDateTime inicio, LocalDateTime fin);
    
    Long countByEstado(EstadoNotificacion estado);
}
