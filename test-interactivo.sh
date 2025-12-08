#!/bin/bash

# Test Interactivo del Sistema de Reservas
# Pide datos al usuario para evitar duplicados

set -e

# Colores
GREEN='\033[0;32m'
BLUE='\033[0;34m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
PURPLE='\033[0;35m'
NC='\033[0m'

clear

echo -e "${PURPLE}"
echo "╔════════════════════════════════════════════════════════════════╗"
echo "║                                                                ║"
echo "║        🧪 TEST INTERACTIVO - SISTEMA DE RESERVAS 🧪          ║"
echo "║                                                                ║"
echo "║     Sistema de Gestión de Reservas y Turnos                   ║"
echo "║     Microservicios con Spring Boot + Gateway + JWT            ║"
echo "║                                                                ║"
echo "╚════════════════════════════════════════════════════════════════╝"
echo -e "${NC}"
echo ""

# Función para mostrar un paso
function paso() {
    echo ""
    echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${BLUE}📍 PASO $1: $2${NC}"
    echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""
}

function success() {
    echo -e "${GREEN}✓ $1${NC}"
}

function error() {
    echo -e "${RED}✗ $1${NC}"
}

function info() {
    echo -e "${YELLOW}ℹ $1${NC}"
}

# URLs de los servicios
AUTH_URL="http://localhost:8081"
AGENDA_URL="http://localhost:8082"
PAGOS_URL="http://localhost:8083"
NOTIF_URL="http://localhost:8084"
EMAIL_NOTIF="gestinfermin@gmail.com"

# ============================================================================
# VERIFICAR QUE LOS SERVICIOS ESTÉN UP
# ============================================================================
echo -e "${YELLOW}Verificando que los servicios estén corriendo...${NC}"
echo ""

for SERVICE in "Auth:8081" "Agenda:8082" "Pagos:8083" "Notificaciones:8084"; do
    NAME=$(echo $SERVICE | cut -d: -f1)
    PORT=$(echo $SERVICE | cut -d: -f2)
    
    STATUS=$(curl -s http://localhost:$PORT/actuator/health 2>/dev/null | jq -r '.status // "DOWN"')
    
    if [ "$STATUS" = "UP" ]; then
        echo -e "  ${GREEN}✓${NC} $NAME Service (puerto $PORT): UP"
    else
        echo -e "  ${RED}✗${NC} $NAME Service (puerto $PORT): DOWN"
        error "El servicio $NAME no está corriendo en el puerto $PORT"
        echo ""
        info "Por favor ejecuta primero: ./iniciar-servicios.sh"
        exit 1
    fi
done

echo ""
success "Todos los servicios están UP y listos"
echo ""
sleep 2

# ============================================================================
# PASO 1: RECOPILAR DATOS DEL USUARIO
# ============================================================================
paso "1" "Datos del Usuario"

echo -e "${CYAN}Ingresa los datos para crear tu cuenta:${NC}"
echo ""

read -p "Username (sin espacios): " USERNAME
while [ -z "$USERNAME" ]; do
    echo -e "${RED}El username no puede estar vacío${NC}"
    read -p "Username (sin espacios): " USERNAME
done

read -sp "Password: " PASSWORD
echo ""
while [ -z "$PASSWORD" ]; do
    echo -e "${RED}El password no puede estar vacío${NC}"
    read -sp "Password: " PASSWORD
    echo ""
done

read -p "Email: " EMAIL
while [ -z "$EMAIL" ]; do
    echo -e "${RED}El email no puede estar vacío${NC}"
    read -p "Email: " EMAIL
done

read -p "Nombre completo: " NOMBRE
while [ -z "$NOMBRE" ]; do
    echo -e "${RED}El nombre no puede estar vacío${NC}"
    read -p "Nombre completo: " NOMBRE
done

echo ""
echo -e "${CYAN}Selecciona el rol:${NC}"
echo "  1) CLIENTE"
echo "  2) EMPLEADO"
echo "  3) ADMIN"
read -p "Opción (1-3): " ROL_OPCION

case $ROL_OPCION in
    1) ROL="CLIENTE" ;;
    2) ROL="EMPLEADO" ;;
    3) ROL="ADMIN" ;;
    *) ROL="CLIENTE" ;;
esac

echo ""
info "Se creará usuario con rol: $ROL"
echo ""
sleep 1

