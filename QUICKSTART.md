# 🎯 INICIO RÁPIDO - Primeros Pasos

## ✅ Checklist de Instalación

### 1. Instalar Java 17
```bash
sudo apt update
sudo apt install openjdk-17-jdk
java -version  # Verificar
```

### 2. Instalar Maven
```bash
sudo apt install maven
mvn -version  # Verificar
```

### 3. Instalar Docker
```bash
sudo apt install docker.io docker-compose
sudo usermod -aG docker $USER
newgrp docker
docker --version  # Verificar
```

### 4. Herramientas adicionales
```bash
sudo apt install curl jq
```

## 🚀 Ejecutar el Proyecto

### Paso 1: Descargar dependencias (primera vez)
```bash
cd ~/Documentos/reservas-gestionturnos
mvn clean install -DskipTests
```
⏳ **Esto puede tardar 5-10 minutos la primera vez**

### Paso 2: Levantar infraestructura
```bash
docker-compose up -d redis rabbitmq
docker-compose ps  # Verificar que estén UP
```

### Paso 3: Iniciar Eureka (Terminal 1)
```bash
cd eureka-server
mvn spring-boot:run
```
✅ Esperar a ver: "Started EurekaServerApplication"

### Paso 4: Iniciar Auth Service (Terminal 2)
```bash
cd auth-service
mvn spring-boot:run
```
✅ Esperar a ver: "Started AuthServiceApplication"

## 🧪 Probar que Funciona

### 1. Health check
```bash
curl http://localhost:8081/actuator/health
```

### 2. Registrar usuario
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

### 3. Login
```bash
curl -X POST http://localhost:8081/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "username": "admin",
    "password": "admin123"
  }' | jq
```

## 📚 Documentación

- **Setup completo**: `docs/SETUP_GUIDE_FOR_JS_DEVS.md`
- **Pruebas**: `docs/TEST_AUTH_SERVICE.md`
- **Arquitectura**: `docs/ARCHITECTURE.md`

## ❓ Problemas Comunes

### "Port 8081 already in use"
```bash
lsof -i :8081
kill -9 <PID>
```

### "Cannot connect to database"
Verificar `.env`:
```bash
cat .env | grep TURSO
```

### "JAVA_HOME not set"
```bash
export JAVA_HOME=/usr/lib/jvm/java-17-openjdk-amd64
echo $JAVA_HOME
```

## 🎉 ¡Listo!

Ahora tienes:
- ✅ Auth Service funcionando
- ✅ Registro de usuarios
- ✅ Login con JWT
- ✅ Gestión de roles (CLIENTE, EMPLEADO, ADMIN)

**Siguiente paso**: Implementar Agenda Service
