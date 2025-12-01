# 📋 Plan de Implementación Completo - Sistema de Reservas

## 📊 Estado Actual del Proyecto

### ✅ Microservicios Completados (2 de 5)
1. **Eureka Server** - 100% ✅
   - Registro y descubrimiento de servicios
   - Dashboard web funcionando
   - Health checks activos

2. **Auth Service** - 100% ✅
   - Registro de usuarios
   - Login con JWT
   - Gestión de roles (ADMIN, EMPLEADO, CLIENTE)
   - Base de datos H2 en memoria
   - Endpoints probados y funcionando

3. **Agenda Service** - 100% ✅
   - CRUD de Servicios
   - CRUD de Reservas
   - Validación de horarios sin solapamiento
   - Consultas por servicio y cliente
   - Cancelación de reservas
   - Base de datos H2 en memoria
   - Todos los endpoints probados

### 🚧 Microservicios Pendientes (3 de 5)

4. **API Gateway** - 0%
   - Enrutamiento centralizado
   - Autenticación JWT centralizada
   - Rate limiting
   - CORS

5. **Pagos Service** - 20%
   - Estructura básica creada
   - Falta integración con Stripe/MercadoPago
   - Falta lógica de pagos y reembolsos

6. **Notificaciones Service** - 10%
   - Estructura básica creada
   - Falta integración con RabbitMQ
   - Falta envío de emails y SMS
   - Falta sistema de plantillas

---

## 🎯 Plan de Implementación por Fases

### **FASE 1: Completar API Gateway** ⏱️ 2-3 horas

#### Objetivo
Centralizar todas las peticiones y añadir seguridad con JWT

#### Tareas
1. **Configurar Spring Cloud Gateway** (30 min)
   - Crear routes para cada microservicio
   - Configurar balanceo de carga
   - Integrar con Eureka

2. **Implementar filtros de autenticación** (45 min)
   - Crear filtro JWT global
   - Validar tokens en cada request
   - Extraer información de usuario
   - Permitir endpoints públicos (/auth/login, /auth/register)

3. **Configurar CORS y seguridad** (30 min)
   - Configurar CORS para frontend
   - Rate limiting básico
   - Headers de seguridad

4. **Probar y documentar** (45 min)
   - Probar todos los endpoints a través del gateway
   - Documentar nuevas URLs
   - Actualizar TEST_COMPLETO.md

#### Archivos a crear/modificar
```
api-gateway/
├── src/main/java/com/reservas/gateway/
│   ├── ApiGatewayApplication.java
│   ├── config/
│   │   ├── GatewayConfig.java
│   │   └── SecurityConfig.java
│   └── filter/
│       ├── JwtAuthenticationFilter.java
│       └── RateLimitFilter.java
└── src/main/resources/
    └── application.yml (routes configuration)
```

#### Criterios de éxito
- ✅ Todas las peticiones pasan por el gateway (puerto 8080)
- ✅ JWT valida correctamente
- ✅ Endpoints protegidos y públicos funcionan
- ✅ Rate limiting activo

---

### **FASE 2: Completar Pagos Service** ⏱️ 4-5 horas

#### Objetivo
Implementar sistema completo de pagos con Stripe (sandbox)

#### Tareas Principales

**1. Configurar integración con Stripe** (1 hora)
- Crear cuenta Stripe sandbox
- Obtener API keys de prueba
- Configurar SDK de Stripe en el proyecto
- Crear modelos de datos (Pago, Transaccion)

**2. Implementar endpoints de pagos** (1.5 horas)
- POST `/api/pagos/crear` - Crear intento de pago
- POST `/api/pagos/confirmar` - Confirmar pago exitoso
- POST `/api/pagos/cancelar` - Cancelar pago
- GET `/api/pagos/reserva/{id}` - Ver pagos de una reserva
- GET `/api/pagos/cliente/{id}` - Historial de pagos del cliente

**3. Implementar reembolsos** (1 hora)
- POST `/api/pagos/{id}/reembolso` - Procesar reembolso
- Lógica de política de reembolsos (según horas de anticipación)
- Actualizar estado de la reserva al reembolsar

**4. Integrar con Agenda Service** (30 min)
- Comunicación entre microservicios
- Actualizar estado de reserva al confirmar pago
- Validar reserva existe antes de cobrar

