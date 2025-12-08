# 🗓️ Sistema de Reservas y Gestión de Turnos

[![Java](https://img.shields.io/badge/Java-17+-orange.svg)](https://openjdk.java.net/)
[![Spring Boot](https://img.shields.io/badge/Spring%20Boot-3.2+-brightgreen.svg)](https://spring.io/projects/spring-boot)
[![Docker](https://img.shields.io/badge/Docker-Ready-blue.svg)](https://www.docker.com/)
[![License](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

Sistema moderno de gestión de turnos y reservas para servicios locales (gimnasios, consultorios médicos, barberías, salones de belleza, coworkings), construido con arquitectura de microservicios.

## 📋 Tabla de Contenidos

- [Descripción](#-descripción)
- [Características](#-características)
- [Arquitectura](#-arquitectura)
- [Tecnologías](#-tecnologías)
- [Requisitos Previos](#-requisitos-previos)
- [Instalación](#-instalación)
- [Configuración](#-configuración)
- [Uso](#-uso)
- [Microservicios](#-microservicios)
- [API Documentation](#-api-documentation)
- [Documentación](#-documentación)
- [Contribuir](#-contribuir)
- [Licencia](#-licencia)

## 🎯 Descripción

Este proyecto soluciona el problema del manejo manual de turnos y reservas en negocios locales, donde tradicionalmente se utilizan libretas, llamadas telefónicas o WhatsApp, generando pérdidas de tiempo y confusiones.

**Solución propuesta:** Una aplicación web moderna que permite:
- A los clientes: reservar citas en línea, recibir notificaciones y realizar pagos anticipados
- A los administradores: gestionar disponibilidad de horarios, recursos y estadísticas del negocio

## ✨ Características

### Funcionales
- ✅ **Gestión de usuarios**: Roles diferenciados (clientes, empleados, administradores)
- ✅ **Agenda de turnos**: Visualización de calendarios y horarios disponibles
- ✅ **Reservas en línea**: Creación, modificación y cancelación de citas
- ✅ **Pagos anticipados**: Integración con pasarela de pagos (Stripe/MercadoPago)
- ✅ **Notificaciones**: Confirmaciones y recordatorios automáticos
- ✅ **Panel administrativo**: Estadísticas de uso, ingresos y cancelaciones
- ✅ **Cache inteligente**: Redis para optimizar consultas frecuentes

### No Funcionales
- 🚀 **Disponibilidad**: Sistema 24/7 con tolerancia a fallos
- 📈 **Escalabilidad**: Arquitectura de microservicios
- 🔒 **Seguridad**: Autenticación JWT y cifrado de datos sensibles
- 📱 **Usabilidad**: Interfaz responsive adaptable a móviles
- ⚡ **Rendimiento**: Respuesta < 300ms en consultas de agenda

## 🏗️ Arquitectura

```
┌─────────────────────────────────────────────────────────────┐
│                        API Gateway                           │
│                     (Spring Cloud Gateway)                   │
└─────────────────────┬───────────────────────────────────────┘
                      │
        ┌─────────────┼─────────────┬──────────────┐
        │             │             │              │
┌───────▼──────┐ ┌───▼──────┐ ┌───▼──────┐ ┌────▼─────┐
│   Auth       │ │  Agenda  │ │  Pagos   │ │Notif.    │
│  Service     │ │  Service │ │  Service │ │Service   │
└───────┬──────┘ └───┬──────┘ └───┬──────┘ └────┬─────┘
        │            │            │              │
        └────────────┴────────────┴──────────────┘
                      │
        ┌─────────────┼─────────────┬──────────────┐
        │             │             │              │
   ┌────▼────┐   ┌───▼────┐   ┌───▼──────┐  ┌───▼──────┐
   │ SQLite  │   │ Redis  │   │ RabbitMQ │  │  Stripe  │
   │   DB    │   │ Cache  │   │  Queue   │  │    API   │
   └─────────┘   └────────┘   └──────────┘  └──────────┘
```

### Patrón de Arquitectura
- **API Gateway**: Punto único de entrada para todos los servicios
- **Service Discovery**: Eureka para registro y descubrimiento de servicios
- **Circuit Breaker**: Resilience4j para manejo de fallos
- **Event-Driven**: RabbitMQ para comunicación asíncrona
- **CQRS**: Separación de lectura/escritura en servicios críticos

## 🛠️ Tecnologías

### Backend
- **Java 17+**: Lenguaje principal
- **Spring Boot 3.2+**: Framework base
- **Spring Cloud**: Gateway, Eureka, Config Server
- **Spring Security + JWT**: Autenticación y autorización
- **Spring Data JPA**: ORM para bases de datos
- **Maven**: Gestión de dependencias

### Bases de Datos y Mensajería
- **SQLite**: Base de datos principal (ligera y portable)
- **Redis**: Cache distribuida
- **RabbitMQ**: Message broker para eventos

### Integrations
- **Stripe API**: Pasarela de pagos (sandbox)
- **JavaMail**: Envío de notificaciones por email

### DevOps
- **Docker & Docker Compose**: Containerización
- **GitHub Actions**: CI/CD (opcional)

### Documentación
- **Swagger/OpenAPI**: Documentación de APIs
- **Javadoc**: Documentación de código

## 📦 Requisitos Previos

- **Java Development Kit (JDK) 17+**
  ```bash
  java -version
  ```

- **Maven 3.8+**
  ```bash
  mvn -version
  ```

- **Docker & Docker Compose**
  ```bash
  docker --version
  docker-compose --version
  ```

- **Git**
  ```bash
  git --version
  ```

## 🚀 Instalación

### 1. Clonar el repositorio
```bash
git clone https://github.com/CarlosPad08/reservas-gestionturnos.git
cd reservas-gestionturnos
```

### 2. Configurar variables de entorno
```bash
cp .env.example .env
# Editar .env con tus configuraciones
```

### 3. Levantar la infraestructura con Docker Compose
```bash
docker-compose up -d
```

### 4. Compilar los microservicios
```bash
mvn clean install
```

### 5. Ejecutar los servicios

**Opción A: Con Docker (Recomendado)**
```bash
docker-compose up --build
```

**Opción B: Manualmente**
```bash
# Terminal 1 - Eureka Server
cd eureka-server
mvn spring-boot:run

# Terminal 2 - API Gateway
cd api-gateway
mvn spring-boot:run

# Terminal 3 - Auth Service
cd auth-service
mvn spring-boot:run

# Terminal 4 - Agenda Service
cd agenda-service
mvn spring-boot:run

# Terminal 5 - Pagos Service
cd pagos-service
mvn spring-boot:run

# Terminal 6 - Notificaciones Service
cd notificaciones-service
mvn spring-boot:run
```

## ⚙️ Configuración

### Variables de Entorno

Crear archivo `.env` en la raíz del proyecto:

```env
# Database
DB_PATH=./data/reservas.db

# Redis
REDIS_HOST=localhost
REDIS_PORT=6379

# RabbitMQ
RABBITMQ_HOST=localhost
RABBITMQ_PORT=5672
RABBITMQ_USER=guest
RABBITMQ_PASSWORD=guest

# JWT
JWT_SECRET=tu_clave_secreta_aqui_cambiar_en_produccion
JWT_EXPIRATION=86400000

# Stripe
STRIPE_API_KEY=sk_test_tu_clave_de_prueba
STRIPE_WEBHOOK_SECRET=whsec_tu_webhook_secret

# Email
MAIL_HOST=smtp.gmail.com
MAIL_PORT=587
MAIL_USERNAME=tu_email@gmail.com
MAIL_PASSWORD=tu_password_de_aplicacion

# Ports
EUREKA_PORT=8761
GATEWAY_PORT=8080
AUTH_PORT=8081
AGENDA_PORT=8082
PAGOS_PORT=8083
NOTIFICACIONES_PORT=8084
```

### Configuración de Stripe

1. Crear cuenta en [Stripe](https://dashboard.stripe.com/register)
2. Obtener las claves de API en modo test
3. Configurar webhook endpoint: `http://localhost:8080/api/pagos/webhook`

## 💻 Uso

### Acceder a los Servicios

- **API Gateway**: http://localhost:8080
- **Eureka Dashboard**: http://localhost:8761
- **Swagger UI**: http://localhost:8080/swagger-ui.html
- **RabbitMQ Management**: http://localhost:15672 (guest/guest)

### Endpoints Principales

#### Autenticación
```bash
# Registro de usuario
POST http://localhost:8080/api/auth/register
{
  "username": "usuario",
  "email": "usuario@example.com",
  "password": "password123",
  "role": "CLIENTE"
}

# Login
POST http://localhost:8080/api/auth/login
{
  "username": "usuario",
  "password": "password123"
}
```

#### Agenda
```bash
# Obtener horarios disponibles
GET http://localhost:8080/api/agenda/disponibilidad?fecha=2025-11-15&servicio=corte

# Crear reserva
POST http://localhost:8080/api/agenda/reservas
Authorization: Bearer {token}
{
  "servicioId": 1,
  "fecha": "2025-11-15",
  "hora": "10:00",
  "clienteId": 1
}
```

#### Pagos
```bash
# Crear intención de pago
POST http://localhost:8080/api/pagos/crear
Authorization: Bearer {token}
{
  "reservaId": 1,
  "monto": 2500,
  "moneda": "ARS"
}
```

## 🔧 Microservicios

### 1. **eureka-server** (Puerto 8761)
Service Discovery - Registro y descubrimiento de microservicios

### 2. **api-gateway** (Puerto 8080)
Gateway - Punto único de entrada, enrutamiento y load balancing

### 3. **auth-service** (Puerto 8081)
Autenticación y autorización
- Registro y login de usuarios
- Generación y validación de JWT
- Gestión de roles y permisos

### 4. **agenda-service** (Puerto 8082)
Gestión de turnos y reservas
- CRUD de servicios ofrecidos
- Disponibilidad de horarios
- Creación y gestión de reservas
- Cache con Redis

### 5. **pagos-service** (Puerto 8083)
Procesamiento de pagos
- Integración con Stripe
- Gestión de transacciones
- Webhooks de confirmación

### 6. **notificaciones-service** (Puerto 8084)
Envío de notificaciones
- Email de confirmación
- Recordatorios automáticos
- Notificaciones de cambios

## 📚 API Documentation

La documentación completa de las APIs está disponible en:

- **Swagger UI**: http://localhost:8080/swagger-ui.html
- **OpenAPI JSON**: http://localhost:8080/v3/api-docs

También puedes importar la colección de Postman disponible en `/docs/postman/`.

## 📖 Documentación

- [Arquitectura del Sistema](docs/ARCHITECTURE.md)
- [Guía de Despliegue](docs/DEPLOYMENT.md)
- [Manual de Usuario](docs/USER_MANUAL.md)
- [Guía de Contribución](CONTRIBUTING.md)
- [Changelog](CHANGELOG.md)

## 🧪 Testing

```bash
# Ejecutar todos los tests
mvn test

# Tests de un microservicio específico
cd auth-service
mvn test

# Tests de integración
mvn verify

# Coverage report
mvn jacoco:report
```

## 🐛 Troubleshooting

### Puerto ya en uso
```bash
# Linux/Mac
lsof -i :8080
kill -9 <PID>

# Windows
netstat -ano | findstr :8080
taskkill /PID <PID> /F
```

### Problemas con Docker
```bash
# Limpiar contenedores y volúmenes
docker-compose down -v
docker system prune -a

# Reconstruir imágenes
docker-compose build --no-cache
```

### Base de datos corrupta
```bash
# Eliminar y recrear base de datos
rm -f data/reservas.db
docker-compose restart
```

## 🤝 Contribuir

¡Las contribuciones son bienvenidas! Por favor lee [CONTRIBUTING.md](CONTRIBUTING.md) para detalles sobre nuestro código de conducta y el proceso para enviar pull requests.

### Pasos para contribuir:

1. Fork el proyecto
2. Crea tu rama de feature (`git checkout -b feature/AmazingFeature`)
3. Commit tus cambios (`git commit -m 'Add some AmazingFeature'`)
4. Push a la rama (`git push origin feature/AmazingFeature`)
5. Abre un Pull Request

## 👥 Autores

- **Carlos Padilla** - [CarlosPad08](https://github.com/CarlosPad08)

## 📄 Licencia

Este proyecto está bajo la Licencia MIT - ver el archivo [LICENSE](LICENSE) para más detalles.

## 🙏 Agradecimientos

- Spring Boot Community
- Docker Community
- Stripe Documentation
- Todos los contribuidores del proyecto

## 📞 Contacto

- **Email**: carlospad08@example.com
- **GitHub**: [@CarlosPad08](https://github.com/CarlosPad08)
- **LinkedIn**: [Carlos Padilla](https://linkedin.com/in/carlospad08)

---

⭐ Si este proyecto te resultó útil, considera darle una estrella en GitHub!
