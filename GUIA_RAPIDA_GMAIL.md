# 📧 Guía Rápida: Configuración de Gmail y Prueba del Sistema

## 🎯 Objetivo
Configurar Gmail para envío de notificaciones y probar el flujo completo:
**Agenda Service → RabbitMQ → Notificaciones Service → Email**

---

## 📋 Paso 1: Configurar Gmail (5 minutos)

### Opción A: Script Automático (Recomendado)
```bash
cd /home/carp/Documentos/reservas-gestionturnos/notificaciones-service
./setup-gmail.sh
```

El script te guiará paso a paso.

### Opción B: Manual

#### 1.1 Habilitar Verificación en 2 Pasos
1. Ve a https://myaccount.google.com/security
2. Click en "Verificación en 2 pasos"
3. Sigue las instrucciones (necesitas tu teléfono)

#### 1.2 Generar Contraseña de Aplicación
1. Ve a https://myaccount.google.com/apppasswords
2. Selecciona:
   - **App:** Correo
   - **Dispositivo:** Otro (nombre personalizado)
3. Escribe: "Sistema de Reservas"
4. Click en **Generar**
5. **Copia la contraseña de 16 caracteres**

Ejemplo: `abcd efgh ijkl mnop`

#### 1.3 Crear archivo .env
```bash
cd /home/carp/Documentos/reservas-gestionturnos/notificaciones-service

cat > .env << EOF
MAIL_USERNAME=tu-email@gmail.com
MAIL_PASSWORD=abcd efgh ijkl mnop
MAIL_FROM=tu-email@gmail.com
EOF
```

⚠️ **Importante:** Reemplaza con tus datos reales.

---

## 🚀 Paso 2: Iniciar Notificaciones Service

```bash
cd /home/carp/Documentos/reservas-gestionturnos/notificaciones-service

# Detener instancia anterior si existe
pkill -f "notificaciones-service"

# Opción A: Con script (carga variables de .env)
./start-with-gmail.sh

# Opción B: Manual
export MAIL_USERNAME="tu-email@gmail.com"
export MAIL_PASSWORD="abcd efgh ijkl mnop"
java -jar target/notificaciones-service-1.0.0.jar > /tmp/notificaciones.log 2>&1 &
```

### Verificar que inició correctamente
```bash
# Esperar 10 segundos
sleep 10

# Ver health check
curl http://localhost:8084/actuator/health | jq .

# Ver logs
tail -f /tmp/notificaciones.log
```

**Buscar en logs:**
- ✅ `Started NotificacionesServiceApplication`
- ✅ `Created new connection: rabbitConnectionFactory`
- ✅ `Tomcat started on port 8084`

---

## 🧪 Paso 3: Probar el Sistema Completo

### Opción A: Script Automático (MUY RECOMENDADO) 🚀
```bash
cd /home/carp/Documentos/reservas-gestionturnos
./test-integracion-completa.sh
```

El script:
1. ✅ Verifica que todos los servicios estén corriendo
2. ✅ Te pide tu email
3. ✅ Crea un servicio de prueba
4. ✅ Crea una reserva (envía email de confirmación)
5. ✅ Verifica la notificación en BD
6. ✅ Cancela la reserva (envía email de cancelación)
7. ✅ Muestra estadísticas finales

### Opción B: Prueba Manual

#### 3.1 Crear Servicio
```bash
curl -X POST http://localhost:8082/api/servicios \
  -H "Content-Type: application/json" \
  -d '{
    "nombre": "Consulta Médica",
    "descripcion": "Consulta general",
    "duracionMinutos": 30,
    "precio": 50.00
  }'
```

#### 3.2 Crear Reserva (Envía Email)
```bash
curl -X POST http://localhost:8082/api/reservas \
  -H "Content-Type: application/json" \
  -d '{
    "servicioId": 1,
    "clienteNombre": "Tu Nombre",
    "clienteEmail": "TU-EMAIL@gmail.com",
    "inicio": "2025-12-10T14:00:00"
  }'
```

**¡IMPORTANTE!** Reemplaza `TU-EMAIL@gmail.com` con tu email real.

#### 3.3 Verificar Logs en Tiempo Real

**Terminal 1 - Agenda Service:**
```bash
tail -f /tmp/agenda.log | grep -i "evento publicado"
```
Deberías ver:
```
Evento publicado: reserva.creada - Reserva ID: 1, Email: tu-email@gmail.com
```

**Terminal 2 - Notificaciones Service:**
```bash
tail -f /tmp/notificaciones.log | grep -i "evento"
```
Deberías ver:
```
Evento de reserva recibido: reserva.creada para usuario tu-email@gmail.com
Email enviado exitosamente a: tu-email@gmail.com
Notificación 1 enviada exitosamente
```

#### 3.4 Verificar Email
1. Abre tu Gmail
2. Busca email de "Sistema de Reservas"
3. Deberías ver un email bonito con:
   - ✅ Título: "Reserva Confirmada"
   - ✅ Tu nombre
   - ✅ Servicio: Consulta Médica
   - ✅ Fecha y hora
   - ✅ Código de reserva

#### 3.5 Verificar Notificación en BD
```bash
curl http://localhost:8084/api/notificaciones/destinatario/TU-EMAIL@gmail.com | jq .
```

#### 3.6 Cancelar Reserva (Envía Otro Email)
```bash
curl -X PUT http://localhost:8082/api/reservas/1/cancelar
```

Revisa tu email nuevamente, deberías tener un segundo email de cancelación.

