# Testing Agenda Service

Base URL: `http://localhost:8082`

1) Crear un servicio:

```bash
curl -X POST http://localhost:8082/api/servicios \
  -H "Content-Type: application/json" \
  -d '{"nombre":"Corte de pelo","duracionMinutos":30,"precio":25.00,"descripcion":"Corte estándar","activo":true}'
```

2) Listar servicios:

```bash
curl http://localhost:8082/api/servicios
```

3) Crear una reserva:

```bash
curl -X POST http://localhost:8082/api/reservas \
  -H "Content-Type: application/json" \
  -d '{"servicioId":1,"clienteNombre":"Carlos","inicio":"2025-12-01T10:00:00"}'
```

4) Listar reservas por servicio:

```bash
curl http://localhost:8082/api/reservas/servicio/1
```

5) Cancelar reserva:

```bash
curl -X POST http://localhost:8082/api/reservas/1/cancelar
```

Observaciones:
- La comprobación de solapamiento se realiza en memoria (servicio) consultando reservas existentes.
- En producción convendría reforzar con locking/optimistic checks o una consulta nativa más eficiente.
