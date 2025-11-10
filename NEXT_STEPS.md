# 🚀 Próximos Pasos para la Implementación

Este documento describe los pasos necesarios para completar la implementación de cada microservicio.

## ✅ Completado

- [x] Estructura base del proyecto
- [x] Configuración de Maven multi-módulo
- [x] Docker Compose con infraestructura
- [x] Configuración de cada microservicio
- [x] Documentación completa
- [x] Scripts de inicio/parada

## 📋 Pendiente por Implementar

### 1. Auth Service (Prioridad: ALTA)

#### Entidades
```java
// src/main/java/com/reservas/auth/model/Usuario.java
@Entity
public class Usuario {
    @Id
    @GeneratedValue
    private Long id;
    private String username;
    private String email;
    private String password; // Hash con BCrypt
    @Enumerated(EnumType.STRING)
    private Rol rol; // CLIENTE, EMPLEADO, ADMIN
    private LocalDateTime createdAt;
    private boolean activo;
}
```

#### DTOs
- `LoginRequest.java`: username, password
- `LoginResponse.java`: token, tipo, expiración
- `RegisterRequest.java`: username, email, password, rol
- `UsuarioDTO.java`: datos del usuario sin password

#### Controllers
- `AuthController`: /register, /login, /validate, /logout
- `UsuarioController`: CRUD de usuarios

#### Services
- `AuthService`: Lógica de autenticación
- `JwtService`: Generación y validación de JWT
- `UsuarioService`: Gestión de usuarios

#### Security
- `SecurityConfig`: Configuración de Spring Security
- `JwtAuthenticationFilter`: Filter para validar JWT
- `PasswordEncoder`: Bean de BCrypt

#### Endpoints a implementar
```
POST   /auth/register
POST   /auth/login
POST   /auth/validate
POST   /auth/logout
GET    /usuarios/{id}
PUT    /usuarios/{id}
DELETE /usuarios/{id}
GET    /usuarios (solo ADMIN)
```

---

### 2. Agenda Service (Prioridad: ALTA)

#### Entidades
```java
@Entity
public class Servicio {
    @Id @GeneratedValue
    private Long id;
    private String nombre;
    private String descripcion;
    private Integer duracionMinutos;
    private BigDecimal precio;
    private boolean activo;
}

@Entity
public class Reserva {
    @Id @GeneratedValue
    private Long id;
    private Long clienteId;
    private Long servicioId;
    private LocalDate fecha;
    private LocalTime hora;
    @Enumerated(EnumType.STRING)
    private EstadoReserva estado; // PENDIENTE, CONFIRMADA, CANCELADA
    private LocalDateTime createdAt;
}
```

#### DTOs
- `ServicioDTO.java`
- `CrearReservaRequest.java`
- `ReservaDTO.java`
- `DisponibilidadResponse.java`

#### Controllers
- `ServicioController`: CRUD de servicios
- `ReservaController`: Gestión de reservas
- `DisponibilidadController`: Consulta de horarios

#### Services
- `ServicioService`: Lógica de servicios
- `ReservaService`: Lógica de reservas
- `DisponibilidadService`: Cálculo de disponibilidad
- `CacheService`: Gestión de cache Redis

#### RabbitMQ
- `ReservaEventPublisher`: Publicar eventos
  - `reserva.creada`
  - `reserva.modificada`
  - `reserva.cancelada`

#### Cache Strategy
```java
@Cacheable(value = "disponibilidad", key = "#fecha + '-' + #servicioId")
public List<HorarioDisponible> consultarDisponibilidad(LocalDate fecha, Long servicioId)
```

#### Endpoints a implementar
```
GET    /servicios
POST   /servicios (ADMIN)
GET    /servicios/{id}
PUT    /servicios/{id} (ADMIN)
DELETE /servicios/{id} (ADMIN)

GET    /disponibilidad?fecha=YYYY-MM-DD&servicio={id}
POST   /reservas
GET    /reservas/{id}
PUT    /reservas/{id}
DELETE /reservas/{id}
GET    /reservas/cliente/{clienteId}
GET    /reservas/fecha?desde=YYYY-MM-DD&hasta=YYYY-MM-DD
```

---

### 3. Pagos Service (Prioridad: MEDIA)

#### Entidades
```java
@Entity
public class Transaccion {
    @Id @GeneratedValue
    private Long id;
    private Long reservaId;
    private String stripePaymentIntentId;
    private BigDecimal monto;
    private String moneda;
    @Enumerated(EnumType.STRING)
    private EstadoPago estado; // PENDIENTE, EXITOSO, FALLIDO, REEMBOLSADO
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;
}
```

#### DTOs
- `CrearPagoRequest.java`
- `PagoResponse.java`
- `TransaccionDTO.java`
- `ReembolsoRequest.java`

#### Controllers
- `PagoController`: Crear pagos, webhooks
- `TransaccionController`: Consultar transacciones

#### Services
- `StripeService`: Integración con Stripe API
- `TransaccionService`: Gestión de transacciones
- `WebhookService`: Procesamiento de webhooks