#### 3.7 Ver Estadísticas
```bash
curl http://localhost:8084/api/notificaciones/estadisticas | jq .
```

Deberías ver:
```json
{
  "enviados": 2,
  "fallidos": 0,
  "pendientes": 0,
  "total": 2
}
```

---

## 🎨 Panel de RabbitMQ

Puedes ver los mensajes en tiempo real:

1. Abre http://localhost:15672
2. Usuario: `guest` / Password: `guest`
3. Ve a "Queues and Streams"
4. Click en `notificaciones.reservas`
5. Verás los mensajes procesados

---

## 🐛 Solución de Problemas

### Email no llega

#### 1. Verificar credenciales
```bash
curl http://localhost:8084/actuator/health | jq .components.mail
```

Si ves `"status": "DOWN"`, las credenciales están mal.

**Solución:**
```bash
# Detener servicio
pkill -f "notificaciones-service"

# Verificar .env
cat notificaciones-service/.env

# Corregir si es necesario
nano notificaciones-service/.env

# Reiniciar
cd notificaciones-service
./start-with-gmail.sh
```

#### 2. Ver error específico
```bash
tail -100 /tmp/notificaciones.log | grep -i "error"
```

**Errores comunes:**
- `AuthenticationFailedException` → Contraseña incorrecta
- `MessagingException` → Problema de conexión SMTP
- `SMTPSendFailedException` → Email destino inválido

#### 3. Probar envío directo
```bash
# Prueba simple de SMTP
telnet smtp.gmail.com 587
```

### Evento no llega a Notificaciones

#### 1. Verificar que Agenda publicó
```bash
tail -50 /tmp/agenda.log | grep -i "evento publicado"
```

#### 2. Verificar RabbitMQ
```bash
curl -u guest:guest http://localhost:15672/api/queues/%2F/notificaciones.reservas | jq .
```

Busca: `"messages": 0` (todos consumidos es bueno)

#### 3. Verificar consumer
```bash
tail -50 /tmp/notificaciones.log | grep -i "evento.*recibido"
```

### Reserva falla al crearse

#### 1. Verificar formato JSON
El email debe estar en el request:
```json
{
  "servicioId": 1,
  "clienteNombre": "Nombre",
  "clienteEmail": "email@gmail.com",  // ← Obligatorio
  "inicio": "2025-12-10T14:00:00"
}
```

#### 2. Ver error específico
```bash
tail -50 /tmp/agenda.log | grep -i "error"
```

---

## ✅ Checklist de Verificación

Antes de reportar un problema, verifica:

- [ ] Gmail: Verificación en 2 pasos habilitada
- [ ] Gmail: Contraseña de aplicación generada
- [ ] Archivo .env creado con credenciales correctas
- [ ] Notificaciones Service iniciado con variables de entorno
- [ ] Health check de mail muestra `"status": "UP"`
- [ ] RabbitMQ corriendo en puerto 5672
- [ ] Agenda Service corriendo en puerto 8082
- [ ] Email destino es válido y existe
- [ ] Logs no muestran errores de autenticación

---

## 📚 Archivos Importantes

```
reservas-gestionturnos/
├── notificaciones-service/
│   ├── setup-gmail.sh              ← Script de configuración
│   ├── start-with-gmail.sh         ← Script de inicio
│   ├── .env                        ← Credenciales (NO subir a git)
│   └── .env.example                ← Plantilla
├── test-integracion-completa.sh    ← Prueba automática
└── INTEGRACION_RABBITMQ_COMPLETA.md ← Documentación detallada
```

---

## 🎉 Resultado Esperado

Si todo funciona correctamente:

1. ✅ Al crear reserva → Recibes email de confirmación en < 5 segundos
2. ✅ Email tiene diseño profesional HTML
3. ✅ Al cancelar reserva → Recibes email de cancelación
4. ✅ Notificaciones guardadas en BD
5. ✅ Logs muestran eventos publicados y consumidos
6. ✅ Estadísticas reflejan emails enviados

---

## 🚀 Próximos Pasos

Una vez que funcione:

1. **Probar con diferentes servicios y horarios**
2. **Verificar recordatorios 24h antes** (próxima feature)
3. **Integrar Auth Service** (email de bienvenida)
4. **Personalizar plantillas** de email según tu marca
5. **Configurar email corporativo** (no Gmail) para producción

---

## 📧 ¿Necesitas Ayuda?

### Comandos de Diagnóstico Rápido
```bash
# Estado de todos los servicios
echo "=== Eureka ===" && curl -s http://localhost:8761/actuator/health | jq .status
echo "=== Auth ===" && curl -s http://localhost:8081/actuator/health | jq .status
echo "=== Agenda ===" && curl -s http://localhost:8082/actuator/health | jq .status
echo "=== Notificaciones ===" && curl -s http://localhost:8084/actuator/health | jq .status

# Ver últimos errores
echo "=== Errores Agenda ===" && tail -20 /tmp/agenda.log | grep -i error
echo "=== Errores Notificaciones ===" && tail -20 /tmp/notificaciones.log | grep -i error

# Estadísticas
curl -s http://localhost:8084/api/notificaciones/estadisticas | jq .
```

---

**¡Listo! El sistema está completamente funcional y profesional. 🎉**

Ahora tienes:
- ✅ Notificaciones automáticas por email
- ✅ Integración event-driven con RabbitMQ
- ✅ Persistencia de historial
- ✅ Sistema de reintentos
- ✅ Plantillas HTML profesionales
