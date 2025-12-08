# 💳 Pagos Service - Documentación Completa

## 📋 Descripción General

Microservicio de gestión de pagos y reembolsos que procesa transacciones, publica eventos a RabbitMQ y se integra con el servicio de notificaciones para enviar confirmaciones por email.

## 🏗️ Arquitectura

- **Puerto**: 8083
- **Base de Datos**: H2 (en memoria)
- **Message Broker**: RabbitMQ
- **Descubrimiento**: Eureka Client

## 📦 Entidades

### Pago
```java
- id: Long
- reservaId: Long
- monto: BigDecimal
- metodoPago: Enum (EFECTIVO, TARJETA_CREDITO, TARJETA_DEBITO, TRANSFERENCIA, PAYPAL, MERCADO_PAGO)
- estado: Enum (PENDIENTE, PROCESANDO, EXITOSO, FALLIDO, REEMBOLSADO, CANCELADO)
- referenciaPago: String (código único PAY-{timestamp}-{uuid})
- descripcion: String
- createdAt: LocalDateTime
- procesadoAt: LocalDateTime
- clienteEmail: String
- clienteNombre: String
- motivoReembolso: String
- reembolsadoAt: LocalDateTime
```

## 🔌 Endpoints API

### Procesar Pago
```bash
POST /api/pagos/procesar
Content-Type: application/json

{
  "reservaId": 1,
  "monto": 25.00,
  "metodoPago": "TARJETA_CREDITO",
  "clienteEmail": "cliente@example.com",
  "clienteNombre": "Juan Pérez",
  "descripcion": "Pago por servicio"
}

Response: PagoResponse (201 Created)
```

### Procesar Reembolso
```bash
POST /api/pagos/reembolso
Content-Type: application/json

{
  "pagoId": 1,
  "motivo": "Cancelación del servicio"
}

Response: PagoResponse (200 OK)
```

### Consultar Pago por ID
```bash
GET /api/pagos/{id}
Response: PagoResponse (200 OK)
```

### Consultar Pago por Reserva
```bash
GET /api/pagos/reserva/{reservaId}
Response: PagoResponse (200 OK)
```

### Consultar Pago por Referencia
```bash
GET /api/pagos/referencia/{referencia}
Response: PagoResponse (200 OK)
```

### Listar Pagos por Cliente
```bash
GET /api/pagos/cliente/{email}
Response: List<PagoResponse> (200 OK)
```

### Listar Todos los Pagos
```bash
GET /api/pagos
Response: List<PagoResponse> (200 OK)
```

### Estadísticas
```bash
GET /api/pagos/estadisticas
Response: {
  "totalPagos": 10,
  "pagosExitosos": 8,
  "pagosPendientes": 0,
  "pagosFallidos": 1,
  "pagosReembolsados": 1,
  "totalIngresos": 200.00,
  "totalReembolsado": 25.00
}
```

## 🐰 Eventos RabbitMQ

### Exchange: `pagos.events` (TopicExchange)

#### Evento: pago.exitoso
```json
{
  "evento": "pago.exitoso",
  "timestamp": "2025-12-01T15:30:00",
  "data": {
    "pagoId": 1,
    "reservaId": 1,
    "monto": 25.00,
    "metodoPago": "TARJETA_CREDITO",
    "referenciaPago": "PAY-1234567890-ABC123",
    "clienteEmail": "cliente@example.com",
    "clienteNombre": "Juan Pérez",
    "motivoReembolso": null
  }
}
```

#### Evento: reembolso.procesado
```json
{
  "evento": "reembolso.procesado",
  "timestamp": "2025-12-01T15:35:00",
  "data": {
    "pagoId": 1,
    "reservaId": 1,
    "monto": 25.00,
    "metodoPago": "TARJETA_CREDITO",
    "referenciaPago": "PAY-1234567890-ABC123",
    "clienteEmail": "cliente@example.com",
    "clienteNombre": "Juan Pérez",
    "motivoReembolso": "Cancelación del servicio"
  }
}
```

## 📧 Integración con Notificaciones

Cuando se procesa un pago exitoso o un reembolso, se publica un evento a RabbitMQ que es consumido por el Notificaciones Service, el cual envía automáticamente un email de confirmación al cliente.

### Emails Enviados:
1. **Confirmación de Pago** - Al procesar un pago exitoso
2. **Confirmación de Reembolso** - Al procesar un reembolso

## 🔒 Validaciones

- No se permiten pagos duplicados exitosos para la misma reserva
- Solo se pueden reembolsar pagos con estado EXITOSO
- No se pueden reembolsar pagos ya reembolsados
- Todos los campos obligatorios son validados

## 🧪 Testing

### Script de Prueba Completo
```bash
./test-pagos-completo.sh
```

Este script prueba:
1. Health check
2. Procesar pago
3. Verificar eventos publicados
4. Verificar emails enviados
5. Consultas por ID, reserva y referencia
6. Listar todos los pagos
7. Estadísticas
8. Procesar reembolso
9. Verificar evento de reembolso
10. Verificar email de reembolso

### Ejemplos de Curl

**Procesar Pago:**
```bash
curl -X POST http://localhost:8083/api/pagos/procesar \
  -H "Content-Type: application/json" \
  -d '{
    "reservaId": 1,
    "monto": 25.00,
    "metodoPago": "EFECTIVO",
    "clienteEmail": "cliente@example.com",
    "clienteNombre": "Juan Pérez",
    "descripcion": "Pago en efectivo"
  }'
```

**Procesar Reembolso:**
```bash
curl -X POST http://localhost:8083/api/pagos/reembolso \
  -H "Content-Type: application/json" \
  -d '{
    "pagoId": 1,
    "motivo": "Cliente canceló el servicio"
  }'
```

**Estadísticas:**
```bash
curl http://localhost:8083/api/pagos/estadisticas | jq
```

## 🚀 Iniciar el Servicio

```bash
cd pagos-service
mvn clean package -DskipTests
java -jar target/pagos-service-1.0.0.jar
```

El servicio estará disponible en: `http://localhost:8083`

## 📊 Health Check

```bash
curl http://localhost:8083/actuator/health
```

## 🔧 Configuración

### application.yml
```yaml
server:
  port: 8083

spring:
  application:
    name: pagos-service
  datasource:
    url: jdbc:h2:mem:pagosdb
  rabbitmq:
    host: localhost
    port: 5672
```

## 💡 Características

✅ Procesamiento de pagos con simulación (95% éxito)  
✅ Gestión de reembolsos  
✅ Múltiples métodos de pago soportados  
✅ Referencias de pago únicas  
✅ Publicación de eventos a RabbitMQ  
✅ Integración con servicio de notificaciones  
✅ Estadísticas completas  
✅ Validaciones robustas  
✅ Consultas flexibles (por ID, reserva, referencia, cliente)  

## 📝 Notas Técnicas

- **Simulación de Pagos**: El servicio simula el procesamiento con 95% de tasa de éxito
- **Referencias Únicas**: Formato `PAY-{timestamp}-{uuid}`
- **Jackson LocalDateTime**: Configurado con JavaTimeModule para serialización correcta
- **Transacciones**: Operaciones críticas marcadas con `@Transactional`
- **Logs**: Nivel DEBUG para seguimiento detallado

## 🔗 Servicios Relacionados

- **Agenda Service** (puerto 8082): Gestión de reservas
- **Notificaciones Service** (puerto 8084): Envío de emails
- **Eureka Server** (puerto 8761): Registro de servicios
- **RabbitMQ** (puerto 5672): Message broker

---

**Estado**: ✅ Completamente funcional  
**Última actualización**: 1 de diciembre 2025