**5. Webhooks de Stripe** (1 hora)
- POST `/api/pagos/webhook/stripe` - Recibir eventos de Stripe
- Manejar payment_succeeded, payment_failed
- Actualizar estados automáticamente

**6. Probar y documentar** (30 min)
- Probar con tarjetas de prueba de Stripe
- Documentar flujo completo de pago
- Crear ejemplos de curl

#### Modelos de Datos
```java
@Entity
class Pago {
    Long id;
    Long reservaId;
    BigDecimal monto;
    String moneda; // "MXN", "USD", etc.
    String metodoPago; // "stripe"
    String estadoPago; // PENDIENTE, COMPLETADO, FALLIDO, REEMBOLSADO
    String stripePaymentIntentId;
    LocalDateTime createdAt;
}

@Entity
class Reembolso {
    Long id;
    Long pagoId;
    BigDecimal monto;
    String motivo;
    String estadoReembolso; // SOLICITADO, PROCESADO, COMPLETADO
    LocalDateTime createdAt;
}
```

#### Criterios de éxito
- ✅ Cliente puede pagar una reserva con tarjeta de prueba
- ✅ El pago se refleja en ambos servicios (Pagos y Agenda)
- ✅ Los reembolsos funcionan según política
- ✅ Webhooks de Stripe procesan eventos correctamente

---

### **FASE 3: Completar Notificaciones Service** ⏱️ 5-6 horas

#### Objetivo
Sistema completo de notificaciones por email con RabbitMQ

#### Tareas Principales

**1. Configurar RabbitMQ** (30 min)
- Verificar Docker Compose de RabbitMQ
- Crear exchanges y queues necesarias
- Configurar dead letter queue para fallos

**2. Implementar productores de eventos** (1 hora)
- En **Auth Service**: Evento "usuario.registrado"
- En **Agenda Service**: Eventos "reserva.creada", "reserva.modificada", "reserva.cancelada"
- En **Pagos Service**: Eventos "pago.exitoso", "reembolso.procesado"

**3. Implementar consumidor en Notificaciones Service** (1.5 horas)
- Consumer que escucha todas las colas
- Procesar eventos según tipo
- Generar email apropiado según evento

**4. Configurar envío de emails** (1 hora)
- Configurar Spring Mail (Gmail SMTP o servicio de prueba)
- Crear plantillas HTML con Thymeleaf:
  - Confirmación de registro
  - Confirmación de reserva
  - Recordatorio de cita (24h antes)
  - Confirmación de pago
  - Confirmación de cancelación

**5. Implementar sistema de recordatorios** (1.5 horas)
- Scheduled task que corre cada hora
- Consulta reservas de mañana
- Envía recordatorio si no se envió antes
- Marca como "recordatorio_enviado" en BD

**6. Panel de notificaciones** (30 min)
- GET `/api/notificaciones/enviadas` - Ver historial
- GET `/api/notificaciones/estadisticas` - Métricas de envío
- POST `/api/notificaciones/test` - Enviar email de prueba

**7. Probar y documentar** (30 min)
- Probar flujo completo desde reserva hasta emails
- Verificar que todos los eventos disparan notificaciones
- Documentar configuración SMTP

#### Estructura de Eventos (RabbitMQ)
```json
// Exchange: "reservas.events"
// Queue: "notificaciones.reservas"

{
  "evento": "reserva.creada",
  "timestamp": "2025-12-01T14:00:00",
  "data": {
    "reservaId": 1,
    "clienteEmail": "cliente@example.com",
    "clienteNombre": "Juan Pérez",
    "servicioNombre": "Corte de pelo",
    "fecha": "2025-12-02T14:00:00",
    "duracion": 30,
    "codigo": "RES-001"
  }
}
```

#### Plantillas de Email
1. **Confirmación de Reserva**
   - Asunto: "✅ Tu reserva está confirmada - [Servicio]"
   - Contenido: Detalles completos + botones de modificar/cancelar

2. **Recordatorio 24h**
   - Asunto: "🔔 Recordatorio: Tu cita es mañana"
   - Contenido: Recordatorio amigable + enlace para confirmar asistencia

3. **Confirmación de Pago**
   - Asunto: "💳 Pago recibido - [Servicio]"
   - Contenido: Detalles del pago + recibo descargable

#### Criterios de éxito
- ✅ Al crear reserva, cliente recibe email de confirmación
- ✅ 24h antes de la cita, recibe recordatorio
- ✅ Al pagar, recibe confirmación de pago
- ✅ Al cancelar, recibe confirmación de cancelación
- ✅ Todos los eventos se procesan de forma asíncrona
- ✅ Dashboard muestra estadísticas de envíos

