# 🚀 Sistema de Gestión de Reservas y Turnos

Sistema de microservicios completo con Spring Boot, API Gateway, JWT, RabbitMQ y notificaciones por email.

## 📋 Requisitos Previos

- Java 17+
- Maven 3.8+
- RabbitMQ corriendo en localhost:5672
- Redis corriendo en localhost:6379 (opcional, para rate limiting)
- gnome-terminal (para los scripts de inicio automático)

## 🏗️ Arquitectura

```
┌─────────────────┐
│   API Gateway   │ :8080  ← Punto de entrada único
└────────┬────────┘
         │
    ┌────┴────┐
    │  Eureka │ :8761  ← Service Discovery
    └────┬────┘
         │
    ┌────┴──────────────────────────────┐
    │                                   │
┌───┴───┐  ┌────────┐  ┌───────┐  ┌─────────────┐
│ Auth  │  │ Agenda │  │ Pagos │  │Notificaciones│
│ :8081 │  │ :8082  │  │ :8083 │  │    :8084     │
└───────┘  └────────┘  └───────┘  └──────┬──────┘
                                          │
                                    ┌─────┴──────┐
                                    │  RabbitMQ  │
                                    └────────────┘
```

## 🎯 Microservicios

| Servicio | Puerto | Descripción |
|----------|--------|-------------|
| **Eureka Server** | 8761 | Service Discovery y registro de servicios |
| **API Gateway** | 8080 | Puerta de entrada única, JWT, circuit breaker |
| **Auth Service** | 8081 | Autenticación y autorización |
| **Agenda Service** | 8082 | Gestión de servicios y reservas |
| **Pagos Service** | 8083 | Procesamiento de pagos y reembolsos |
| **Notificaciones Service** | 8084 | Envío de emails vía Gmail SMTP |

## 🚀 Inicio Rápido

### Opción 1: Inicio Automático (Recomendado)

```bash
# 1. Detener cualquier servicio previo
./detener-servicios.sh

# 2. Iniciar todos los servicios en terminales separadas
./iniciar-servicios.sh

# 3. Esperar 30-40 segundos a que todos se registren en Eureka

# 4. Ejecutar el test interactivo
./test-interactivo.sh
```

### Opción 2: Inicio Manual (Terminal por terminal)

Abre **6 terminales separadas** y ejecuta en cada una:

**Terminal 1 - Eureka Server:**
```bash
cd eureka-server
mvn spring-boot:run
```

**Terminal 2 - Auth Service:**
```bash
cd auth-service
mvn spring-boot:run
```

**Terminal 3 - Agenda Service:**
```bash
cd agenda-service
mvn spring-boot:run
```

**Terminal 4 - Pagos Service:**
```bash
cd pagos-service
mvn spring-boot:run
```

**Terminal 5 - Notificaciones Service:**
```bash
cd notificaciones-service
mvn spring-boot:run
```

**Terminal 6 - API Gateway:**
```bash
cd api-gateway
mvn spring-boot:run
```

## 🧪 Testing

### Test Interactivo (Con inputs del usuario)

```bash
./test-interactivo.sh
```

Este script te pedirá:
- Username (sin espacios)
- Password
- Email
- Nombre completo
- Rol (CLIENTE, EMPLEADO, ADMIN)
- Fecha y hora de la reserva
- Método de pago
- Opción de solicitar reembolso

### Test Automatizado

```bash
./test-flujo-completo.sh
```

Ejecuta todo el flujo automáticamente sin interacción.

## 🔍 Verificación de Servicios

### Ver servicios registrados en Eureka:
```bash
curl http://localhost:8761/eureka/apps | grep "<app>"
```

### Health checks individuales:
```bash
curl http://localhost:8761/actuator/health  # Eureka
curl http://localhost:8080/actuator/health  # Gateway
curl http://localhost:8081/actuator/health  # Auth
curl http://localhost:8082/actuator/health  # Agenda
curl http://localhost:8083/actuator/health  # Pagos
curl http://localhost:8084/actuator/health  # Notificaciones
```

## 📡 Endpoints Principales

### A través del API Gateway (puerto 8080)

#### Autenticación
```bash
# Registro
POST http://localhost:8080/api/auth/register
{
  "username": "usuario1",
  "password": "password123",
  "email": "usuario1@example.com",
  "rol": "CLIENTE"
}

# Login
POST http://localhost:8080/api/auth/login
{
  "username": "usuario1",
  "password": "password123"
}
```