# ============================================================================
# PASO 2: REGISTRO
# ============================================================================
paso "2" "Registro de Usuario"

REGISTER=$(curl -s -X POST $AUTH_URL/api/auth/register \
  -H "Content-Type: application/json" \
  -d "{
    \"username\": \"$USERNAME\",
    \"password\": \"$PASSWORD\",
    \"email\": \"$EMAIL\",
    \"rol\": \"$ROL\"
  }")

USER_ID=$(echo "$REGISTER" | jq -r '.id // empty')

if [ -z "$USER_ID" ]; then
    ERROR_MSG=$(echo "$REGISTER" | jq -r '.error // "Error desconocido"')
    error "Error al crear usuario: $ERROR_MSG"
    echo ""
    
    # Preguntar si quiere usar un usuario existente
    read -p "¿Quieres usar un usuario existente? (s/n): " USAR_EXISTENTE
    
    if [ "$USAR_EXISTENTE" = "s" ] || [ "$USAR_EXISTENTE" = "S" ]; then
        read -p "Username existente: " USERNAME
        read -sp "Password: " PASSWORD
        echo ""
    else
        exit 1
    fi
else
    success "Usuario creado exitosamente"
    echo ""
    echo "$REGISTER" | jq '{id, username, email, rol}'
    echo ""
fi

sleep 1

# ============================================================================
# PASO 3: LOGIN
# ============================================================================
paso "3" "Login"

LOGIN=$(curl -s -X POST $AUTH_URL/api/auth/login \
  -H "Content-Type: application/json" \
  -d "{
    \"username\": \"$USERNAME\",
    \"password\": \"$PASSWORD\"
  }")

TOKEN=$(echo "$LOGIN" | jq -r '.token // empty')

if [ -z "$TOKEN" ]; then
    ERROR_MSG=$(echo "$LOGIN" | jq -r '.error // "Error desconocido"')
    error "Error en login: $ERROR_MSG"
    exit 1
fi

success "Login exitoso"
echo "Token JWT: ${TOKEN:0:50}..."
echo ""
sleep 1

# ============================================================================
# PASO 4: CONSULTAR SERVICIOS
# ============================================================================
paso "4" "Servicios Disponibles"

SERVICIOS=$(curl -s -H "Authorization: Bearer $TOKEN" $AGENDA_URL/api/servicios)
NUM_SERVICIOS=$(echo "$SERVICIOS" | jq 'length')

if [ "$NUM_SERVICIOS" -eq 0 ]; then
    info "No hay servicios disponibles, creando uno de ejemplo..."
    
    NUEVO_SERVICIO=$(curl -s -X POST $AGENDA_URL/api/servicios \
      -H "Authorization: Bearer $TOKEN" \
      -H "Content-Type: application/json" \
      -d '{
        "nombre": "Corte de Cabello",
        "descripcion": "Corte profesional con estilizado",
        "duracionMinutos": 45,
        "precio": 25.00
      }')
    
    SERVICIOS="[$NUEVO_SERVICIO]"
    NUM_SERVICIOS=1
fi

success "$NUM_SERVICIOS servicios disponibles"
echo ""
echo "$SERVICIOS" | jq '.[] | {id, nombre, precio, duracionMinutos}'
echo ""

# Seleccionar servicio
if [ "$NUM_SERVICIOS" -eq 1 ]; then
    SERVICIO_ID=$(echo "$SERVICIOS" | jq -r '.[0].id')
    SERVICIO_NOMBRE=$(echo "$SERVICIOS" | jq -r '.[0].nombre')
    SERVICIO_PRECIO=$(echo "$SERVICIOS" | jq -r '.[0].precio')
    info "Servicio seleccionado automáticamente: $SERVICIO_NOMBRE"
else
    read -p "Selecciona el ID del servicio que deseas reservar: " SERVICIO_ID
    SERVICIO_NOMBRE=$(echo "$SERVICIOS" | jq -r ".[] | select(.id==$SERVICIO_ID) | .nombre")
    SERVICIO_PRECIO=$(echo "$SERVICIOS" | jq -r ".[] | select(.id==$SERVICIO_ID) | .precio")
fi

echo ""
sleep 1

# ============================================================================
# PASO 5: CREAR RESERVA
# ============================================================================
paso "5" "Crear Reserva"