#### Stripe Integration
```java
@Service
public class StripeService {
    public PaymentIntent crearPaymentIntent(BigDecimal monto, String moneda);
    public PaymentIntent confirmarPago(String paymentIntentId);
    public Refund procesarReembolso(String paymentIntentId, BigDecimal monto);
}
```

#### Webhook Handling
```java
@PostMapping("/webhook")
public ResponseEntity<?> handleStripeWebhook(
    @RequestBody String payload,
    @RequestHeader("Stripe-Signature") String signature
) {
    // Verificar firma
    // Procesar evento
    // Publicar evento en RabbitMQ
}
```

#### RabbitMQ
- `PagoEventPublisher`: Publicar eventos
  - `pago.exitoso`
  - `pago.fallido`
  - `reembolso.procesado`

#### Endpoints a implementar
```
POST   /crear
POST   /confirmar/{id}
POST   /webhook (sin auth)
GET    /transacciones/{id}
GET    /transacciones/reserva/{reservaId}
POST   /reembolso/{id}
```

---

### 4. Notificaciones Service (Prioridad: MEDIA)

#### Entidades
```java
@Entity
public class Notificacion {
    @Id @GeneratedValue
    private Long id;
    private String destinatario;
    @Enumerated(EnumType.STRING)
    private TipoNotificacion tipo; // EMAIL, SMS, PUSH
    private String asunto;
    private String contenido;
    @Enumerated(EnumType.STRING)
    private EstadoNotificacion estado; // PENDIENTE, ENVIADA, FALLIDA
    private LocalDateTime createdAt;
    private LocalDateTime sentAt;
    private Integer intentos;
}
```

#### DTOs
- `NotificacionDTO.java`
- `EnviarEmailRequest.java`

#### Controllers
- `NotificacionController`: Consultar historial

#### Services
- `EmailService`: Envío de emails
- `NotificacionService`: Gestión de notificaciones
- `TemplateService`: Renderizado de templates

#### RabbitMQ Consumers
```java
@RabbitListener(queues = "reserva.creada")
public void onReservaCreada(ReservaEvent event) {
    // Enviar email de confirmación
}

@RabbitListener(queues = "pago.exitoso")
public void onPagoExitoso(PagoEvent event) {
    // Enviar email con comprobante
}

@RabbitListener(queues = "reserva.cancelada")
public void onReservaCancelada(ReservaEvent event) {
    // Enviar email de cancelación
}
```

#### Email Templates (Thymeleaf)
- `confirmacion-reserva.html`
- `recordatorio-cita.html`
- `comprobante-pago.html`
- `cancelacion-reserva.html`

#### Scheduled Tasks
```java
@Scheduled(cron = "0 0 10 * * ?") // Diario a las 10am
public void enviarRecordatorios() {
    // Buscar reservas para mañana
    // Enviar recordatorio por email
}
```

#### Endpoints a implementar
```
GET    /notificaciones/usuario/{userId}
POST   /enviar (manual, solo ADMIN)
GET    /notificaciones/{id}
```

---

### 5. API Gateway (Prioridad: BAJA)

#### Filtros Adicionales
```java
@Component
public class AuthenticationFilter implements GatewayFilter {
    // Validar JWT en cada request
    // Agregar información de usuario al header
}

@Component
public class LoggingFilter implements GlobalFilter {
    // Log de requests/responses
}
```

#### Rate Limiting
```yaml
spring:
  cloud:
    gateway:
      routes:
        - id: agenda-service
          filters:
            - name: RequestRateLimiter
              args:
                redis-rate-limiter.replenishRate: 10
                redis-rate-limiter.burstCapacity: 20
```

#### Controllers
- `FallbackController`: Endpoints de fallback

---

## 🔧 Configuración Adicional Necesaria

### 1. Redis Configuration
```java
@Configuration
@EnableCaching
public class RedisConfig {
    @Bean
    public RedisCacheManager cacheManager(RedisConnectionFactory factory);
}
```

### 2. RabbitMQ Configuration
```java
@Configuration
public class RabbitMQConfig {
    @Bean
    public Queue reservaQueue();
    
    @Bean
    public Queue pagoQueue();
    
    @Bean
    public TopicExchange exchange();
    
    @Bean
    public Binding reservaBinding();
}
```

### 3. Exception Handling
```java
@ControllerAdvice
public class GlobalExceptionHandler {
    @ExceptionHandler(ResourceNotFoundException.class)
    public ResponseEntity<?> handleNotFound();
    
    @ExceptionHandler(ValidationException.class)
    public ResponseEntity<?> handleValidation();
}
```

### 4. CORS Configuration
```java
@Configuration
public class CorsConfig {
    @Bean
    public CorsWebFilter corsWebFilter();
}
```

---

## 📊 Base de Datos