#### Servicios (requiere JWT)
```bash
# Listar servicios
GET http://localhost:8080/api/agenda/servicios
Authorization: Bearer <token>

# Crear servicio (ADMIN/EMPLEADO)
POST http://localhost:8080/api/agenda/servicios
Authorization: Bearer <token>
{
  "nombre": "Corte de Cabello",
  "descripcion": "Corte profesional",
  "duracionMinutos": 45,
  "precio": 25.00
}
```

#### Reservas (requiere JWT)
```bash
# Crear reserva
POST http://localhost:8080/api/agenda/reservas
Authorization: Bearer <token>
{
  "servicioId": 1,
  "clienteNombre": "Juan Pérez",
  "clienteEmail": "juan@example.com",
  "inicio": "2025-12-10T14:00:00"
}

# Listar reservas
GET http://localhost:8080/api/agenda/reservas
Authorization: Bearer <token>
```

#### Pagos (requiere JWT - ADMIN/EMPLEADO)
```bash
# Procesar pago
POST http://localhost:8080/api/pagos/procesar
Authorization: Bearer <token>
{
  "reservaId": 1,
  "monto": 25.00,
  "metodoPago": "TARJETA_CREDITO",
  "clienteEmail": "juan@example.com",
  "clienteNombre": "Juan Pérez",
  "descripcion": "Pago reserva RES-123"
}

# Procesar reembolso
POST http://localhost:8080/api/pagos/reembolso
Authorization: Bearer <token>
{
  "pagoId": 1,
  "motivo": "Cliente canceló"
}
```

## 🔐 Roles y Permisos

- **ADMIN**: Acceso total, incluye estadísticas
- **EMPLEADO**: Puede gestionar servicios, reservas y pagos
- **CLIENTE**: Puede ver servicios y consultar notificaciones

## 📧 Notificaciones por Email

El sistema envía automáticamente emails para:
- ✅ Confirmación de registro (bienvenida)
- ✅ Confirmación de reserva
- ✅ Cancelación de reserva
- ✅ Confirmación de pago
- ✅ Confirmación de reembolso

**Email de prueba configurado:** gestinfermin@gmail.com

## 🛑 Detener Servicios

```bash
# Detener todos los servicios
./detener-servicios.sh

# O manualmente
pkill -f "eureka-server|api-gateway|auth-service|agenda-service|pagos-service|notificaciones-service"
```

## 📝 Logs

Los logs se guardan en:
- `/tmp/eureka.log`
- `/tmp/gateway.log`
- `/tmp/auth.log`
- `/tmp/agenda.log`
- `/tmp/pagos.log`
- `/tmp/notificaciones.log`

## 🔧 Configuración

### Variables de entorno importantes:

```bash
# JWT Secret (debe ser la misma en Auth Service y Gateway)
JWT_SECRET=default_secret_change_in_production

# Gmail para notificaciones
SPRING_MAIL_USERNAME=gestinfermin@gmail.com
SPRING_MAIL_PASSWORD=<app-password>
```

## 📚 Documentación Adicional

- `PAGOS_SERVICE_DOCS.md` - Documentación del servicio de pagos
- `API_GATEWAY_DOCS.md` - Documentación del API Gateway
- `arquitectura.md` - Arquitectura del sistema
- `backlog.md` - Tareas pendientes y roadmap

## 🐛 Troubleshooting

### Los servicios no se registran en Eureka
- Verifica que Eureka esté corriendo: `curl http://localhost:8761`
- Revisa los logs de cada servicio
- Espera 30-40 segundos después de iniciar

### Auth Service devuelve 403
- Verifica que SecurityConfig permita `/api/auth/**`
- Reinicia el Auth Service

### Emails no se envían
- Verifica credenciales de Gmail en `.env`
- Verifica que RabbitMQ esté corriendo: `sudo systemctl status rabbitmq-server`

### Gateway devuelve 401/403
- Verifica que el JWT_SECRET sea el mismo en Auth y Gateway
- El token debe enviarse como: `Authorization: Bearer <token>`

## 👥 Equipo

Sistema desarrollado como proyecto de microservicios con Spring Boot.

## 📄 Licencia

Este proyecto es de código abierto y está disponible bajo la licencia MIT.
