# Changelog

Todos los cambios notables en este proyecto serán documentados en este archivo.

El formato está basado en [Keep a Changelog](https://keepachangelog.com/es-ES/1.0.0/),
y este proyecto adhiere a [Semantic Versioning](https://semver.org/lang/es/).

## [Unreleased]

### Planeado
- Frontend con Angular
- Autenticación OAuth2
- Notificaciones push
- Dashboard de analytics avanzado

## [1.0.0] - 2025-11-10

### Agregado
- Arquitectura base de microservicios
- Eureka Server para service discovery
- API Gateway con Spring Cloud Gateway
- Microservicio de Autenticación con JWT
- Microservicio de Agenda con gestión de reservas
- Microservicio de Pagos con integración de Stripe
- Microservicio de Notificaciones con envío de emails
- Cache con Redis para optimización de consultas
- Message broker con RabbitMQ para eventos
- Docker Compose para deployment local
- Documentación completa (README, ARCHITECTURE, DEPLOYMENT)
- Guía de contribución (CONTRIBUTING.md)
- Tests unitarios básicos
- Health checks en todos los servicios
- Circuit breaker en API Gateway
- CORS configuration
- Swagger/OpenAPI documentation

### Configurado
- SQLite como base de datos
- Spring Security con JWT
- Rate limiting en Gateway
- Logging con Logback
- Actuator endpoints para monitoreo

### Documentado
- README completo con instrucciones
- Arquitectura del sistema
- Guía de despliegue
- Guía de contribución
- Diagramas de arquitectura

## [0.2.0] - 2025-10-15

### Agregado
- Estructura base del proyecto Maven
- Configuración de módulos padre e hijos
- Dockerfiles para cada servicio
- Configuración básica de Spring Boot

### Cambiado
- Migrado de estructura monolítica a microservicios

## [0.1.0] - 2025-10-01

### Agregado
- Inicialización del proyecto
- Definición de requisitos
- Diseño inicial de arquitectura

---

## Tipos de cambios

- `Agregado` para funcionalidades nuevas
- `Cambiado` para cambios en funcionalidades existentes
- `Deprecado` para funcionalidades que serán removidas
- `Removido` para funcionalidades removidas
- `Corregido` para corrección de bugs
- `Seguridad` para vulnerabilidades de seguridad

## Versionado

Formato: `MAJOR.MINOR.PATCH`

- **MAJOR**: Cambios incompatibles en la API
- **MINOR**: Nueva funcionalidad compatible con versiones anteriores
- **PATCH**: Correcciones de bugs compatibles con versiones anteriores

[unreleased]: https://github.com/CarlosPad08/reservas-gestionturnos/compare/v1.0.0...HEAD
[1.0.0]: https://github.com/CarlosPad08/reservas-gestionturnos/releases/tag/v1.0.0
[0.2.0]: https://github.com/CarlosPad08/reservas-gestionturnos/releases/tag/v0.2.0
[0.1.0]: https://github.com/CarlosPad08/reservas-gestionturnos/releases/tag/v0.1.0
