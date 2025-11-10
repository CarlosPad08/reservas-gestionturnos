# 🛠️ Comandos Útiles para el Proyecto

Esta es una referencia rápida de comandos útiles para trabajar con el proyecto.

## 🚀 Inicio Rápido

### Iniciar todo con Docker
```bash
docker-compose up -d
```

### Iniciar sin Docker (desarrollo)
```bash
# 1. Infraestructura
docker-compose up -d redis rabbitmq

# 2. Servicios (usando scripts)
./scripts/start.sh
```

### Detener todo
```bash
# Con Docker
docker-compose down

# Sin Docker
./scripts/stop.sh
```

## 📦 Maven

### Compilar todo el proyecto
```bash
mvn clean install
```

### Compilar sin tests
```bash
mvn clean install -DskipTests
```

### Compilar un microservicio específico
```bash
cd auth-service
mvn clean package
```

### Ejecutar un microservicio
```bash
cd auth-service
mvn spring-boot:run
```

### Ejecutar tests
```bash
# Todos los tests
mvn test

# Tests de un servicio
cd auth-service
mvn test

# Con coverage
mvn clean test jacoco:report
```

### Limpiar artifacts
```bash
mvn clean
```

## 🐳 Docker

### Ver contenedores corriendo
```bash
docker-compose ps
```

### Ver logs
```bash
# Todos los servicios
docker-compose logs -f

# Un servicio específico
docker-compose logs -f auth-service

# Últimas 100 líneas
docker-compose logs -f --tail=100 auth-service
```

### Reconstruir imágenes
```bash
# Todas las imágenes
docker-compose build

# Sin cache
docker-compose build --no-cache

# Una imagen específica
docker-compose build auth-service
```

### Reiniciar un servicio
```bash
docker-compose restart auth-service
```

### Entrar a un contenedor
```bash
docker-compose exec auth-service sh
```

### Limpiar todo
```bash
# Detener y eliminar contenedores
docker-compose down

# Incluir volúmenes
docker-compose down -v

# Limpiar sistema completo
docker system prune -a
```

### Escalar un servicio
```bash
docker-compose up -d --scale agenda-service=3
```

## 🔴 Redis

### Conectar al CLI de Redis
```bash
docker-compose exec redis redis-cli
```

### Comandos útiles de Redis
```bash
# Ver todas las keys
KEYS *

# Ver valor de una key
GET key_name

# Ver TTL de una key
TTL key_name

# Eliminar una key
DEL key_name

# Limpiar toda la base de datos
FLUSHALL

# Ver información
INFO

# Ping
PING
```

### Monitorear comandos en tiempo real
```bash
docker-compose exec redis redis-cli MONITOR
```

## 🐰 RabbitMQ

### Acceder al Management UI
```
http://localhost:15672
Usuario: guest
Password: guest
```

### Ver queues
```bash
docker-compose exec rabbitmq rabbitmqctl list_queues
```

### Ver exchanges
```bash
docker-compose exec rabbitmq rabbitmqctl list_exchanges
```

### Ver bindings
```bash
docker-compose exec rabbitmq rabbitmqctl list_bindings
```

### Purgar una queue
```bash
docker-compose exec rabbitmq rabbitmqctl purge_queue nombre_queue
```

## 💾 Base de Datos SQLite

### Conectar a la base de datos
```bash
sqlite3 data/reservas.db
```

### Comandos útiles de SQLite
```sql
-- Ver tablas
.tables

-- Ver schema de una tabla
.schema usuarios

-- Consulta
SELECT * FROM usuarios;

-- Salir
.quit
```

### Backup de la base de datos
```bash
cp data/reservas.db data/backup_$(date +%Y%m%d_%H%M%S).db
```

### Restaurar backup
```bash
cp data/backup_20251110_120000.db data/reservas.db
```

## 🔍 Eureka

### Ver Dashboard
```
http://localhost:8761
```

### Ver servicios registrados (API)
```bash
curl http://localhost:8761/eureka/apps
```

## 🚪 API Gateway

### Health check
```bash
curl http://localhost:8080/actuator/health
```

### Ver rutas configuradas
```bash
curl http://localhost:8080/actuator/gateway/routes | jq
```

### Refrescar rutas
```bash
curl -X POST http://localhost:8080/actuator/gateway/refresh
```

## 🔐 Testing de APIs

### Auth Service

#### Registro
```bash
curl -X POST http://localhost:8080/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "username": "testuser",
    "email": "test@example.com",
    "password": "password123",
    "rol": "CLIENTE"
  }'
```

#### Login
```bash
curl -X POST http://localhost:8080/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "username": "testuser",
    "password": "password123"
  }'
```

#### Guardar token en variable
```bash
TOKEN=$(curl -s -X POST http://localhost:8080/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"username":"testuser","password":"password123"}' \
  | jq -r '.token')
```

### Agenda Service

#### Crear servicio
```bash
curl -X POST http://localhost:8080/api/agenda/servicios \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{
    "nombre": "Corte de cabello",
    "descripcion": "Corte masculino",
    "duracionMinutos": 30,
    "precio": 500
  }'
```

#### Consultar disponibilidad
```bash
curl "http://localhost:8080/api/agenda/disponibilidad?fecha=2025-11-15&servicio=1" \
  -H "Authorization: Bearer $TOKEN"
```

#### Crear reserva
```bash
curl -X POST http://localhost:8080/api/agenda/reservas \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{
    "servicioId": 1,
    "fecha": "2025-11-15",
    "hora": "10:00"
  }'
```

### Pagos Service

