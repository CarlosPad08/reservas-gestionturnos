package com.reservas.agenda.repository;

import com.reservas.agenda.model.Reserva;
import com.reservas.agenda.model.Servicio;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.time.LocalDateTime;
import java.util.List;

@Repository
public interface ReservaRepository extends JpaRepository<Reserva, Long> {

    List<Reserva> findByServicio(Servicio servicio);

    List<Reserva> findByServicioId(Long servicioId);

    List<Reserva> findByClienteNombre(String clienteNombre);
}
