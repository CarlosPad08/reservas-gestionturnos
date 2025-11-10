# 🧪 Guía de Pruebas - Auth Service

Esta guía te muestra cómo probar el Auth Service desde la consola usando `curl`.

## 🚀 Antes de Empezar

### 1. Asegúrate de que todo esté corriendo

```bash
# Terminal 1: Levantar infraestructura
cd ~/Documentos/reservas-gestionturnos
docker-compose up -d redis rabbitmq

# Terminal 2: Levantar Eureka
cd eureka-server
mvn spring-boot:run

# Terminal 3: Levantar Auth Service
cd auth-service
mvn spring-boot:run
```

### 2. Verificar que esté funcionando

```bash
# Health check
curl http://localhost:8081/actuator/health

# Debe responder:
# {"status":"UP"}
```

## 📝 Pruebas Paso a Paso

### 1. Registrar un Usuario ADMIN

```bash
curl -X POST http://localhost:8081/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "username": "admin",
    "email": "admin@reservas.com",
    "password": "admin123",
    "rol": "ADMIN"
  }' | jq
```

**Respuesta esperada:**
```json
{
  "id": 1,
  "username": "admin",
  "email": "admin@reservas.com",
  "rol": "ADMIN",
  "createdAt": "2025-11-10T14:30:00",
  "activo": true
}
```

### 2. Registrar un Usuario CLIENTE

```bash
curl -X POST http://localhost:8081/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "username": "carlos",
    "email": "carlos@gmail.com",
    "password": "carlos123",
    "rol": "CLIENTE"
  }' | jq
```

### 3. Registrar un Usuario EMPLEADO

```bash
curl -X POST http://localhost:8081/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "username": "empleado1",
    "email": "empleado@reservas.com",
    "password": "empleado123",
    "rol": "EMPLEADO"
  }' | jq
```

### 4. Intentar Registrar Usuario Duplicado (debe fallar)

```bash
curl -X POST http://localhost:8081/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "username": "admin",
    "email": "otro@email.com",
    "password": "password",
    "rol": "CLIENTE"
  }' | jq
```

**Respuesta esperada:**
```json
{
  "error": "El username ya existe"
}
```

### 5. Login con el Usuario ADMIN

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
  "token": "eyJhbGciOiJIUzI1NiJ9...",
  "tipo": "Bearer",
  "expiracion": 86400000
}
```

### 6. Guardar el Token en una Variable

```bash
# Para Linux/Mac
TOKEN=$(curl -s -X POST http://localhost:8081/auth/login \
  -H "Content-Type: application/json" \
  -d '{"username":"admin","password":"admin123"}' \
  | jq -r '.token')

# Verificar que se guardó
echo $TOKEN
```

### 7. Validar el Token

```bash
curl -X POST http://localhost:8081/auth/validate \
  -H "Content-Type: application/json" \
  -d "{\"token\": \"$TOKEN\"}" | jq
```

**Respuesta esperada:**
```json
{
  "valid": true
}
```

### 8. Login con Contraseña Incorrecta (debe fallar)

```bash
curl -X POST http://localhost:8081/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "username": "admin",
    "password": "wrongpassword"
  }' | jq
```

**Respuesta esperada:**
```json
{
  "error": "Contraseña incorrecta"
}
```

### 9. Login con Usuario No Existente (debe fallar)

```bash
curl -X POST http://localhost:8081/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "username": "noexiste",
    "password": "password"
  }' | jq
```

**Respuesta esperada:**
```json
{
  "error": "Usuario no encontrado"
}
```

## 🎯 Script de Prueba Completo

Crea un archivo `test-auth.sh`:

```bash
#!/bin/bash

echo "🧪 Iniciando pruebas del Auth Service..."
echo ""

# Colores
GREEN='\033[0;32m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

BASE_URL="http://localhost:8081"

echo -e "${BLUE}1. Verificando que el servicio esté corriendo...${NC}"
HEALTH=$(curl -s $BASE_URL/actuator/health | jq -r '.status')
if [ "$HEALTH" == "UP" ]; then
    echo -e "${GREEN}✓ Servicio UP${NC}"
else
    echo -e "${RED}✗ Servicio no está corriendo${NC}"
    exit 1
fi
echo ""

echo -e "${BLUE}2. Registrando usuario ADMIN...${NC}"
REGISTER_RESULT=$(curl -s -X POST $BASE_URL/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "username": "admin",
    "email": "admin@reservas.com",
    "password": "admin123",
    "rol": "ADMIN"
  }')

if echo $REGISTER_RESULT | jq -e '.id' > /dev/null 2>&1; then
    echo -e "${GREEN}✓ Usuario registrado exitosamente${NC}"
    echo $REGISTER_RESULT | jq
else
    echo -e "${RED}✗ Error al registrar (posiblemente ya existe)${NC}"
    echo $REGISTER_RESULT | jq
fi
echo ""