#### Crear pago
```bash
curl -X POST http://localhost:8080/api/pagos/crear \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{
    "reservaId": 1,
    "monto": 500,
    "moneda": "ARS"
  }'
```

## 📊 Monitoreo

### Health checks de todos los servicios
```bash
# Eureka
curl http://localhost:8761/actuator/health

# API Gateway
curl http://localhost:8080/actuator/health

# Auth Service
curl http://localhost:8081/actuator/health

# Agenda Service
curl http://localhost:8082/actuator/health

# Pagos Service
curl http://localhost:8083/actuator/health

# Notificaciones Service
curl http://localhost:8084/actuator/health
```

### Métricas
```bash
curl http://localhost:8081/actuator/metrics
curl http://localhost:8081/actuator/metrics/jvm.memory.used
```

### Info de la aplicación
```bash
curl http://localhost:8081/actuator/info
```

## 🔧 Troubleshooting

### Ver procesos Java corriendo
```bash
jps -l
```

### Matar proceso en puerto específico
```bash
# Linux/Mac
lsof -ti:8081 | xargs kill -9

# Windows
netstat -ano | findstr :8081
taskkill /PID <PID> /F
```

### Ver uso de recursos de Docker
```bash
docker stats
```

### Ver espacio usado por Docker
```bash
docker system df
```

### Limpiar cache de Maven
```bash
rm -rf ~/.m2/repository
```

## 📝 Git

### Inicializar repositorio
```bash
git init
git add .
git commit -m "feat: initial commit with project structure"
```

### Crear y cambiar a nueva rama
```bash
git checkout -b feature/implementar-auth-service
```

### Ver cambios
```bash
git status
git diff
```

### Commit con Conventional Commits
```bash
git add .
git commit -m "feat(auth): implementar registro de usuarios"
```

### Push a GitHub
```bash
git remote add origin https://github.com/CarlosPad08/reservas-gestionturnos.git
git push -u origin main
```

## 🧪 Testing con Postman

### Importar colección
```bash
# La colección está en docs/postman/reservas-collection.json
```

### Variables de entorno en Postman
```
base_url: http://localhost:8080/api
token: (se auto-completa después del login)
```

## 📱 Swagger UI

### Acceder a documentación de APIs
```
# Agregado centralizado (una vez implementado)
http://localhost:8080/swagger-ui.html

# Individual por servicio
http://localhost:8081/swagger-ui.html  # Auth
http://localhost:8082/swagger-ui.html  # Agenda
http://localhost:8083/swagger-ui.html  # Pagos
http://localhost:8084/swagger-ui.html  # Notificaciones
```

## 🔄 Actualizar dependencias

### Ver dependencias desactualizadas
```bash
mvn versions:display-dependency-updates
```

### Actualizar versiones
```bash
mvn versions:use-latest-releases
```

## 📊 Generar reportes

### Coverage report
```bash
mvn clean test jacoco:report
open target/site/jacoco/index.html
```

### Dependency tree
```bash
mvn dependency:tree
```

### Análisis de código
```bash
mvn checkstyle:check
mvn pmd:pmd
```

## 🎯 Desarrollo

### Hot reload (Spring DevTools)
```bash
# Agregar a pom.xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-devtools</artifactId>
    <scope>runtime</scope>
</dependency>

# Después, los cambios se recargan automáticamente
```

### Debug remoto
```bash
# Iniciar con debug
mvn spring-boot:run -Dspring-boot.run.jvmArguments="-Xdebug -Xrunjdwp:transport=dt_socket,server=y,suspend=n,address=5005"

# Conectar desde IDE al puerto 5005
```

## 📚 Aliases Útiles

Agregar a `~/.bashrc` o `~/.zshrc`:

```bash
# Docker Compose
alias dc='docker-compose'
alias dcup='docker-compose up -d'
alias dcdown='docker-compose down'
alias dclogs='docker-compose logs -f'
alias dcps='docker-compose ps'

# Maven
alias mci='mvn clean install'
alias mcp='mvn clean package'
alias mt='mvn test'
alias mrun='mvn spring-boot:run'

# Git
alias gs='git status'
alias ga='git add .'
alias gc='git commit -m'
alias gp='git push'
alias gl='git log --oneline --graph'

# Proyecto específico
alias reservas-start='cd ~/Documentos/reservas-gestionturnos && ./scripts/start.sh'
alias reservas-stop='cd ~/Documentos/reservas-gestionturnos && ./scripts/stop.sh'
alias reservas-logs='cd ~/Documentos/reservas-gestionturnos && tail -f logs/*.log'
```

## 🎓 Recursos de Aprendizaje

### Spring Boot
```bash
# Spring Initializr
https://start.spring.io

# Documentación oficial
https://docs.spring.io/spring-boot/docs/current/reference/html/
```

### Docker
```bash
# Docker Hub
https://hub.docker.com

# Play with Docker
https://labs.play-with-docker.com
```

### APIs
```bash
# Postman Learning Center
https://learning.postman.com

# REST API Tutorial
https://restfulapi.net
```

---

## 💡 Tips Finales

1. **Usa tab completion** para comandos largos
2. **Guarda los comandos frecuentes** como aliases
3. **Usa jq** para formatear JSON: `curl ... | jq`
4. **Monitorea logs** en tiempo real con `-f`
5. **Siempre verifica health** antes de testear
6. **Usa Postman Collections** para no repetir requests
7. **Documenta tus endpoints** con Swagger
8. **Commitea frecuentemente** con mensajes claros
9. **Prueba en Docker** antes de deploy
10. **Lee los logs** cuando algo falle

---

¡Feliz desarrollo! 🚀