---

### **FASE 4: Funcionalidades Avanzadas** ⏱️ 3-4 horas

#### Objetivo
Agregar features importantes que mejoran la experiencia

#### Tareas

**1. Implementar búsqueda de horarios disponibles mejorada** (1 hora)
- En Agenda Service
- GET `/api/agenda/disponibilidad`
  - Query params: servicioId, fecha, duracion
  - Retorna array de horarios disponibles
  - Considera duración del servicio
  - Marca empleados disponibles

**2. Validaciones mejoradas de reservas** (45 min)
- Prevenir reservas en el pasado
- Validar que el servicio esté activo
- Validar horarios de trabajo del negocio
- Prevenir doble reserva (race conditions)

**3. Sistema de roles y permisos refinado** (1 hora)
- En Auth Service
- Middleware que valida permisos por endpoint
- ADMIN puede hacer todo
- EMPLEADO puede ver su agenda y marcar completados
- CLIENTE solo puede gestionar sus reservas

**4. Exportación de reportes** (1 hora)
- En Agenda Service
- GET `/api/reportes/reservas` (Excel/CSV)
  - Por rango de fechas
  - Por empleado
  - Por servicio
- GET `/api/reportes/ingresos` (en Pagos Service)

**5. Dashboard básico de estadísticas** (30 min)
- GET `/api/estadisticas/dashboard`
  - Total reservas hoy/semana/mes
  - Tasa de cancelación
  - Servicios más solicitados
  - Ingresos totales

#### Criterios de éxito
- ✅ Sistema de permisos funciona correctamente
- ✅ Búsqueda de disponibilidad es rápida y precisa
- ✅ Reportes se generan correctamente
- ✅ Dashboard muestra métricas en tiempo real

---

### **FASE 5: Testing y Documentación Final** ⏱️ 2-3 horas

#### Objetivo
Asegurar calidad y facilitar uso del sistema

#### Tareas

**1. Tests de integración** (1 hora)
- Test completo del flujo: Registro → Login → Crear Reserva → Pagar → Recibir Email
- Test de cancelación y reembolso
- Test de validaciones y errores

**2. Actualizar documentación** (1 hora)
- README.md principal con instrucción completa
- Actualizar TEST_COMPLETO.md con todos los endpoints
- Crear DEPLOYMENT.md con guía de despliegue
- Documentar variables de entorno necesarias

**3. Docker Compose completo** (30 min)
- Agregar todos los microservicios
- Configurar network entre servicios
- Script de inicio automático

**4. Colección Postman/Insomnia** (30 min)
- Crear colección con todos los endpoints
- Incluir ejemplos de requests
- Exportar y agregar al repositorio

#### Criterios de éxito
- ✅ Todo el flujo principal funciona end-to-end
- ✅ Documentación clara y completa
- ✅ Sistema levanta con un comando
- ✅ Colección de APIs lista para importar

---

## 📦 Microservicios Finales

| Servicio | Puerto | Estado | Base de Datos | Descripción |
|----------|--------|--------|---------------|-------------|
| **Eureka Server** | 8761 | ✅ 100% | N/A | Registro de servicios |
| **API Gateway** | 8080 | 🚧 0% | N/A | Punto de entrada único |
| **Auth Service** | 8081 | ✅ 100% | H2 (authdb) | Autenticación JWT |
| **Agenda Service** | 8082 | ✅ 100% | H2 (agendadb) | Servicios y Reservas |
| **Pagos Service** | 8083 | 🚧 20% | H2 (pagosdb) | Pagos con Stripe |
| **Notificaciones Service** | 8084 | 🚧 10% | H2 (notifdb) | Emails y notificaciones |

---

## ⏱️ Tiempo Estimado Total

| Fase | Horas | Prioridad |
|------|-------|-----------|
| **FASE 1: API Gateway** | 2-3h | 🔴 Alta |
| **FASE 2: Pagos Service** | 4-5h | 🔴 Alta |
| **FASE 3: Notificaciones Service** | 5-6h | 🔴 Alta |
| **FASE 4: Funcionalidades Avanzadas** | 3-4h | 🟡 Media |
| **FASE 5: Testing y Documentación** | 2-3h | 🟢 Baja |
| **TOTAL** | **16-21 horas** | |

