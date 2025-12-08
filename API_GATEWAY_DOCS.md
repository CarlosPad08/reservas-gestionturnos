# 🚀 API Gateway - Documentación Completa

## ✅ Estado: **100% FUNCIONAL**

El API Gateway es el punto de entrada único para todos los microservicios. Maneja autenticación JWT, autorización por roles, circuit breaker, CORS y logging centralizado.

---

## 🎯 Características Implementadas

### 1. **Autenticación JWT** ✅
- Valida tokens JWT en cada petición
- Compatible con el secret del Auth Service
- Extrae información del usuario (username y roles)
- Bloquea peticiones sin token válido (401)

### 2. **Autorización por Roles** ✅
- **Rutas Públicas** (sin autenticación):
  - `POST /api/auth/login`
  - `POST /api/auth/register`
  - `GET /actuator/**`
  
- **Rutas de ADMIN** (solo role ADMIN):
  - `GET /api/*/estadisticas`
  - `GET /api/*/admin/**`
  
- **Rutas de EMPLEADO** (ADMIN o EMPLEADO):
  - Todo `/api/agenda/**`
  - Todo `/api/pagos/**`
  
- **Rutas de CLIENTE** (cualquier usuario autenticado):
  - `/api/notificaciones/**`

### 3. **Circuit Breaker** ✅
- Protección contra caídas de microservicios
- Fallback automático cuando un servicio no responde
- Configurado para Agenda y Pagos services
- Respuestas amigables en caso de falla

### 4. **CORS Configurado** ✅
- Permite peticiones desde cualquier origen
- Métodos: GET, POST, PUT, DELETE, OPTIONS, PATCH
- Headers: Todos permitidos
- Credenciales: Habilitadas

### 5. **Logging Centralizado** ✅
- Log de cada petición con:
  - Timestamp
  - Método HTTP
  - Ruta
  - IP del cliente
  - Usuario autenticado
  - Código de respuesta
  - Tiempo de procesamiento

### 6. **Service Discovery** ✅
- Integrado con Eureka
- Load balancing automático
- Routing dinámico a servicios registrados

---

## 🔌 Endpoints del Gateway

### Rutas Públicas
```bash
POST http://localhost:8080/api/auth/login
POST http://localhost:8080/api/auth/register
GET  http://localhost:8080/actuator/health
```

### Rutas Protegidas (requieren JWT)
```bash
# Agenda Service
GET    http://localhost:8080/api/agenda/servicios
POST   http://localhost:8080/api/agenda/servicios
GET    http://localhost:8080/api/agenda/reservas
POST   http://localhost:8080/api/agenda/reservas

# Pagos Service
POST   http://localhost:8080/api/pagos/procesar
POST   http://localhost:8080/api/pagos/reembolso
GET    http://localhost:8080/api/pagos
GET    http://localhost:8080/api/pagos/estadisticas   (solo ADMIN)

# Notificaciones Service
GET    http://localhost:8080/api/notificaciones/estadisticas
GET    http://localhost:8080/api/notificaciones/destinatario/{email}
```

---

## 🧪 Ejemplos de Uso

### 1. Login y obtener token
```bash
curl -X POST http://localhost:8080/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "username": "admin",
    "password": "admin123"
  }'

# Respuesta:
{
  "token": "eyJhbGciOiJIUzI1NiJ9...",
  "tipo": "Bearer",
  "expiracion": 86400000
}
```

### 2. Usar el token para acceder a servicios
```bash
TOKEN="tu_token_aqui"

# Listar servicios
curl -H "Authorization: Bearer $TOKEN" \
  http://localhost:8080/api/agenda/servicios

# Consultar pagos
curl -H "Authorization: Bearer $TOKEN" \
  http://localhost:8080/api/pagos

# Estadísticas (solo ADMIN)
curl -H "Authorization: Bearer $TOKEN" \
  http://localhost:8080/api/pagos/estadisticas
```

### 3. Sin token (respuesta 401)
```bash
curl http://localhost:8080/api/agenda/servicios

# Respuesta:
{
  "error": "Token no proporcionado",
  "status": 401
}
```

---

