package com.reservas.pagos.service;

import com.reservas.pagos.dto.*;
import com.reservas.pagos.model.Pago;
import com.reservas.pagos.model.Pago.EstadoPago;
import com.reservas.pagos.repository.PagoRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;
import java.util.UUID;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
@Slf4j
public class PagoService {

    private final PagoRepository pagoRepository;
    private final EventPublisher eventPublisher;

    @Transactional
    public PagoResponse procesarPago(PagoRequest request) {
        log.info("Procesando pago para reserva ID: {}", request.getReservaId());

        // Validar que no exista un pago exitoso para esta reserva
        pagoRepository.findFirstByReservaIdAndEstadoOrderByIdDesc(request.getReservaId(), EstadoPago.EXITOSO)
                .ifPresent(pago -> {
                    throw new IllegalStateException("Ya existe un pago exitoso para esta reserva");
                });

        // Crear el pago
        Pago pago = Pago.builder()
                .reservaId(request.getReservaId())
                .monto(request.getMonto())
                .metodoPago(request.getMetodoPago())
                .estado(EstadoPago.PROCESANDO)
                .referenciaPago(generarReferencia())
                .descripcion(request.getDescripcion())
                .clienteEmail(request.getClienteEmail())
                .clienteNombre(request.getClienteNombre())
                .build();

        pago = pagoRepository.save(pago);

        // Simular procesamiento del pago (en producción aquí iría la integración con pasarela)
        boolean exitoso = simularProcesamiento();

        if (exitoso) {
            pago.setEstado(EstadoPago.EXITOSO);
            pago.setProcesadoAt(LocalDateTime.now());
            pago = pagoRepository.save(pago);
            
            // Publicar evento de pago exitoso
            publicarEventoPagoExitoso(pago);
            
            log.info("Pago procesado exitosamente: {}", pago.getReferenciaPago());
        } else {
            pago.setEstado(EstadoPago.FALLIDO);
            pago = pagoRepository.save(pago);
            log.warn("Pago fallido: {}", pago.getReferenciaPago());
        }

        return convertirAResponse(pago);
    }

    @Transactional
    public PagoResponse procesarReembolso(ReembolsoRequest request) {
        log.info("Procesando reembolso para pago ID: {}", request.getPagoId());

        Pago pago = pagoRepository.findById(request.getPagoId())
                .orElseThrow(() -> new IllegalArgumentException("Pago no encontrado"));

        if (pago.getEstado() != EstadoPago.EXITOSO) {
            throw new IllegalStateException("Solo se pueden reembolsar pagos exitosos");
        }

        if (pago.getEstado() == EstadoPago.REEMBOLSADO) {
            throw new IllegalStateException("Este pago ya fue reembolsado");
        }

        pago.setEstado(EstadoPago.REEMBOLSADO);
        pago.setMotivoReembolso(request.getMotivo());
        pago.setReembolsadoAt(LocalDateTime.now());
        pago = pagoRepository.save(pago);

        // Publicar evento de reembolso
        publicarEventoReembolso(pago);

        log.info("Reembolso procesado: {}", pago.getReferenciaPago());
        return convertirAResponse(pago);
    }

    public PagoResponse obtenerPorId(Long id) {
        Pago pago = pagoRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Pago no encontrado"));
        return convertirAResponse(pago);
    }

    public PagoResponse obtenerPorReserva(Long reservaId) {
        List<Pago> pagos = pagoRepository.findAllByReservaId(reservaId);
        if (pagos.isEmpty()) {
            throw new IllegalArgumentException("No se encontró pago para esta reserva");
        }
        // Devolver el último pago (más reciente)
        return convertirAResponse(pagos.get(pagos.size() - 1));
    }

    public PagoResponse obtenerPorReferencia(String referencia) {
        Pago pago = pagoRepository.findByReferenciaPago(referencia)
                .orElseThrow(() -> new IllegalArgumentException("Pago no encontrado"));
        return convertirAResponse(pago);
    }

    public List<PagoResponse> obtenerPorCliente(String email) {
        return pagoRepository.findByClienteEmail(email)
                .stream()
                .map(this::convertirAResponse)
                .collect(Collectors.toList());
    }