---

## 🎯 Criterios de Proyecto al 100%

### Funcionalidades Core
- ✅ Usuario puede registrarse y hacer login
- ✅ Usuario puede ver servicios disponibles
- ✅ Usuario puede ver calendario de horarios disponibles
- ✅ Usuario puede crear una reserva
- 🚧 Usuario puede pagar la reserva con tarjeta
- 🚧 Usuario recibe email de confirmación
- 🚧 Usuario recibe recordatorio 24h antes
- ✅ Usuario puede cancelar su reserva
- 🚧 Usuario recibe reembolso automático según política
- ✅ Administrador puede gestionar servicios
- ✅ Administrador puede ver todas las reservas
- 🚧 Administrador puede ver dashboard de estadísticas

### Calidad y Arquitectura
- ✅ Arquitectura de microservicios implementada
- ✅ Service discovery con Eureka
- 🚧 API Gateway centralizado
- ✅ Autenticación JWT
- ✅ Base de datos H2 (sin problemas de concurrencia)
- 🚧 Integración con pasarela de pagos (Stripe sandbox)
- 🚧 Sistema de mensajería asíncrona (RabbitMQ)
- 🚧 Sistema de notificaciones por email
- ✅ Docker Compose para infraestructura
- ✅ Documentación completa

### Épicas del Backlog Cubiertas
- ✅ **Épica 1**: Gestión de Usuarios - 80% (falta perfil avanzado)
- ✅ **Épica 2**: Agenda y Disponibilidad - 75% (falta caché Redis)
- ✅ **Épica 3**: Reservas y Turnos - 70% (falta lista de espera)
- 🚧 **Épica 4**: Pagos y Facturación - 10%
- 🚧 **Épica 5**: Notificaciones - 10%

---

## 🚀 Orden de Implementación Recomendado

### Semana 1
- **Día 1-2**: FASE 1 (API Gateway)
- **Día 3-5**: FASE 2 (Pagos Service)

### Semana 2
- **Día 1-3**: FASE 3 (Notificaciones Service)
- **Día 4**: FASE 4 (Funcionalidades Avanzadas)
- **Día 5**: FASE 5 (Testing y Documentación)

---

## 📝 Notas Importantes

### Decisiones Técnicas Tomadas
1. **H2 en lugar de SQLite/PostgreSQL**: Evita problemas de concurrencia y simplifica desarrollo
2. **Stripe sandbox**: No requiere homologación real para pruebas
3. **RabbitMQ** ya está en Docker Compose, solo falta implementar productores/consumidores
4. **JWT stateless**: Tokens no se guardan en BD, se validan por firma

### Simplicaciones para MVP
- Sin SMS (solo email)
- Sin facturación electrónica (solo recibos simples)
- Sin multi-tenancy (un solo negocio)
- Sin geolocalización
- Sin calendario compartido entre empleados

### Para Producción (futuro)
- Cambiar H2 por PostgreSQL
- Implementar Redis para caché
- Añadir circuit breakers (Resilience4j)
- Implementar tracing distribuido (Sleuth + Zipkin)
- Añadir monitoring (Prometheus + Grafana)
- SSL/TLS en todas las comunicaciones
- Deployment en Kubernetes

---

## ✅ Checklist de Validación Final

Antes de considerar el proyecto al 100%, verificar:

- [ ] Todos los microservicios arrancan sin errores
- [ ] Eureka muestra todos los servicios registrados
- [ ] API Gateway enruta correctamente a todos los servicios
- [ ] Usuario puede registrarse e iniciar sesión
- [ ] Usuario puede crear y pagar una reserva
- [ ] Usuario recibe todos los emails correspondientes
- [ ] Administrador puede gestionar todo desde su panel
- [ ] Reportes se generan correctamente
- [ ] Docker Compose levanta toda la infraestructura
- [ ] Documentación está completa y actualizada
- [ ] Colección Postman funciona correctamente
- [ ] No hay errores en logs de ningún servicio

---

## 🎉 Conclusión

**Microservicios completados: 3 de 6 (50%)**
**Funcionalidad del proyecto: ~60%**
**Tiempo para llegar al 100%: 16-21 horas**

El proyecto tiene una base sólida con Auth y Agenda funcionando perfectamente. Las próximas fases completarán el sistema de pagos y notificaciones, que son los componentes críticos faltantes para un MVP funcional.