echo -e "${BLUE}3. Registrando usuario CLIENTE...${NC}"
REGISTER_CLIENTE=$(curl -s -X POST $BASE_URL/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "username": "carlos",
    "email": "carlos@gmail.com",
    "password": "carlos123",
    "rol": "CLIENTE"
  }')

if echo $REGISTER_CLIENTE | jq -e '.id' > /dev/null 2>&1; then
    echo -e "${GREEN}✓ Cliente registrado exitosamente${NC}"
else
    echo -e "${RED}✗ Error al registrar cliente${NC}"
fi
echo ""

echo -e "${BLUE}4. Login con ADMIN...${NC}"
LOGIN_RESULT=$(curl -s -X POST $BASE_URL/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "username": "admin",
    "password": "admin123"
  }')

TOKEN=$(echo $LOGIN_RESULT | jq -r '.token')

if [ "$TOKEN" != "null" ] && [ -n "$TOKEN" ]; then
    echo -e "${GREEN}✓ Login exitoso${NC}"
    echo "Token: ${TOKEN:0:50}..."
else
    echo -e "${RED}✗ Error en login${NC}"
    echo $LOGIN_RESULT | jq
    exit 1
fi
echo ""

echo -e "${BLUE}5. Validando token...${NC}"
VALIDATE_RESULT=$(curl -s -X POST $BASE_URL/auth/validate \
  -H "Content-Type: application/json" \
  -d "{\"token\": \"$TOKEN\"}")

IS_VALID=$(echo $VALIDATE_RESULT | jq -r '.valid')

if [ "$IS_VALID" == "true" ]; then
    echo -e "${GREEN}✓ Token válido${NC}"
else
    echo -e "${RED}✗ Token inválido${NC}"
fi
echo ""

echo -e "${BLUE}6. Probando login con contraseña incorrecta...${NC}"
WRONG_PASSWORD=$(curl -s -X POST $BASE_URL/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "username": "admin",
    "password": "wrongpassword"
  }')

if echo $WRONG_PASSWORD | jq -e '.error' > /dev/null 2>&1; then
    echo -e "${GREEN}✓ Error detectado correctamente${NC}"
else
    echo -e "${RED}✗ Debería haber fallado${NC}"
fi
echo ""

echo -e "${GREEN}🎉 Pruebas completadas!${NC}"
```

**Ejecutar el script:**

```bash
chmod +x test-auth.sh
./test-auth.sh
```

## 🔍 Ver la Base de Datos

### Conectar a Turso (si tienes el CLI)

```bash
# Instalar Turso CLI
curl -sSfL https://get.tur.so/install.sh | bash

# Conectar a tu base de datos
turso db shell gestion-turnos-carp-mesa

# Ver usuarios
SELECT * FROM usuarios;

# Salir
.quit
```

### O usar SQL directo desde tu aplicación

Puedes agregar un endpoint temporal para ver usuarios (solo para desarrollo):

```java
@GetMapping("/debug/usuarios") 
public ResponseEntity<?> getAllUsers() {
    return ResponseEntity.ok(usuarioRepository.findAll());
}
```

## 📊 Respuestas HTTP

| Código | Significado | Cuándo ocurre |
|--------|-------------|---------------|
| 200 | OK | Login exitoso, validación exitosa |
| 201 | Created | Registro exitoso |
| 400 | Bad Request | Error de validación (username duplicado, etc) |
| 401 | Unauthorized | Credenciales incorrectas |
| 500 | Internal Server Error | Error del servidor |

## 🐛 Troubleshooting

### Error: "Connection refused"

```bash
# Verificar que el servicio esté corriendo
curl http://localhost:8081/actuator/health

# Si falla, revisar logs:
cd auth-service
mvn spring-boot:run
# Ver los logs en la consola
```

### Error: "Could not connect to database"

Verificar la configuración de Turso en `.env`:

```bash
cat .env | grep TURSO
```

### Ver logs detallados

```bash
# En el terminal donde ejecutaste mvn spring-boot:run
# Los logs aparecen en tiempo real

# O agregar logging en application.yml:
logging:
  level:
    com.reservas.auth: DEBUG
```

## 🎓 Ejercicios

1. **Registra 5 clientes diferentes**
2. **Intenta registrar un email duplicado** y verifica el error
3. **Haz login con cada usuario** y guarda sus tokens
4. **Valida todos los tokens** generados
5. **Intenta login con contraseñas incorrectas** para todos

## 📝 Notas Importantes

- Los tokens JWT expiran en 24 horas (86400000 ms)
- Las contraseñas se guardan hasheadas con BCrypt
- El rol se define al momento del registro
- Los usuarios pueden ser: CLIENTE, EMPLEADO, o ADMIN

## 🚀 Siguiente Paso

Una vez que todo funcione correctamente:

1. ✅ Registro funciona
2. ✅ Login genera JWT
3. ✅ Validación de tokens funciona
4. ✅ Roles se gestionan correctamente

**Continuar con Agenda Service** para gestión de reservas!
