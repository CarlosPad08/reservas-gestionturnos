# 🧪 Pruebas Completas del Sistema

## ✅ Estado Actual
- ✅ **Eureka Server** (8761) - UP
- ✅ **Auth Service** (8081) - UP y funcional
- ✅ **Agenda Service** (8082) - UP y funcional
- ✅ **Base de Datos**: H2 en memoria (sin problemas de concurrencia)

---

## 🔐 Auth Service - Pruebas

### 1. Registrar Usuario
```bash
curl -X POST http://localhost:8081/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "username": "admin",
    "email": "admin@test.com",
    "password": "admin123",
    "rol": "ADMIN"
  }' | jq
```

**Respuesta esperada:**
```json
{
  "id": 1,
  "username": "admin",
  "email": "admin@test.com",
  "rol": "ADMIN",
  "createdAt": "...",
  "activo": true
}
```

### 2. Login
```bash
curl -X POST http://localhost:8081/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "username": "admin",
    "password": "admin123"
  }' | jq
```

**Respuesta esperada:**
```json
{
  "token": "eyJhbGci...",
  "tipo": "Bearer",
  "expiracion": 86400000
}
```

### 3. Obtener Usuario
```bash
TOKEN="tu_token_aqui"
curl http://localhost:8081/auth/me \
  -H "Authorization: Bearer $TOKEN" | jq
```

---

## 📅 Agenda Service - Pruebas

### 1. Crear Servicio
```bash
curl -X POST http://localhost:8082/api/servicios \
  -H "Content-Type: application/json" \
  -d '{
    "nombre": "Corte de pelo",
    "duracionMinutos": 30,
    "precio": 25.00,
    "descripcion": "Corte estándar",
    "activo": true
  }' | jq
```

**Respuesta esperada:**
```json
{
  "id": 1,
  "nombre": "Corte de pelo",
  "duracionMinutos": 30,
  "precio": 25.00,
  "descripcion": "Corte estándar",
  "activo": true
}
```

### 2. Listar Servicios
```bash
curl http://localhost:8082/api/servicios | jq
```

### 3. Crear Reserva
```bash
curl -X POST http://localhost:8082/api/reservas \
  -H "Content-Type: application/json" \
  -d '{
    "servicioId": 1,
    "clienteNombre": "Carlos Padilla",
    "inicio": "2025-12-02T14:00:00"
  }' | jq
```

**Respuesta esperada:**
```json
{
  "id": 1,
  "servicioId": 1,
  "servicioNombre": "Corte de pelo",
  "clienteNombre": "Carlos Padilla",
  "inicio": "2025-12-02T14:00:00",
  "duracionMinutos": 30,
  "estado": "PENDIENTE",
  "createdAt": "..."
}
```

### 4. Listar Reservas por Servicio
```bash
curl http://localhost:8082/api/reservas/servicio/1 | jq
```

### 5. Listar Reservas por Cliente
```bash
curl "http://localhost:8082/api/reservas/cliente?cliente=Carlos%20Padilla" | jq
```

### 6. Cancelar Reserva
```bash
curl -X POST http://localhost:8082/api/reservas/1/cancelar | jq
```

### 7. Actualizar Servicio
```bash
curl -X PUT http://localhost:8082/api/servicios/1 \
  -H "Content-Type: application/json" \
  -d '{
    "nombre": "Corte de pelo Premium",
    "duracionMinutos": 45,
    "precio": 35.00,
    "descripcion": "Corte premium con lavado",
    "activo": true
  }' | jq
```

### 8. Eliminar Servicio
```bash
curl -X DELETE http://localhost:8082/api/servicios/1
```

---

## 🔍 Health Checks

```bash
# Eureka
curl http://localhost:8761/actuator/health | jq

# Auth Service
curl http://localhost:8081/actuator/health | jq

# Agenda Service
curl http://localhost:8082/actuator/health | jq
```

---

## 🎯 Consolas H2 (para debug)

- **Auth DB**: http://localhost:8081/h2-console
  - JDBC URL: `jdbc:h2:mem:authdb`
  - User: `sa`
  - Password: *(vacío)*

- **Agenda DB**: http://localhost:8082/h2-console
  - JDBC URL: `jdbc:h2:mem:agendadb`
  - User: `sa`
  - Password: *(vacío)*

---

## 📊 Eureka Dashboard

http://localhost:8761

Verifica que aparezcan:
- ✅ AUTH-SERVICE
- ✅ AGENDA-SERVICE

---

## 🚀 Comandos Rápidos

### Iniciar todo
```bash
# Terminal 1 - Eureka
cd eureka-server
mvn spring-boot:run

# Terminal 2 - Auth Service
cd auth-service
mvn spring-boot:run

# Terminal 3 - Agenda Service
cd agenda-service
mvn spring-boot:run
```

### Detener todo
```bash
pkill -9 java
```

### Ver logs
```bash
tail -f /tmp/eureka.log
tail -f /tmp/auth.log
tail -f /tmp/agenda.log
```

---

## ✅ Checklist de Funcionalidades

### Auth Service
- [x] Registro de usuarios
- [x] Login con JWT
- [x] Validación de tokens
- [x] Roles (ADMIN, EMPLEADO, CLIENTE)
- [x] Base de datos H2 en memoria

### Agenda Service
- [x] CRUD de Servicios
- [x] Crear Reservas
- [x] Listar Reservas por Servicio
- [x] Listar Reservas por Cliente
- [x] Cancelar Reservas
- [x] Validación de horarios (no solapamiento)
- [x] Base de datos H2 en memoria
- [x] Registro en Eureka

### Infraestructura
- [x] Eureka Server funcionando
- [x] Docker Compose (Redis + RabbitMQ)
- [x] Health checks
- [x] OpenAPI/Swagger disponible

---

## 🎉 ¡Sistema Funcionando!

Todos los microservicios están operativos con base de datos H2 en memoria, sin problemas de concurrencia ni bloqueos.