    public List<PagoResponse> listarTodos() {
        return pagoRepository.findAll()
                .stream()
                .map(this::convertirAResponse)
                .collect(Collectors.toList());
    }

    public EstadisticasPagosResponse obtenerEstadisticas() {
        Long total = pagoRepository.countAllPagos();
        Long exitosos = pagoRepository.countByEstado(EstadoPago.EXITOSO);
        Long pendientes = pagoRepository.countByEstado(EstadoPago.PENDIENTE);
        Long fallidos = pagoRepository.countByEstado(EstadoPago.FALLIDO);
        Long reembolsados = pagoRepository.countByEstado(EstadoPago.REEMBOLSADO);
        
        BigDecimal totalIngresos = pagoRepository.sumMontoByEstado(EstadoPago.EXITOSO);
        BigDecimal totalReembolsado = pagoRepository.sumMontoByEstado(EstadoPago.REEMBOLSADO);

        return EstadisticasPagosResponse.builder()
                .totalPagos(total != null ? total : 0L)
                .pagosExitosos(exitosos != null ? exitosos : 0L)
                .pagosPendientes(pendientes != null ? pendientes : 0L)
                .pagosFallidos(fallidos != null ? fallidos : 0L)
                .pagosReembolsados(reembolsados != null ? reembolsados : 0L)
                .totalIngresos(totalIngresos != null ? totalIngresos : BigDecimal.ZERO)
                .totalReembolsado(totalReembolsado != null ? totalReembolsado : BigDecimal.ZERO)
                .build();
    }

    private void publicarEventoPagoExitoso(Pago pago) {
        EventoPago evento = EventoPago.builder()
                .evento("pago.exitoso")
                .timestamp(LocalDateTime.now())
                .data(EventoPago.DatosPago.builder()
                        .pagoId(pago.getId())
                        .reservaId(pago.getReservaId())
                        .monto(pago.getMonto())
                        .metodoPago(pago.getMetodoPago().toString())
                        .referenciaPago(pago.getReferenciaPago())
                        .clienteEmail(pago.getClienteEmail())
                        .clienteNombre(pago.getClienteNombre())
                        .build())
                .build();

        eventPublisher.publicarPagoExitoso(evento);
    }

    private void publicarEventoReembolso(Pago pago) {
        EventoPago evento = EventoPago.builder()
                .evento("reembolso.procesado")
                .timestamp(LocalDateTime.now())
                .data(EventoPago.DatosPago.builder()
                        .pagoId(pago.getId())
                        .reservaId(pago.getReservaId())
                        .monto(pago.getMonto())
                        .metodoPago(pago.getMetodoPago().toString())
                        .referenciaPago(pago.getReferenciaPago())
                        .clienteEmail(pago.getClienteEmail())
                        .clienteNombre(pago.getClienteNombre())
                        .motivoReembolso(pago.getMotivoReembolso())
                        .build())
                .build();

        eventPublisher.publicarReembolsoProcesado(evento);
    }

    private String generarReferencia() {
        return "PAY-" + System.currentTimeMillis() + "-" + UUID.randomUUID().toString().substring(0, 8).toUpperCase();
    }

    private boolean simularProcesamiento() {
        // Simula 95% de éxito en los pagos
        return Math.random() < 0.95;
    }

    private PagoResponse convertirAResponse(Pago pago) {
        return PagoResponse.builder()
                .id(pago.getId())
                .reservaId(pago.getReservaId())
                .monto(pago.getMonto())
                .metodoPago(pago.getMetodoPago())
                .estado(pago.getEstado())
                .referenciaPago(pago.getReferenciaPago())
                .descripcion(pago.getDescripcion())
                .createdAt(pago.getCreatedAt())
                .procesadoAt(pago.getProcesadoAt())
                .clienteEmail(pago.getClienteEmail())
                .clienteNombre(pago.getClienteNombre())
                .motivoReembolso(pago.getMotivoReembolso())
                .reembolsadoAt(pago.getReembolsadoAt())
                .build();
    }
}
