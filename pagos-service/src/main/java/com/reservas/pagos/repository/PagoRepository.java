package com.reservas.pagos.repository;

import com.reservas.pagos.model.Pago;
import com.reservas.pagos.model.Pago.EstadoPago;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import java.math.BigDecimal;
import java.util.List;
import java.util.Optional;

@Repository
public interface PagoRepository extends JpaRepository<Pago, Long> {

    List<Pago> findAllByReservaId(Long reservaId);

    Optional<Pago> findFirstByReservaIdAndEstadoOrderByIdDesc(Long reservaId, EstadoPago estado);

    List<Pago> findByEstado(EstadoPago estado);

    Optional<Pago> findByReferenciaPago(String referenciaPago);

    List<Pago> findByClienteEmail(String clienteEmail);

    @Query("SELECT COUNT(p) FROM Pago p WHERE p.estado = ?1")
    Long countByEstado(EstadoPago estado);

    @Query("SELECT SUM(p.monto) FROM Pago p WHERE p.estado = ?1")
    BigDecimal sumMontoByEstado(EstadoPago estado);

    @Query("SELECT COUNT(p) FROM Pago p")
    Long countAllPagos();

    @Query("SELECT SUM(p.monto) FROM Pago p WHERE p.estado = 'EXITOSO'")
    BigDecimal getTotalIngresos();
}