### Schema SQLite
```sql
-- auth-service schema
CREATE TABLE usuarios (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    username VARCHAR(50) UNIQUE NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    rol VARCHAR(20) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    activo BOOLEAN DEFAULT 1
);

-- agenda-service schema
CREATE TABLE servicios (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    nombre VARCHAR(100) NOT NULL,
    descripcion TEXT,
    duracion_minutos INTEGER NOT NULL,
    precio DECIMAL(10,2) NOT NULL,
    activo BOOLEAN DEFAULT 1
);

CREATE TABLE reservas (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    cliente_id INTEGER NOT NULL,
    servicio_id INTEGER NOT NULL,
    fecha DATE NOT NULL,
    hora TIME NOT NULL,
    estado VARCHAR(20) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (servicio_id) REFERENCES servicios(id)
);

-- pagos-service schema
CREATE TABLE transacciones (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    reserva_id INTEGER NOT NULL,
    stripe_payment_intent_id VARCHAR(255),
    monto DECIMAL(10,2) NOT NULL,
    moneda VARCHAR(3) DEFAULT 'ARS',
    estado VARCHAR(20) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP
);

-- notificaciones-service schema
CREATE TABLE notificaciones (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    destinatario VARCHAR(255) NOT NULL,
    tipo VARCHAR(20) NOT NULL,
    asunto VARCHAR(255),
    contenido TEXT NOT NULL,
    estado VARCHAR(20) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    sent_at TIMESTAMP,
    intentos INTEGER DEFAULT 0
);
```

---

## 🧪 Testing

### Tests a implementar para cada servicio

#### Unit Tests
```java
@SpringBootTest
class ReservaServiceTest {
    @Test
    void crearReserva_conFechaValida_retornaReservaCreada();
    
    @Test
    void crearReserva_conFechaPasada_lanzaValidationException();
}
```

#### Integration Tests
```java
@SpringBootTest(webEnvironment = WebEnvironment.RANDOM_PORT)
@AutoConfigureMockMvc
class ReservaControllerIntegrationTest {
    @Test
    void crearReserva_endToEnd_success();
}
```

#### Contract Tests
Para comunicación entre servicios

---

## 📝 Orden de Implementación Recomendado

### Fase 1: Base (Semana 1)
1. ✅ Eureka Server - COMPLETADO
2. ✅ API Gateway básico - COMPLETADO
3. 🔨 Auth Service
   - Modelo de Usuario
   - Registro y Login
   - Generación de JWT

### Fase 2: Core Business (Semana 2-3)
4. 🔨 Agenda Service
   - CRUD de Servicios
   - CRUD de Reservas
   - Consulta de Disponibilidad
   - Cache con Redis
   - Eventos RabbitMQ

### Fase 3: Payments (Semana 4)
5. 🔨 Pagos Service
   - Integración con Stripe
   - Payment Intents
   - Webhooks
   - Historial de transacciones

### Fase 4: Notifications (Semana 5)
6. 🔨 Notificaciones Service
   - Configuración de Email
   - Templates HTML
   - Consumers de RabbitMQ
   - Recordatorios programados

### Fase 5: Polish (Semana 6)
7. 🔨 Tests completos
8. 🔨 Documentación de APIs
9. 🔨 Frontend básico (opcional)
10. 🔨 Deployment en cloud

---

## 🎯 Primeros Pasos para Empezar

1. **Verificar que la infraestructura levanta correctamente**
   ```bash
   docker-compose up -d
   docker-compose ps
   ```

2. **Empezar con Auth Service**
   - Crear las entidades
   - Implementar el repository
   - Crear el servicio de JWT
   - Implementar endpoints de registro y login

3. **Probar con Postman/curl**
   ```bash
   # Registro
   curl -X POST http://localhost:8081/auth/register \
     -H "Content-Type: application/json" \
     -d '{"username":"admin","email":"admin@test.com","password":"admin123","rol":"ADMIN"}'
   
   # Login
   curl -X POST http://localhost:8081/auth/login \
     -H "Content-Type: application/json" \
     -d '{"username":"admin","password":"admin123"}'
   ```

4. **Continuar con Agenda Service**
   - Similar al proceso anterior
   - Agregar integración con Redis
   - Agregar eventos a RabbitMQ

---

## 📚 Recursos Útiles

- [Spring Boot Documentation](https://docs.spring.io/spring-boot/docs/current/reference/html/)
- [Spring Cloud Gateway](https://spring.io/projects/spring-cloud-gateway)
- [JWT.io](https://jwt.io/)
- [Stripe API Docs](https://stripe.com/docs/api)
- [Redis Commands](https://redis.io/commands)
- [RabbitMQ Tutorials](https://www.rabbitmq.com/getstarted.html)

---

## ❓ Preguntas Frecuentes

**Q: ¿Por dónde empiezo?**  
A: Comienza por Auth Service. Es el más simple y todos los demás servicios dependen de él.

**Q: ¿Necesito implementar todo de una vez?**  
A: No. Puedes ir incrementalmente. El orden sugerido es: Auth → Agenda → Pagos → Notificaciones.

**Q: ¿Cómo pruebo los servicios?**  
A: Usa Postman o curl. También puedes levantar solo los servicios que necesitas.

**Q: ¿Necesito configurar Stripe de inmediato?**  
A: No. Puedes dejarlo para después. Usa las claves de test cuando lo hagas.

---

## 🎉 ¡Éxito en la Implementación!

Si tienes dudas o problemas, revisa:
1. La documentación en `/docs`
2. Los archivos de configuración
3. Los logs en `/logs`
4. Issues en GitHub
