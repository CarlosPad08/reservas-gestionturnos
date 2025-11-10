# Guía de Contribución

¡Gracias por tu interés en contribuir al Sistema de Reservas y Gestión de Turnos! 🎉

## Tabla de Contenidos
1. [Código de Conducta](#código-de-conducta)
2. [¿Cómo puedo contribuir?](#cómo-puedo-contribuir)
3. [Proceso de Desarrollo](#proceso-de-desarrollo)
4. [Estándares de Código](#estándares-de-código)
5. [Mensajes de Commit](#mensajes-de-commit)
6. [Pull Requests](#pull-requests)
7. [Reportar Bugs](#reportar-bugs)
8. [Solicitar Features](#solicitar-features)

## Código de Conducta

Este proyecto se adhiere a un código de conducta. Al participar, se espera que mantengas este código. Por favor reporta comportamiento inaceptable a carlospad08@example.com.

### Nuestros Estándares

**Comportamientos que contribuyen a crear un ambiente positivo:**
- Usar lenguaje inclusivo y acogedor
- Respetar diferentes puntos de vista y experiencias
- Aceptar críticas constructivas con gracia
- Enfocarse en lo mejor para la comunidad
- Mostrar empatía hacia otros miembros

**Comportamientos inaceptables:**
- Uso de lenguaje o imágenes sexualizadas
- Trolling, comentarios insultantes o ataques personales
- Acoso público o privado
- Publicar información privada de otros sin permiso
- Otras conductas no profesionales

## ¿Cómo puedo contribuir?

### 1. Reportar Bugs

Los bugs se trackean como [GitHub issues](https://github.com/CarlosPad08/reservas-gestionturnos/issues). Crea un issue y proporciona:

- **Título claro y descriptivo**
- **Pasos para reproducir** el problema
- **Comportamiento esperado** vs **comportamiento actual**
- **Screenshots** si es aplicable
- **Versión** del proyecto y entorno (OS, Java version, etc.)

**Ejemplo de Issue de Bug:**
```markdown
## Bug: Error al crear reserva con fecha pasada

**Descripción:**
El sistema permite crear reservas con fechas pasadas

**Pasos para reproducir:**
1. Login como cliente
2. POST /api/agenda/reservas con fecha: "2023-01-01"
3. Observar que se crea la reserva

**Comportamiento esperado:**
Debería retornar error 400 con mensaje "La fecha debe ser futura"

**Comportamiento actual:**
Retorna 201 Created

**Entorno:**
- OS: Ubuntu 22.04
- Java: 17.0.8
- Branch: main
- Commit: abc123
```

### 2. Solicitar Features

Las solicitudes de features también se manejan como issues. Incluye:

- **Descripción clara** de la feature
- **Justificación** (¿por qué es necesaria?)
- **Casos de uso** específicos
- **Propuesta de implementación** si tienes ideas

**Ejemplo de Issue de Feature:**
```markdown
## Feature Request: Filtro de búsqueda avanzado en agenda

**Descripción:**
Permitir filtrar reservas por múltiples criterios simultáneamente

**Justificación:**
Los administradores necesitan buscar reservas específicas rápidamente

**Casos de uso:**
1. Buscar todas las reservas del servicio "Corte de cabello" del mes actual
2. Filtrar reservas canceladas de un cliente específico

**Propuesta:**
Agregar query params a GET /api/agenda/reservas:
- ?servicio=1&estado=ACTIVA&desde=2025-11-01&hasta=2025-11-30
```

### 3. Contribuir con Código

#### Primeros Pasos

1. **Fork** el repositorio
2. **Clona** tu fork localmente
   ```bash
   git clone https://github.com/TU_USUARIO/reservas-gestionturnos.git
   cd reservas-gestionturnos
   ```
3. **Configura** el repositorio upstream
   ```bash
   git remote add upstream https://github.com/CarlosPad08/reservas-gestionturnos.git
   ```
4. **Crea una rama** para tu feature/fix
   ```bash
   git checkout -b feature/nombre-descriptivo
   # o
   git checkout -b fix/descripcion-del-bug
   ```

#### Durante el Desarrollo

1. **Mantén tu rama actualizada**
   ```bash
   git fetch upstream
   git rebase upstream/main
   ```

2. **Haz commits frecuentes** con mensajes descriptivos
   ```bash
   git add .
   git commit -m "feat(agenda): agregar validación de fecha futura"
   ```

3. **Escribe tests** para tu código
   ```bash
   mvn test
   ```

4. **Verifica el estilo de código**
   ```bash
   mvn checkstyle:check
   ```

## Proceso de Desarrollo

### Setup del Entorno de Desarrollo

1. **Instalar herramientas**
   ```bash
   # Verificar Java 17+
   java -version
   
   # Verificar Maven
   mvn -version
   
   # Verificar Docker
   docker --version
   ```

2. **Clonar y configurar**
   ```bash
   git clone https://github.com/TU_USUARIO/reservas-gestionturnos.git
   cd reservas-gestionturnos
   cp .env.example .env
   ```

3. **Levantar infraestructura**
   ```bash
   docker-compose up -d redis rabbitmq
   ```

4. **Compilar proyecto**
   ```bash
   mvn clean install
   ```

5. **Ejecutar tests**
   ```bash
   mvn test
   ```

### Estructura de Ramas

- `main` - Rama principal, siempre estable
- `develop` - Rama de desarrollo
- `feature/*` - Nuevas features
- `fix/*` - Corrección de bugs
- `hotfix/*` - Fixes urgentes para producción
- `release/*` - Preparación de releases

### Workflow de Git

Usamos **Git Flow** modificado:

```
main (producción)
  └── develop
       ├── feature/nueva-funcionalidad
       ├── fix/correccion-bug
       └── release/v1.1.0
```

## Estándares de Código

### Java

#### Naming Conventions

```java
// Clases: PascalCase
public class ReservaService { }

// Métodos y variables: camelCase
public void crearReserva() { }
private String clienteNombre;

// Constantes: UPPER_SNAKE_CASE
private static final int MAX_RESERVAS_POR_DIA = 10;

// Interfaces: prefijo "I" es opcional
public interface ReservaRepository { }
```

#### Estructura de Clases

```java
@Service
@RequiredArgsConstructor
public class ReservaService {
    
    // 1. Constantes
    private static final Logger log = LoggerFactory.getLogger(ReservaService.class);
    
    // 2. Dependencias inyectadas
    private final ReservaRepository reservaRepository;
    private final NotificacionService notificacionService;
    
    // 3. Métodos públicos
    public ReservaDTO crearReserva(CrearReservaRequest request) {
        // Validaciones
        validarFecha(request.getFecha());
        
        // Lógica de negocio
        Reserva reserva = mapearYGuardar(request);
        
        // Efectos secundarios
        notificacionService.enviarConfirmacion(reserva);
        
        return mapearADTO(reserva);
    }
    
    // 4. Métodos privados
    private void validarFecha(LocalDate fecha) {
        if (fecha.isBefore(LocalDate.now())) {
            throw new ValidationException("La fecha debe ser futura");
        }
    }
}
```

#### Javadoc

```java
/**
 * Crea una nueva reserva en el sistema.
 *
 * @param request datos de la reserva a crear
 * @return DTO con la información de la reserva creada
 * @throws ValidationException si los datos son inválidos
 * @throws ResourceNotFoundException si el servicio no existe
 */
public ReservaDTO crearReserva(CrearReservaRequest request) {
    // ...
}
```

#### Manejo de Excepciones

```java
// Usar excepciones específicas
public class ReservaNotFoundException extends RuntimeException {
    public ReservaNotFoundException(Long id) {
        super("Reserva no encontrada: " + id);
    }
}

// No capturar excepciones genéricas
// ❌ Evitar
try {
    // ...
} catch (Exception e) {
    log.error("Error", e);
}

// ✅ Preferir
try {
    // ...
} catch (DataAccessException e) {
    log.error("Error al acceder a la base de datos", e);
    throw new ServiceException("Error al crear reserva", e);
}
```

### REST API

#### Naming de Endpoints

```
GET    /api/agenda/reservas           - Listar reservas
GET    /api/agenda/reservas/{id}      - Obtener reserva
POST   /api/agenda/reservas           - Crear reserva
PUT    /api/agenda/reservas/{id}      - Actualizar reserva completa
PATCH  /api/agenda/reservas/{id}      - Actualizar reserva parcial
DELETE /api/agenda/reservas/{id}      - Eliminar reserva
```

#### Respuestas HTTP

```java
// 200 OK - Éxito con body
return ResponseEntity.ok(reservaDTO);

// 201 Created - Recurso creado
return ResponseEntity
    .created(URI.create("/api/agenda/reservas/" + id))
    .body(reservaDTO);

// 204 No Content - Éxito sin body
return ResponseEntity.noContent().build();

// 400 Bad Request - Error de validación
return ResponseEntity.badRequest()
    .body(new ErrorResponse("Fecha inválida"));

// 404 Not Found - Recurso no encontrado
return ResponseEntity.notFound().build();

// 500 Internal Server Error - Error del servidor
return ResponseEntity.status(500)
    .body(new ErrorResponse("Error interno"));
```

### Tests

#### Naming de Tests

```java
@Test
void crearReserva_conFechaValida_retornaReservaCreada() {
    // Arrange
    CrearReservaRequest request = new CrearReservaRequest();
    request.setFecha(LocalDate.now().plusDays(1));
    
    // Act
    ReservaDTO result = reservaService.crearReserva(request);
    
    // Assert
    assertThat(result).isNotNull();
    assertThat(result.getId()).isPositive();
}

@Test
void crearReserva_conFechaPasada_lanzaValidationException() {
    // Arrange
    CrearReservaRequest request = new CrearReservaRequest();
    request.setFecha(LocalDate.now().minusDays(1));
    
    // Act & Assert
    assertThatThrownBy(() -> reservaService.crearReserva(request))
        .isInstanceOf(ValidationException.class)
        .hasMessageContaining("fecha debe ser futura");
}
```

#### Cobertura de Tests

- **Mínimo requerido**: 80% de cobertura
- **Tests unitarios**: Para lógica de negocio
- **Tests de integración**: Para endpoints REST
- **Tests de contrato**: Para comunicación entre servicios

```bash
# Generar reporte de cobertura
mvn test jacoco:report

# Ver reporte en
open target/site/jacoco/index.html
```

## Mensajes de Commit

Seguimos [Conventional Commits](https://www.conventionalcommits.org/):

### Formato

```
<tipo>(<scope>): <descripción>

[cuerpo opcional]

[footer opcional]
```

### Tipos

- `feat`: Nueva feature
- `fix`: Corrección de bug
- `docs`: Cambios en documentación
- `style`: Cambios de formato (no afectan el código)
- `refactor`: Refactorización de código
- `perf`: Mejoras de performance
- `test`: Agregar o modificar tests
- `chore`: Tareas de mantenimiento
- `ci`: Cambios en CI/CD

### Ejemplos

```bash
# Feature nueva
git commit -m "feat(agenda): agregar endpoint para buscar disponibilidad"

# Bug fix
git commit -m "fix(auth): corregir validación de token expirado"

# Documentación
git commit -m "docs(readme): actualizar instrucciones de instalación"

# Breaking change
git commit -m "feat(api)!: cambiar formato de respuesta de reservas

BREAKING CHANGE: El campo 'date' ahora se llama 'fecha'"

# Multiple scopes
git commit -m "fix(agenda,pagos): corregir sincronización de estados"
```

## Pull Requests

### Checklist antes de crear PR

- [ ] El código compila sin errores
- [ ] Todos los tests pasan
- [ ] Se agregaron tests para el nuevo código
- [ ] La cobertura de tests no disminuyó
- [ ] Se actualizó la documentación si es necesario
- [ ] El código sigue los estándares del proyecto
- [ ] Los commits siguen Conventional Commits
- [ ] La rama está actualizada con `main`

### Título del PR

```
feat(agenda): agregar filtrado avanzado de reservas
fix(auth): corregir fuga de memoria en generación de JWT
docs: actualizar guía de despliegue con Kubernetes
```

### Descripción del PR

```markdown
## Descripción
Agrega endpoint para filtrar reservas por múltiples criterios

## Tipo de cambio
- [x] Nueva feature
- [ ] Bug fix
- [ ] Breaking change
- [ ] Documentación

## ¿Cómo se ha probado?
- [x] Tests unitarios
- [x] Tests de integración
- [x] Pruebas manuales

## Checklist
- [x] Mi código sigue los estándares del proyecto
- [x] He realizado self-review de mi código
- [x] He comentado código complejo
- [x] He actualizado la documentación
- [x] Mis cambios no generan warnings
- [x] He agregado tests que prueban mi fix/feature
- [x] Todos los tests pasan localmente

## Screenshots (si aplica)
![filtro-avanzado](https://...)

## Issues relacionados
Closes #123
Related to #124
```

### Proceso de Review

1. **Autor**: Crea el PR con descripción completa
2. **CI**: Los checks automáticos deben pasar
3. **Reviewers**: Al menos 1 aprobación requerida
4. **Autor**: Responder a comentarios y hacer cambios
5. **Merge**: Squash and merge a `main`

### Criterios de Aprobación

✅ **Aprobar** si:
- El código es limpio y legible
- Los tests son adecuados
- La documentación está actualizada
- No hay problemas obvios

❌ **Request changes** si:
- Hay bugs evidentes
- Falta cobertura de tests
- No sigue los estándares
- Hay problemas de seguridad

💬 **Comment** si:
- Son sugerencias opcionales
- Preguntas de clarificación
- Comentarios menores

## Reportar Bugs

### Información Necesaria

Cuando reportes un bug, incluye:

1. **Versión** del proyecto
2. **Entorno** (OS, Java version, Docker version)
3. **Pasos para reproducir**
4. **Comportamiento esperado**
5. **Comportamiento actual**
6. **Logs** relevantes
7. **Screenshots** si es aplicable

### Template de Bug Report

```markdown
**Describe el bug**
Descripción clara y concisa del problema

**Para Reproducir**
Pasos para reproducir el comportamiento:
1. Ir a '...'
2. Hacer click en '....'
3. Scroll down hasta '....'
4. Ver error

**Comportamiento esperado**
Lo que esperabas que sucediera

**Screenshots**
Si es aplicable, agregar screenshots

**Entorno:**
 - OS: [e.g. Ubuntu 22.04]
 - Java Version: [e.g. 17.0.8]
 - Docker Version: [e.g. 24.0.5]
 - Branch/Commit: [e.g. main/abc123]

**Logs**
```
Pegar logs relevantes aquí
```

**Contexto adicional**
Cualquier otra información relevante
```

## Solicitar Features

### Information Necesaria

1. **Problema** que resuelve
2. **Casos de uso** específicos
3. **Propuesta de solución**
4. **Alternativas consideradas**
5. **Impacto** en el sistema

### Template de Feature Request

```markdown
**¿Tu feature request está relacionado a un problema?**
Descripción clara del problema. Ej. "Siempre me frustra cuando [...]"

**Describe la solución que te gustaría**
Descripción clara de lo que quieres que suceda

**Describe alternativas que has considerado**
Otras soluciones o features que consideraste

**Contexto adicional**
Screenshots, mockups, ejemplos de otros sistemas

**Casos de uso**
1. Como [rol], quiero [acción] para [beneficio]
2. Como [rol], necesito [funcionalidad] porque [razón]
```

## Preguntas Frecuentes

### ¿Cómo empiezo a contribuir?

1. Revisa los [issues etiquetados como "good first issue"](https://github.com/CarlosPad08/reservas-gestionturnos/issues?q=is%3Aissue+is%3Aopen+label%3A%22good+first+issue%22)
2. Comenta en el issue que quieres trabajar en él
3. Espera confirmación antes de empezar
4. Sigue el proceso de desarrollo

### ¿Cuánto tiempo toma el review de un PR?

Generalmente 1-3 días laborables. Si pasan más de 5 días, comenta en el PR.

### ¿Puedo trabajar en features grandes?

Sí, pero primero:
1. Crea un issue describiendo la feature
2. Discute el approach con los maintainers
3. Divide el trabajo en PRs más pequeños
4. Crea un tracking issue para el progreso

### ¿Necesito firmar un CLA?

No, este proyecto no requiere CLA.

## Contacto

- **Email**: carlospad08@example.com
- **GitHub Issues**: [Crear Issue](https://github.com/CarlosPad08/reservas-gestionturnos/issues/new)
- **Discussions**: [GitHub Discussions](https://github.com/CarlosPad08/reservas-gestionturnos/discussions)

## Reconocimientos

¡Gracias a todos los contribuidores! 🙏

<!-- readme: contributors -start -->
<!-- readme: contributors -end -->

---

¡Esperamos tu contribución! 🚀