echo "Servicio: $SERVICIO_NOMBRE (\$$SERVICIO_PRECIO)"
echo ""
echo "Ingresa la fecha y hora de la reserva:"
read -p "Fecha (YYYY-MM-DD) [ejemplo: 2025-12-10]: " FECHA_RESERVA
read -p "Hora (HH:MM) [ejemplo: 14:30]: " HORA_RESERVA

DATETIME_RESERVA="${FECHA_RESERVA}T${HORA_RESERVA}:00"

echo ""
info "Creando reserva para: $DATETIME_RESERVA"
echo ""

RESERVA=$(curl -s -X POST $AGENDA_URL/api/reservas \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d "{
    \"servicioId\": $SERVICIO_ID,
    \"clienteNombre\": \"$NOMBRE\",
    \"clienteEmail\": \"$EMAIL_NOTIF\",
    \"inicio\": \"$DATETIME_RESERVA\"
  }")

RESERVA_ID=$(echo "$RESERVA" | jq -r '.id // empty')
RESERVA_CODIGO=$(echo "$RESERVA" | jq -r '.codigo // empty')

if [ -z "$RESERVA_ID" ]; then
    error "Error al crear reserva"
    echo "$RESERVA" | jq
    exit 1
fi

success "Reserva creada exitosamente"
echo ""
echo "$RESERVA" | jq '{id, codigo, servicioNombre, inicio, estado}'
echo ""
sleep 2

info "Esperando notificación por email..."
sleep 3

# ============================================================================
# PASO 6: PROCESAR PAGO
# ============================================================================
paso "6" "Procesar Pago"

echo "Monto a pagar: \$$SERVICIO_PRECIO"
echo ""
echo "Métodos de pago disponibles:"
echo "  1) EFECTIVO"
echo "  2) TARJETA_CREDITO"
echo "  3) TARJETA_DEBITO"
echo "  4) TRANSFERENCIA"
echo "  5) PAYPAL"
echo "  6) MERCADO_PAGO"
read -p "Selecciona método de pago (1-6): " METODO_OPCION

case $METODO_OPCION in
    1) METODO="EFECTIVO" ;;
    2) METODO="TARJETA_CREDITO" ;;
    3) METODO="TARJETA_DEBITO" ;;
    4) METODO="TRANSFERENCIA" ;;
    5) METODO="PAYPAL" ;;
    6) METODO="MERCADO_PAGO" ;;
    *) METODO="TARJETA_CREDITO" ;;
esac

echo ""
info "Procesando pago con $METODO..."
echo ""

PAGO=$(curl -s -X POST $PAGOS_URL/api/pagos/procesar \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d "{
    \"reservaId\": $RESERVA_ID,
    \"monto\": $SERVICIO_PRECIO,
    \"metodoPago\": \"$METODO\",
    \"clienteEmail\": \"$EMAIL_NOTIF\",
    \"clienteNombre\": \"$NOMBRE\",
    \"descripcion\": \"Pago reserva $RESERVA_CODIGO\"
  }")

PAGO_ID=$(echo "$PAGO" | jq -r '.id')
PAGO_ESTADO=$(echo "$PAGO" | jq -r '.estado')
PAGO_REF=$(echo "$PAGO" | jq -r '.referenciaPago')

# Si falla, reintentar
if [ "$PAGO_ESTADO" = "FALLIDO" ]; then
    error "Pago falló (simulación de 5% de fallos)"
    echo ""
    info "Reintentando con método EFECTIVO..."
    
    PAGO=$(curl -s -X POST $PAGOS_URL/api/pagos/procesar \
      -H "Authorization: Bearer $TOKEN" \
      -H "Content-Type: application/json" \
      -d "{
        \"reservaId\": $RESERVA_ID,
        \"monto\": $SERVICIO_PRECIO,
        \"metodoPago\": \"EFECTIVO\",
        \"clienteEmail\": \"$EMAIL_NOTIF\",
        \"clienteNombre\": \"$NOMBRE\",
        \"descripcion\": \"Pago reserva $RESERVA_CODIGO (reintento)\"
      }")
    
    PAGO_ID=$(echo "$PAGO" | jq -r '.id')
    PAGO_ESTADO=$(echo "$PAGO" | jq -r '.estado')
    PAGO_REF=$(echo "$PAGO" | jq -r '.referenciaPago')
