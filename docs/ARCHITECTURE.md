# Arquitectura del Sistema

## Índice
1. [Visión General](#visión-general)
2. [Patrones Arquitectónicos](#patrones-arquitectónicos)
3. [Microservicios](#microservicios)
4. [Flujo de Datos](#flujo-de-datos)
5. [Decisiones Arquitectónicas](#decisiones-arquitectónicas)

## Visión General

El sistema utiliza una **arquitectura de microservicios** con los siguientes componentes principales:

### Diagrama de Arquitectura de Alto Nivel

```
┌──────────────────────────────────────────────────────────────┐
│                         Clientes                              │
│              (Web Browser / Mobile App)                       │
└────────────────────────┬─────────────────────────────────────┘
                         │ HTTPS
                         ▼
┌──────────────────────────────────────────────────────────────┐
│                      API Gateway                              │
│               (Spring Cloud Gateway)                          │
│  - Rate Limiting                                              │
│  - Authentication Filter                                      │
│  - Circuit Breaker                                            │
│  - Load Balancing                                             │
└─────────────┬────────────────────────────────────────────────┘
              │
              ├─────────────┬──────────────┬─────────────┐
              ▼             ▼              ▼             ▼
    ┌─────────────┐ ┌─────────────┐ ┌───────────┐ ┌──────────┐
    │   Auth      │ │   Agenda    │ │  Pagos    │ │Notif.    │
    │  Service    │ │   Service   │ │  Service  │ │Service   │
    │             │ │             │ │           │ │          │
    │ - JWT       │ │ - Reservas  │ │ - Stripe  │ │ - Email  │
    │ - Users     │ │ - Cache     │ │ - Webhook │ │ - Queue  │
    └─────┬───────┘ └──────┬──────┘ └─────┬─────┘ └────┬─────┘
          │                │               │             │
          └────────────────┴───────────────┴─────────────┘
                           │
          ┌────────────────┼────────────────┬─────────────┐
          ▼                ▼                ▼             ▼
    ┌──────────┐     ┌──────────┐    ┌──────────┐  ┌─────────┐
    │  SQLite  │     │  Redis   │    │ RabbitMQ │  │ Stripe  │
    │    DB    │     │  Cache   │    │  Queue   │  │   API   │
    └──────────┘     └──────────┘    └──────────┘  └─────────┘

┌──────────────────────────────────────────────────────────────┐
│               Service Discovery (Eureka)                      │
└──────────────────────────────────────────────────────────────┘
```

## Patrones Arquitectónicos

### 1. API Gateway Pattern
- **Propósito**: Punto único de entrada para todas las peticiones
- **Beneficios**:
  - Simplifica la comunicación del cliente
  - Centraliza autenticación y autorización
  - Implementa rate limiting y throttling
  - Facilita el versionado de APIs

### 2. Service Discovery Pattern
- **Implementación**: Eureka Server
- **Beneficios**:
  - Registro dinámico de servicios
  - Health checks automáticos
  - Load balancing del lado del cliente
  - Failover automático

### 3. Circuit Breaker Pattern
- **Implementación**: Resilience4j
- **Beneficios**:
  - Previene cascadas de fallos
  - Fallback automático
  - Recuperación gradual
  - Monitoreo de salud del servicio

### 4. Event-Driven Architecture
- **Implementación**: RabbitMQ
- **Beneficios**:
  - Desacoplamiento entre servicios
  - Procesamiento asíncrono
  - Escalabilidad
  - Resiliencia

### 5. CQRS (Command Query Responsibility Segregation)
- **Aplicación**: Agenda Service
- **Beneficios**:
  - Optimización de lecturas con cache
  - Separación de responsabilidades
  - Mejor rendimiento

### 6. Database per Service
- **Implementación**: Cada microservicio con su esquema en SQLite
- **Beneficios**:
  - Independencia de datos
  - Escalabilidad independiente
  - Flexibilidad tecnológica

## Microservicios

### 1. Eureka Server
**Puerto**: 8761  
**Responsabilidad**: Service Registry y Discovery

**Características**:
- Registro de todos los microservicios
- Health monitoring
- Dashboard de administración

### 2. API Gateway
**Puerto**: 8080  
**Responsabilidad**: Enrutamiento y seguridad

**Características**:
- Enrutamiento dinámico basado en Eureka
- Rate limiting con Redis
- Circuit breaker para servicios downstream
- CORS configuration
- Request/Response logging

**Rutas**:
```yaml
/api/auth/**        → AUTH-SERVICE
/api/agenda/**      → AGENDA-SERVICE
/api/pagos/**       → PAGOS-SERVICE
/api/notificaciones/** → NOTIFICACIONES-SERVICE
```

### 3. Auth Service
**Puerto**: 8081  
**Responsabilidad**: Autenticación y autorización

**Características**:
- Registro de usuarios
- Login con JWT
- Validación de tokens
- Gestión de roles (CLIENTE, EMPLEADO, ADMIN)
- Password hashing con BCrypt

**API Endpoints**:
```
POST /register     - Registro de usuario
POST /login        - Login y generación de JWT
GET  /validate     - Validación de token
POST /logout       - Invalidación de token
GET  /users/{id}   - Obtener usuario
PUT  /users/{id}   - Actualizar usuario
```

### 4. Agenda Service
**Puerto**: 8082  
**Responsabilidad**: Gestión de agenda y reservas

**Características**:
- CRUD de servicios ofrecidos
- Gestión de disponibilidad
- Creación y modificación de reservas
- Cancelación de turnos
- Cache en Redis para consultas frecuentes
- Publicación de eventos en RabbitMQ

**API Endpoints**:
```
GET  /servicios                    - Listar servicios
POST /servicios                    - Crear servicio
GET  /disponibilidad               - Consultar horarios disponibles
POST /reservas                     - Crear reserva
GET  /reservas/{id}                - Obtener reserva
PUT  /reservas/{id}                - Modificar reserva
DELETE /reservas/{id}              - Cancelar reserva
GET  /reservas/cliente/{clienteId} - Reservas de un cliente
```

**Eventos Publicados**:
- `reserva.creada`
- `reserva.modificada`
- `reserva.cancelada`

### 5. Pagos Service
**Puerto**: 8083  
**Responsabilidad**: Procesamiento de pagos

**Características**:
- Integración con Stripe API
- Creación de Payment Intents
- Webhook handling
- Historial de transacciones
- Reembolsos

**API Endpoints**:
```
POST /crear              - Crear intención de pago
POST /confirmar/{id}     - Confirmar pago
POST /webhook            - Webhook de Stripe
GET  /transacciones/{id} - Obtener transacción
POST /reembolso/{id}     - Procesar reembolso
```

**Eventos Publicados**:
- `pago.exitoso`
- `pago.fallido`
- `reembolso.procesado`

### 6. Notificaciones Service
**Puerto**: 8084  
**Responsabilidad**: Envío de notificaciones

**Características**:
- Envío de emails
- Templates con Thymeleaf
- Cola de envío con RabbitMQ
- Retry mechanism
- Historial de notificaciones

**Tipos de Notificaciones**:
- Confirmación de reserva
- Recordatorio de cita (24h antes)
- Confirmación de pago
- Cancelación de reserva
- Cambios en la reserva

**Eventos Consumidos**:
- `reserva.creada` → Email de confirmación
- `pago.exitoso` → Email de comprobante
- `reserva.cancelada` → Email de cancelación

## Flujo de Datos

### Flujo 1: Creación de Reserva con Pago

```
1. Cliente → API Gateway → Auth Service
   POST /api/auth/login
   ← JWT Token

2. Cliente → API Gateway → Agenda Service
   POST /api/agenda/reservas (con JWT)
   
3. Agenda Service:
   - Valida disponibilidad
   - Crea reserva en DB
   - Publica evento: reserva.creada
   ← Reserva ID

4. Cliente → API Gateway → Pagos Service
   POST /api/pagos/crear
   
5. Pagos Service:
   - Crea Payment Intent en Stripe
   - Guarda transacción en DB
   ← Client Secret

6. Cliente confirma pago en Stripe
   ↓
7. Stripe → Webhook → Pagos Service
   POST /api/pagos/webhook
   
8. Pagos Service:
   - Verifica firma
   - Actualiza transacción
   - Publica evento: pago.exitoso

9. Notificaciones Service (consume eventos):
   - reserva.creada → Envía email de confirmación
   - pago.exitoso → Envía email con comprobante
```

### Flujo 2: Consulta de Disponibilidad (con Cache)

```
1. Cliente → API Gateway → Agenda Service
   GET /api/agenda/disponibilidad?fecha=2025-11-15

2. Agenda Service:
   - Verifica cache en Redis
   - Si existe en cache → retorna inmediatamente
   - Si no existe:
     * Consulta DB
     * Calcula disponibilidad
     * Almacena en Redis (TTL: 5 min)
     * Retorna resultado
   
   ← Horarios disponibles (< 300ms)
```

## Decisiones Arquitectónicas

### ¿Por qué Microservicios?

**Pros**:
- ✅ Escalabilidad independiente de cada servicio
- ✅ Despliegues independientes
- ✅ Tecnologías heterogéneas si es necesario
- ✅ Equipos independientes
- ✅ Resiliencia (fallo aislado)

**Contras**:
- ⚠️ Complejidad operacional
- ⚠️ Latencia de red
- ⚠️ Consistencia eventual

**Justificación**: Para un sistema de reservas, la escalabilidad y disponibilidad son críticas. Los microservicios permiten escalar el servicio de agenda independientemente durante picos de demanda.

### ¿Por qué SQLite?

**Pros**:
- ✅ Zero-configuration
- ✅ Portabilidad
- ✅ Bajo overhead
- ✅ Ideal para desarrollo y MVP

**Contras**:
- ⚠️ No ideal para alta concurrencia
- ⚠️ Sin replicación nativa

**Justificación**: Para un MVP y entorno de desarrollo, SQLite es ideal. Para producción a gran escala, se recomienda migrar a PostgreSQL/MySQL.

### ¿Por qué Redis para Cache?

**Pros**:
- ✅ Extremadamente rápido (< 1ms)
- ✅ TTL automático
- ✅ Estructuras de datos ricas
- ✅ Persistencia opcional

**Justificación**: Las consultas de disponibilidad son frecuentes y predecibles. Cache reduce carga en DB y mejora tiempo de respuesta.

### ¿Por qué RabbitMQ?

**Pros**:
- ✅ Protocolo AMQP estándar
- ✅ Garantías de entrega
- ✅ Fácil de usar
- ✅ Management UI

**Alternativa considerada**: Kafka (más complejo, mejor para streaming)

**Justificación**: RabbitMQ es suficiente para patrones pub/sub simples y eventos de negocio.

### ¿Por qué Stripe?

**Pros**:
- ✅ API bien documentada
- ✅ Sandbox robusto
- ✅ SDKs oficiales
- ✅ Webhooks confiables

**Justificación**: Líder en la industria con excelente developer experience.

## Consideraciones de Seguridad

1. **Autenticación**: JWT con expiración de 24 horas
2. **Autorización**: Roles basados en Spring Security
3. **Comunicación**: HTTPS en producción
4. **Secrets**: Variables de entorno, nunca en código
5. **Validación**: Input validation en todos los endpoints
6. **Rate Limiting**: Prevención de DDoS en API Gateway

## Monitoreo y Observabilidad

1. **Health Checks**: Spring Boot Actuator en todos los servicios
2. **Logs**: Structured logging con Logback
3. **Métricas**: Expuestas vía Actuator (/actuator/metrics)
4. **Distributed Tracing**: (Futuro: Sleuth + Zipkin)

## Estrategia de Despliegue

### Desarrollo
```bash
docker-compose up
```

### Producción
- **Opción 1**: Kubernetes (escalabilidad)
- **Opción 2**: Docker Swarm (simplicidad)
- **Opción 3**: Cloud Native (AWS ECS, GCP Cloud Run)

## Roadmap Técnico

### Fase 1 (MVP) ✅
- [x] Arquitectura base de microservicios
- [x] CRUD básico de reservas
- [x] Integración con Stripe
- [x] Notificaciones por email

### Fase 2 (Mejoras)
- [ ] Frontend con Angular
- [ ] Autenticación OAuth2
- [ ] Notificaciones push
- [ ] Dashboard de analytics

### Fase 3 (Escala)
- [ ] Kubernetes deployment
- [ ] Distributed tracing
- [ ] Metrics dashboard (Grafana)
- [ ] CI/CD completo

## Referencias

- [Spring Cloud Documentation](https://spring.io/projects/spring-cloud)
- [Microservices Patterns](https://microservices.io/patterns/)
- [Stripe API Reference](https://stripe.com/docs/api)
- [Redis Best Practices](https://redis.io/docs/manual/patterns/)
