# 🚀 Guía de Instalación para Desarrolladores JavaScript

Esta guía está diseñada para desarrolladores que vienen de JavaScript/Node.js y son nuevos en Java.

## 📦 Conceptos Equivalentes (JS → Java)

| JavaScript/Node.js | Java/Spring Boot | Descripción |
|-------------------|------------------|-------------|
| `npm` | `Maven (mvn)` | Gestor de dependencias |
| `package.json` | `pom.xml` | Archivo de configuración del proyecto |
| `node_modules/` | `target/` | Carpeta de dependencias/compilados |
| `npm install` | `mvn install` | Instalar dependencias |
| `npm run dev` | `mvn spring-boot:run` | Ejecutar en desarrollo |
| `npm test` | `mvn test` | Ejecutar tests |
| `.env` | `application.yml` + `.env` | Variables de entorno |
| Express.js | Spring Boot | Framework web |
| `require()`/`import` | `import` | Importar módulos |
| Clases ES6 | Clases Java | POO |

## 🔧 Instalación Paso a Paso

### 1. Instalar Java 17

```bash
# Ubuntu/Debian
sudo apt update
sudo apt install openjdk-17-jdk

# Verificar instalación
java -version
# Debe mostrar: openjdk version "17.x.x"

javac -version
# Debe mostrar: javac 17.x.x
```

**¿Qué es JDK?** Es como Node.js para JavaScript. Necesitas el JDK para compilar y ejecutar código Java.

### 2. Instalar Maven

```bash
# Ubuntu/Debian
sudo apt install maven

# Verificar
mvn -version
# Debe mostrar: Apache Maven 3.x.x
```

**¿Qué es Maven?** Es como npm para Node.js. Gestiona dependencias y compila tu proyecto.

### 3. Instalar Docker y Docker Compose

```bash
# Ubuntu/Debian
sudo apt install docker.io docker-compose

# Agregar tu usuario al grupo docker (para no usar sudo)
sudo usermod -aG docker $USER

# Cerrar y abrir sesión, o ejecutar:
newgrp docker

# Verificar
docker --version
docker-compose --version
```

**¿Para qué Docker?** Para correr Redis y RabbitMQ sin instalarlos directamente.

### 4. Herramientas Útiles

```bash
# curl (para probar APIs)
sudo apt install curl

# jq (para formatear JSON)
sudo apt install jq

# httpie (alternativa a curl, más amigable)
sudo apt install httpie
```

## 🎯 Primeros Pasos con el Proyecto

### 1. Verificar Requisitos

```bash
cd ~/Documentos/reservas-gestionturnos

# Verificar Java
java -version

# Verificar Maven
mvn -version

# Verificar Docker
docker --version
```

### 2. Instalar Dependencias del Proyecto

```bash
# Esto es como "npm install" pero para Java
# Descarga todas las dependencias definidas en pom.xml
mvn clean install -DskipTests

# Explicación:
# clean     = Limpia compilaciones anteriores (como rm -rf node_modules)
# install   = Descarga dependencias y compila
# -DskipTests = No ejecutar tests (por ahora)
```

**Primera vez: puede tardar 5-10 minutos** mientras descarga todas las dependencias.

### 3. Levantar Infraestructura (Redis y RabbitMQ)

```bash
# Esto es como "docker-compose up" en Node.js
docker-compose up -d redis rabbitmq

# Ver que estén corriendo
docker-compose ps

# Ver logs
docker-compose logs -f
```

### 4. Ejecutar Auth Service

```bash
# Opción 1: Con Maven (recomendado para desarrollo)
cd auth-service
mvn spring-boot:run

# Opción 2: Con el script
cd ..
./scripts/start.sh
```

## 🐛 Solución de Problemas Comunes

### Error: "JAVA_HOME not set"

```bash
# Encontrar donde está instalado Java
sudo update-alternatives --config java

# Copiar el path (ejemplo: /usr/lib/jvm/java-17-openjdk-amd64)
# Agregar a ~/.bashrc o ~/.zshrc:
export JAVA_HOME=/usr/lib/jvm/java-17-openjdk-amd64
export PATH=$JAVA_HOME/bin:$PATH

# Recargar
source ~/.bashrc
```

### Error: "Permission denied" con Docker

```bash
# Agregar usuario al grupo docker
sudo usermod -aG docker $USER

# Cerrar sesión y volver a entrar
# O ejecutar:
newgrp docker
```

### Error: "Port already in use"

```bash
# Ver qué está usando el puerto 8081
lsof -i :8081

# Matar el proceso
kill -9 <PID>
```

### Error: "Cannot resolve dependencies"

```bash
# Limpiar caché de Maven
mvn clean
rm -rf ~/.m2/repository

# Volver a instalar
mvn clean install -DskipTests
```

## 📚 Comandos Maven Esenciales