fi

if [ "$PAGO_ESTADO" = "EXITOSO" ]; then
    success "Pago procesado exitosamente"
    echo ""
    echo "$PAGO" | jq '{id, estado, monto, metodoPago, referenciaPago}'
else
    error "Error al procesar pago"
    exit 1
fi

echo ""
sleep 2

info "Esperando confirmación por email..."
sleep 3

# ============================================================================
# PASO 7: OPCIÓN DE REEMBOLSO
# ============================================================================
paso "7" "Reembolso (Opcional)"

read -p "¿Deseas solicitar un reembolso? (s/n): " SOLICITAR_REEMBOLSO

if [ "$SOLICITAR_REEMBOLSO" = "s" ] || [ "$SOLICITAR_REEMBOLSO" = "S" ]; then
    echo ""
    read -p "Motivo del reembolso: " MOTIVO_REEMBOLSO
    
    echo ""
    info "Procesando reembolso..."
    echo ""
    
    REEMBOLSO=$(curl -s -X POST $PAGOS_URL/api/pagos/reembolso \
      -H "Authorization: Bearer $TOKEN" \
      -H "Content-Type: application/json" \
      -d "{
        \"pagoId\": $PAGO_ID,
        \"motivo\": \"$MOTIVO_REEMBOLSO\"
      }")
    
    REEMBOLSO_ESTADO=$(echo "$REEMBOLSO" | jq -r '.estado')
    
    if [ "$REEMBOLSO_ESTADO" = "REEMBOLSADO" ]; then
        success "Reembolso procesado exitosamente"
        echo ""
        echo "$REEMBOLSO" | jq '{id, estado, motivoReembolso, reembolsadoAt}'
        echo ""
        sleep 2
        info "Esperando email de confirmación de reembolso..."
        sleep 3
    else
        error "Error al procesar reembolso"
    fi
else
    info "No se solicitó reembolso"
fi

echo ""

# ============================================================================
# PASO 8: RESUMEN FINAL
# ============================================================================
paso "8" "Notificaciones Enviadas"

NOTIFICACIONES=$(curl -s -H "Authorization: Bearer $TOKEN" \
  "$NOTIF_URL/api/notificaciones/destinatario/$EMAIL_NOTIF")

NUM_NOTIF=$(echo "$NOTIFICACIONES" | jq 'length')

success "Total de notificaciones: $NUM_NOTIF"
echo ""
echo "Últimas 3 notificaciones:"
echo "$NOTIFICACIONES" | jq '[-3:] | .[] | {asunto, estado, tipo, createdAt}'

echo ""
echo -e "${PURPLE}╔════════════════════════════════════════════════════════════════╗${NC}"
echo -e "${PURPLE}║                                                                ║${NC}"
echo -e "${PURPLE}║                  ✅ TEST COMPLETADO ✅                         ║${NC}"
echo -e "${PURPLE}║                                                                ║${NC}"
echo -e "${PURPLE}╚════════════════════════════════════════════════════════════════╝${NC}"
echo ""

echo -e "${GREEN}📊 RESUMEN:${NC}"
echo ""
echo -e "${CYAN}Usuario:${NC}"
echo "  • Username: $USERNAME"
echo "  • Email: $EMAIL"
echo "  • Rol: $ROL"
echo ""
echo -e "${CYAN}Reserva:${NC}"
echo "  • Código: $RESERVA_CODIGO"
echo "  • Servicio: $SERVICIO_NOMBRE"
echo "  • Fecha: $DATETIME_RESERVA"
echo ""
echo -e "${CYAN}Pago:${NC}"
echo "  • Referencia: $PAGO_REF"
echo "  • Método: $METODO"
echo "  • Monto: \$$SERVICIO_PRECIO"
echo "  • Estado: $PAGO_ESTADO"
echo ""
echo -e "${CYAN}Notificaciones:${NC}"
echo "  • Total enviadas: $NUM_NOTIF"
echo "  • Destinatario: $EMAIL_NOTIF"
echo ""
echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}📧 Revisa el email: $EMAIL_NOTIF${NC}"
echo -e "${GREEN}   Deberías tener emails de confirmación${NC}"
echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""
echo -e "${BLUE}🎉 Sistema funcionando correctamente!${NC}"
echo ""