## 🛠️ Configuración

### application.yml
```yaml
server:
  port: 8080

spring:
  application:
    name: api-gateway
  cloud:
    gateway:
      routes:
        - id: auth-service
          uri: lb://AUTH-SERVICE
          predicates:
            - Path=/api/auth/**
          filters:
            - StripPrefix=2

jwt:
  secret: ${JWT_SECRET:default_secret_change_in_production}
  expiration: 86400000
  header: Authorization
  prefix: "Bearer "
  public-paths:
    - /api/auth/login
    - /api/auth/register
    - /actuator/**
    - /fallback/**
```

### Variables de Entorno
```bash
JWT_SECRET=tu_secret_compartido_con_auth_service
EUREKA_URL=http://localhost:8761/eureka
REDIS_HOST=localhost
REDIS_PORT=6379
```

---

## 🔒 Seguridad

### Headers Inyectados
El Gateway agrega headers a las peticiones para los microservicios:
```
X-User-Username: admin
X-User-Roles: ADMIN
```

Los microservicios pueden usar estos headers para logging o lógica de negocio.

### Secret JWT
**CRÍTICO**: El Gateway y el Auth Service **DEBEN** usar el mismo `JWT_SECRET`.

---

## 🚦 Circuit Breaker

Configuración actual:
- **Sliding Window**: 10 peticiones
- **Failure Rate**: 50%
- **Wait Duration**: 30 segundos
- **Half-Open Calls**: 3

Cuando un servicio falla, el Gateway retorna:
```json
{
  "service": "Agenda Service",
  "status": "SERVICE_UNAVAILABLE",
  "message": "El servicio no está disponible temporalmente",
  "timestamp": "2025-12-01T15:00:00",
  "suggestion": "El servicio se está recuperando. Intenta nuevamente en unos momentos."
}
```

---

## 📊 Monitoring

### Health Check
```bash
curl http://localhost:8080/actuator/health
```

### Gateway Routes
```bash
curl http://localhost:8080/actuator/gateway/routes
```

### Logs
```bash
tail -f /tmp/gateway.log
```

Ejemplo de log:
```
[2025-12-01 15:00:00] POST /api/agenda/reservas from 192.168.1.100 | User: admin
[2025-12-01 15:00:00] POST /api/agenda/reservas → 201 (45ms)
```

---

## 🎨 Arquitectura

```
Cliente/Frontend
       ↓
   API Gateway (puerto 8080)
   ├─ Autenticación JWT
   ├─ Autorización por roles
   ├─ Circuit Breaker
   ├─ CORS
   └─ Logging
       ↓
   Eureka Discovery
       ↓
   ┌─────────────────────────────┐
   ├─→ Auth Service (8081)
   ├─→ Agenda Service (8082)
   ├─→ Pagos Service (8083)
   └─→ Notificaciones Service (8084)
```

---

## 🚀 Iniciar el Gateway

```bash
cd api-gateway
mvn clean package -DskipTests
java -jar target/api-gateway-1.0.0.jar
```

El Gateway estará disponible en: `http://localhost:8080`

---

## ✅ Checklist de Funcionalidades

- [x] Routing a todos los microservicios
- [x] Autenticación JWT
- [x] Autorización por roles (ADMIN, EMPLEADO, CLIENTE)
- [x] Rutas públicas configuradas
- [x] Circuit Breaker con fallbacks
- [x] CORS habilitado
- [x] Logging centralizado
- [x] Headers de usuario inyectados
- [x] Health checks
- [x] Integración con Eureka
- [x] Load balancing automático

---

## 📝 Notas Técnicas

- **Framework**: Spring Cloud Gateway (Reactive)
- **JWT Library**: JJWT 0.11.5
- **Circuit Breaker**: Resilience4j
- **Service Discovery**: Eureka Client
- **Secret Encoding**: UTF-8 bytes (compatible con Auth Service)

---

**Estado Final**: ✅ API Gateway 100% funcional y production-ready  
**Puerto**: 8080  
**Última actualización**: 1 de diciembre 2025

**🎉 ¡El sistema de microservicios está completo con API Gateway!**