```bash
# Limpiar proyecto (como rm -rf node_modules build)
mvn clean

# Compilar sin ejecutar tests
mvn compile

# Compilar y crear JAR
mvn package

# Instalar en repositorio local
mvn install

# Ejecutar aplicación
mvn spring-boot:run

# Ejecutar tests
mvn test

# Ver dependencias (como npm list)
mvn dependency:tree

# Actualizar dependencias
mvn versions:display-dependency-updates
```

## 🧪 Probar que Todo Funciona

### 1. Verificar que Eureka está corriendo

```bash
curl http://localhost:8761/actuator/health
# Debe responder: {"status":"UP"}
```

O abrir en navegador: http://localhost:8761

### 2. Verificar Auth Service

```bash
curl http://localhost:8081/actuator/health
# Debe responder: {"status":"UP"}
```

### 3. Registrar un usuario (cuando implementemos)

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

## 🆚 Diferencias Clave: JavaScript vs Java

### 1. Tipado

```javascript
// JavaScript (dinámico)
let nombre = "Carlos";
nombre = 123; // ✅ Válido

// Java (estático)
String nombre = "Carlos";
nombre = 123; // ❌ Error de compilación
```

### 2. Null Safety

```javascript
// JavaScript
let valor = null;
console.log(valor.length); // ❌ Runtime error

// Java
String valor = null;
System.out.println(valor.length()); // ❌ Compile error
```

### 3. Imports

```javascript
// JavaScript
import { Usuario } from './models/Usuario';

// Java
import com.reservas.auth.model.Usuario;
```

### 4. Funciones vs Métodos

```javascript
// JavaScript
function saludar(nombre) {
  return `Hola ${nombre}`;
}

// Java
public String saludar(String nombre) {
  return "Hola " + nombre;
}
```

### 5. Async/Await

```javascript
// JavaScript
async function getUser(id) {
  const response = await fetch(`/users/${id}`);
  return response.json();
}

// Java (con Spring)
public CompletableFuture<Usuario> getUser(Long id) {
  return CompletableFuture.supplyAsync(() -> {
    return usuarioRepository.findById(id);
  });
}

// O más simple (síncrono):
public Usuario getUser(Long id) {
  return usuarioRepository.findById(id).orElse(null);
}
```

## 🎓 Conceptos de Spring Boot para JS Developers

### 1. Annotations (Decoradores)

```javascript
// JavaScript (con decoradores experimentales)
@Controller
class UserController {
  @Get('/users')
  getUsers() {}
}

// Java (Spring Boot)
@RestController
public class UsuarioController {
  @GetMapping("/usuarios")
  public List<Usuario> getUsuarios() {}
}
```

### 2. Dependency Injection

```javascript
// JavaScript (manual)
const userService = new UserService();
const userController = new UserController(userService);

// Java (automático con Spring)
@Service
public class UsuarioService {}

@RestController
public class UsuarioController {
  @Autowired
  private UsuarioService usuarioService; // ✨ Inyectado automáticamente
}
```

### 3. Configuration

```javascript
// JavaScript (Express)
const app = express();
app.use(cors());
app.use(express.json());

// Java (Spring Boot)
@Configuration
public class WebConfig {
  @Bean
  public CorsFilter corsFilter() {}
}
```

## 🔥 Hot Reload (Como nodemon)

Spring Boot no tiene hot reload por defecto, pero puedes agregarlo:

```bash
# Agregar en pom.xml (ya está en el proyecto):
<dependency>
  <groupId>org.springframework.boot</groupId>
  <artifactId>spring-boot-devtools</artifactId>
</dependency>

# Ahora los cambios se recargan automáticamente
```

## 📝 Estructura de Archivos

```
auth-service/
├── pom.xml                 # Como package.json
├── src/
│   ├── main/
│   │   ├── java/           # Tu código fuente
│   │   │   └── com/reservas/auth/
│   │   │       ├── AuthServiceApplication.java  # Como index.js/server.js
│   │   │       ├── controller/                  # Como routes/
│   │   │       ├── service/                     # Como services/
│   │   │       ├── model/                       # Como models/
│   │   │       └── repository/                  # Como DAOs/database/
│   │   └── resources/
│   │       └── application.yml  # Como .env + config
│   └── test/               # Tests
└── target/                 # Como node_modules/ + build/
```

## 🎯 Workflow de Desarrollo

```bash
# 1. Hacer cambios en el código

# 2. Compilar y ejecutar
mvn spring-boot:run

# O si ya está corriendo con devtools, se recarga solo

# 3. Probar con curl
curl http://localhost:8081/api/endpoint

# 4. Ver logs
# Los logs aparecen en la consola donde ejecutaste mvn spring-boot:run

# 5. Hacer commit
git add .
git commit -m "feat(auth): implementar registro"
```

## 🚀 Siguiente Paso

Una vez que tengas todo instalado, continuaremos con:

1. ✅ Implementar modelo de Usuario
2. ✅ Crear servicio de JWT
3. ✅ Implementar registro de usuarios
4. ✅ Implementar login
5. ✅ Probar todo con curl

¿Listo para empezar? 🎉
