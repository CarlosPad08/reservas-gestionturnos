# Guía de Despliegue

## Índice
1. [Requisitos](#requisitos)
2. [Despliegue Local](#despliegue-local)
3. [Despliegue con Docker](#despliegue-con-docker)
4. [Despliegue en Producción](#despliegue-en-producción)
5. [Monitoreo](#monitoreo)
6. [Troubleshooting](#troubleshooting)

## Requisitos

### Software Necesario

#### Para Desarrollo Local
- Java JDK 17 o superior
- Maven 3.8+
- Docker 20.10+
- Docker Compose 2.0+
- Git

#### Verificación de Requisitos
```bash
# Verificar Java
java -version
# Debería mostrar: openjdk version "17.x.x" o superior

# Verificar Maven
mvn -version
# Debería mostrar: Apache Maven 3.8.x o superior

# Verificar Docker
docker --version
docker-compose --version

# Verificar Git
git --version
```

### Hardware Mínimo Recomendado

#### Desarrollo Local
- CPU: 4 cores
- RAM: 8 GB
- Disco: 10 GB libres

#### Producción
- CPU: 8 cores
- RAM: 16 GB
- Disco: 50 GB SSD

## Despliegue Local

### Opción 1: Sin Docker (Desarrollo)

#### Paso 1: Clonar el Repositorio
```bash
git clone https://github.com/CarlosPad08/reservas-gestionturnos.git
cd reservas-gestionturnos
```

#### Paso 2: Configurar Variables de Entorno
```bash
cp .env.example .env
nano .env  # o usar tu editor preferido
```

Configurar al menos:
```env
JWT_SECRET=tu_secreto_seguro_aqui
STRIPE_API_KEY=sk_test_tu_clave_de_prueba
MAIL_USERNAME=tu_email@gmail.com
MAIL_PASSWORD=tu_password_de_aplicacion
```

#### Paso 3: Levantar Infraestructura (Redis y RabbitMQ)
```bash
docker-compose up -d redis rabbitmq
```

#### Paso 4: Compilar Proyecto
```bash
mvn clean install -DskipTests
```

#### Paso 5: Ejecutar Servicios

**Terminal 1 - Eureka Server**
```bash
cd eureka-server
mvn spring-boot:run
```
Esperar a ver: `Started EurekaServerApplication`

**Terminal 2 - API Gateway**
```bash
cd api-gateway
mvn spring-boot:run
```

**Terminal 3 - Auth Service**
```bash
cd auth-service
mvn spring-boot:run
```

**Terminal 4 - Agenda Service**
```bash
cd agenda-service
mvn spring-boot:run
```

**Terminal 5 - Pagos Service**
```bash
cd pagos-service
mvn spring-boot:run
```

**Terminal 6 - Notificaciones Service**
```bash
cd notificaciones-service
mvn spring-boot:run
```

#### Paso 6: Verificar Servicios

Abrir navegador:
- Eureka Dashboard: http://localhost:8761
- API Gateway: http://localhost:8080/actuator/health
- RabbitMQ Management: http://localhost:15672 (guest/guest)

## Despliegue con Docker

### Opción 2: Docker Compose (Recomendado)

#### Paso 1: Clonar y Configurar
```bash
git clone https://github.com/CarlosPad08/reservas-gestionturnos.git
cd reservas-gestionturnos
cp .env.example .env
nano .env  # Configurar variables
```

#### Paso 2: Construir Imágenes
```bash
docker-compose build
```

Este proceso puede tomar 5-10 minutos la primera vez.

#### Paso 3: Levantar Todos los Servicios
```bash
docker-compose up -d
```

#### Paso 4: Verificar Estado
```bash
# Ver logs en tiempo real
docker-compose logs -f

# Ver logs de un servicio específico
docker-compose logs -f api-gateway

# Ver estado de contenedores
docker-compose ps
```

#### Paso 5: Health Checks
```bash
# Esperar a que todos los servicios estén healthy
watch docker-compose ps

# Verificar cada servicio
curl http://localhost:8761/actuator/health  # Eureka
curl http://localhost:8080/actuator/health  # Gateway
curl http://localhost:8081/actuator/health  # Auth
curl http://localhost:8082/actuator/health  # Agenda
curl http://localhost:8083/actuator/health  # Pagos
curl http://localhost:8084/actuator/health  # Notificaciones
```

### Comandos Útiles de Docker Compose

```bash
# Detener todos los servicios
docker-compose stop

# Detener y eliminar contenedores
docker-compose down

# Detener, eliminar y limpiar volúmenes
docker-compose down -v

# Reiniciar un servicio específico
docker-compose restart auth-service

# Ver logs
docker-compose logs -f --tail=100

# Reconstruir y reiniciar
docker-compose up -d --build

# Escalar un servicio
docker-compose up -d --scale agenda-service=3
```

## Despliegue en Producción

### Opción 3: Cloud Native (AWS ECS)

#### Requisitos Previos
- Cuenta de AWS
- AWS CLI configurado
- ECR repository creado

#### Paso 1: Build y Push de Imágenes

```bash
# Login en ECR
aws ecr get-login-password --region us-east-1 | \
  docker login --username AWS --password-stdin \
  <account-id>.dkr.ecr.us-east-1.amazonaws.com

# Tag y push de cada servicio
docker tag reservas-eureka:latest \
  <account-id>.dkr.ecr.us-east-1.amazonaws.com/reservas-eureka:latest
docker push <account-id>.dkr.ecr.us-east-1.amazonaws.com/reservas-eureka:latest

# Repetir para cada servicio...
```

#### Paso 2: Configurar RDS (Reemplazar SQLite)

```bash
# Crear instancia RDS PostgreSQL
aws rds create-db-instance \
  --db-instance-identifier reservas-db \
  --db-instance-class db.t3.micro \
  --engine postgres \
  --master-username admin \
  --master-user-password <password> \
  --allocated-storage 20
```

#### Paso 3: Configurar ElastiCache (Redis)

```bash
aws elasticache create-cache-cluster \
  --cache-cluster-id reservas-redis \
  --cache-node-type cache.t3.micro \
  --engine redis \
  --num-cache-nodes 1
```

#### Paso 4: Configurar Amazon MQ (RabbitMQ)

```bash
aws mq create-broker \
  --broker-name reservas-rabbitmq \
  --engine-type RABBITMQ \
  --engine-version 3.10.10 \
  --host-instance-type mq.t3.micro \
  --users Username=admin,Password=<password>
```

#### Paso 5: Deploy en ECS

Crear task definitions y services usando AWS Console o Terraform.

### Opción 4: Kubernetes

#### Paso 1: Preparar Manifests

Crear archivos en `k8s/`:

**k8s/namespace.yaml**
```yaml
apiVersion: v1
kind: Namespace
metadata:
  name: reservas
```

**k8s/eureka-deployment.yaml**
```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: eureka-server
  namespace: reservas
spec:
  replicas: 1
  selector:
    matchLabels:
      app: eureka-server
  template:
    metadata:
      labels:
        app: eureka-server
    spec:
      containers:
      - name: eureka-server
        image: reservas-eureka:latest
        ports:
        - containerPort: 8761
---
apiVersion: v1
kind: Service
metadata:
  name: eureka-server
  namespace: reservas
spec:
  type: ClusterIP
  ports:
  - port: 8761
    targetPort: 8761
  selector:
    app: eureka-server
```

#### Paso 2: Aplicar Manifests

```bash
kubectl apply -f k8s/namespace.yaml
kubectl apply -f k8s/
kubectl get pods -n reservas
kubectl get services -n reservas
```

#### Paso 3: Configurar Ingress

```yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: reservas-ingress
  namespace: reservas
spec:
  rules:
  - host: api.reservas.com
    http:
      paths:
      - path: /
        pathType: Prefix
        backend:
          service:
            name: api-gateway
            port:
              number: 8080
```

### Variables de Entorno para Producción

**NO usar valores por defecto en producción**

```env
# JWT - Generar con: openssl rand -base64 64
JWT_SECRET=<valor_aleatorio_largo_y_seguro>
JWT_EXPIRATION=3600000  # 1 hora en producción

# Database - Usar RDS/PostgreSQL
DB_URL=jdbc:postgresql://rds-endpoint:5432/reservas
DB_USERNAME=<usuario>
DB_PASSWORD=<password>

# Redis - Usar ElastiCache
REDIS_HOST=<elasticache-endpoint>
REDIS_PORT=6379
REDIS_PASSWORD=<password>

# RabbitMQ - Usar Amazon MQ
RABBITMQ_HOST=<amazonmq-endpoint>
RABBITMQ_PORT=5671
RABBITMQ_USER=<usuario>
RABBITMQ_PASSWORD=<password>
RABBITMQ_SSL=true

# Stripe - Usar claves de producción
STRIPE_API_KEY=sk_live_<clave_real>
STRIPE_WEBHOOK_SECRET=whsec_<secret_real>

# Email - Usar SES o SendGrid
MAIL_HOST=email-smtp.us-east-1.amazonaws.com
MAIL_PORT=587
MAIL_USERNAME=<usuario_ses>
MAIL_PASSWORD=<password_ses>
```

## Configuración de Stripe Webhooks

### Desarrollo Local (con ngrok)

```bash
# Instalar ngrok
brew install ngrok  # macOS
# o descargar de https://ngrok.com/

# Exponer puerto local
ngrok http 8080

# Configurar webhook en Stripe Dashboard
# URL: https://<tu-id>.ngrok.io/api/pagos/webhook
# Eventos: payment_intent.succeeded, payment_intent.payment_failed
```

### Producción

1. Ir a Stripe Dashboard → Developers → Webhooks
2. Add endpoint: `https://api.tudominio.com/api/pagos/webhook`
3. Seleccionar eventos:
   - `payment_intent.succeeded`
   - `payment_intent.payment_failed`
   - `charge.refunded`
4. Copiar Webhook Secret
5. Actualizar `STRIPE_WEBHOOK_SECRET` en variables de entorno

## Monitoreo

### Health Checks

Configurar health checks en load balancer:

```
Endpoint: /actuator/health
Intervalo: 30s
Timeout: 5s
Unhealthy threshold: 3
Healthy threshold: 2
```

### Logs

#### Desarrollo
```bash
# Docker Compose
docker-compose logs -f

# Filtrar por servicio
docker-compose logs -f auth-service | grep ERROR
```

#### Producción
- **CloudWatch Logs** (AWS)
- **Cloud Logging** (GCP)
- **ELK Stack** (Self-hosted)

### Métricas

Endpoints de Actuator:
```
/actuator/health
/actuator/metrics
/actuator/info
/actuator/prometheus  # Para Prometheus
```

Configurar Prometheus + Grafana para dashboards.

## Backup y Recuperación

### Base de Datos

#### SQLite (Desarrollo)
```bash
# Backup
cp data/reservas.db data/reservas.db.backup.$(date +%Y%m%d)

# Restore
cp data/reservas.db.backup.20251110 data/reservas.db
```

#### PostgreSQL (Producción)
```bash
# Backup
pg_dump -h <host> -U <user> reservas > backup.sql

# Restore
psql -h <host> -U <user> reservas < backup.sql
```

### Automatizar Backups

**Cron job diario**:
```cron
0 2 * * * /usr/local/bin/backup-reservas.sh
```

## Troubleshooting

### Problema: Servicio no se registra en Eureka

**Síntomas**: Servicio arranca pero no aparece en Eureka Dashboard

**Solución**:
```bash
# Verificar conectividad con Eureka
curl http://eureka-server:8761/eureka/apps

# Revisar logs del servicio
docker-compose logs auth-service | grep eureka

# Verificar configuración
cat auth-service/src/main/resources/application.yml | grep eureka
```

### Problema: "Connection refused" a Redis

**Solución**:
```bash
# Verificar que Redis esté corriendo
docker-compose ps redis

# Verificar conectividad
docker-compose exec agenda-service ping redis

# Reiniciar Redis
docker-compose restart redis
```

### Problema: Pagos webhook falla

**Solución**:
```bash
# Verificar que el endpoint sea accesible
curl -X POST http://localhost:8080/api/pagos/webhook

# Revisar logs
docker-compose logs pagos-service | grep webhook

# Verificar Stripe CLI
stripe listen --forward-to localhost:8080/api/pagos/webhook
```

### Problema: Out of Memory

**Solución**:
```bash
# Aumentar memoria de JVM
docker-compose.yml:
  environment:
    JAVA_OPTS: "-Xmx512m -Xms256m"

# Reiniciar servicio
docker-compose restart <servicio>
```

### Problema: SQLite "database is locked"

**Solución**:
```yaml
# Configurar timeout en application.yml
spring:
  datasource:
    hikari:
      maximum-pool-size: 1  # SQLite no soporta múltiples conexiones
```

## Seguridad en Producción

### Checklist

- [ ] Cambiar todos los secrets por defecto
- [ ] Usar HTTPS (certificado SSL/TLS)
- [ ] Configurar firewall (solo puertos necesarios)
- [ ] Habilitar rate limiting en API Gateway
- [ ] Configurar CORS apropiadamente
- [ ] Implementar logging de auditoría
- [ ] Configurar backups automáticos
- [ ] Implementar WAF (Web Application Firewall)
- [ ] Escanear imágenes Docker por vulnerabilidades
- [ ] Mantener dependencias actualizadas

### Hardening de Docker

```dockerfile
# Usar non-root user
RUN addgroup -S appgroup && adduser -S appuser -G appgroup
USER appuser

# Read-only filesystem
docker run --read-only ...

# Limitar recursos
docker run --memory="512m" --cpus="1" ...
```

## Rollback

### Docker Compose
```bash
# Volver a versión anterior
git checkout <commit-anterior>
docker-compose up -d --build
```

### Kubernetes
```bash
# Rollback deployment
kubectl rollout undo deployment/auth-service -n reservas

# Ver historial
kubectl rollout history deployment/auth-service -n reservas
```

## Performance Tuning

### JVM Options
```
-Xms512m                    # Heap inicial
-Xmx1024m                   # Heap máximo
-XX:+UseG1GC                # Garbage collector
-XX:MaxGCPauseMillis=200    # Pausa máxima GC
```

### Redis
```
maxmemory 256mb
maxmemory-policy allkeys-lru
```

### PostgreSQL
```
shared_buffers = 256MB
max_connections = 100
work_mem = 4MB
```

## Referencias

- [Spring Boot Production Guide](https://docs.spring.io/spring-boot/docs/current/reference/html/deployment.html)
- [Docker Best Practices](https://docs.docker.com/develop/dev-best-practices/)
- [AWS ECS Documentation](https://docs.aws.amazon.com/ecs/)
- [Kubernetes Documentation](https://kubernetes.io/docs/)
