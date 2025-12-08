#!/bin/bash

# Script completo para preparar e iniciar el sistema
# Compila todos los servicios y los inicia en orden

set -e

echo "╔════════════════════════════════════════════════════════════════╗"
echo "║                                                                ║"
echo "║     🚀 PREPARACIÓN COMPLETA DEL SISTEMA - DEMO                ║"
echo "║                                                                ║"
echo "╚════════════════════════════════════════════════════════════════╝"
echo ""

BASE_DIR="/home/carp/Documentos/reservas-gestionturnos"

# Colores
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

# ============================================================================
# PASO 1: Verificar RabbitMQ
# ============================================================================
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "📍 PASO 1: Verificar RabbitMQ"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

if nc -z localhost 5672 2>/dev/null; then
    echo -e "${GREEN}✅ RabbitMQ está corriendo${NC}"
else
    echo -e "${YELLOW}⚠️  RabbitMQ no está corriendo${NC}"
    echo ""
    read -p "¿Quieres que intente iniciarlo? (s/n): " INICIAR_RABBIT
    
    if [ "$INICIAR_RABBIT" = "s" ] || [ "$INICIAR_RABBIT" = "S" ]; then
        echo "Iniciando RabbitMQ..."
        sudo systemctl start rabbitmq-server
        sleep 5
        
        if nc -z localhost 5672 2>/dev/null; then
            echo -e "${GREEN}✅ RabbitMQ iniciado correctamente${NC}"
        else
            echo -e "${RED}❌ No se pudo iniciar RabbitMQ${NC}"
            echo "Continuaremos, pero las notificaciones no funcionarán"
        fi
    else
        echo -e "${YELLOW}⚠️  Continuando sin RabbitMQ (notificaciones no funcionarán)${NC}"
    fi
fi

echo ""
sleep 2

# ============================================================================
# PASO 2: Detener servicios previos
# ============================================================================
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "📍 PASO 2: Detener servicios previos"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

SERVICIOS_CORRIENDO=$(ps aux | grep -E "eureka-server|api-gateway|auth-service|agenda-service|pagos-service|notificaciones-service" | grep -v grep | wc -l)

if [ "$SERVICIOS_CORRIENDO" -gt 0 ]; then
    echo "Deteniendo $SERVICIOS_CORRIENDO servicios previos..."
    pkill -f "eureka-server" 2>/dev/null || true
    pkill -f "api-gateway" 2>/dev/null || true
    pkill -f "auth-service" 2>/dev/null || true
    pkill -f "agenda-service" 2>/dev/null || true
    pkill -f "pagos-service" 2>/dev/null || true
    pkill -f "notificaciones-service" 2>/dev/null || true
    sleep 3
    echo -e "${GREEN}✅ Servicios previos detenidos${NC}"
else
    echo "✅ No hay servicios previos corriendo"
fi

echo ""
sleep 1

# ============================================================================
# PASO 3: Compilar todos los servicios
# ============================================================================
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "📍 PASO 3: Compilar todos los servicios"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "⏳ Esto puede tomar 2-3 minutos..."
echo ""

SERVICIOS=("eureka-server" "auth-service" "agenda-service" "pagos-service" "notificaciones-service" "api-gateway")

for servicio in "${SERVICIOS[@]}"; do
    echo "📦 Compilando $servicio..."
    cd "$BASE_DIR/$servicio"
    
    if mvn clean package -DskipTests -q; then
        echo -e "${GREEN}   ✅ $servicio compilado${NC}"
    else
        echo -e "${RED}   ❌ Error al compilar $servicio${NC}"
        exit 1
    fi
    
    cd "$BASE_DIR"
done

echo ""
echo -e "${GREEN}✅ Todos los servicios compilados exitosamente${NC}"
echo ""
sleep 2

# ============================================================================
# PASO 4: Iniciar servicios en terminales separadas
# ============================================================================
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "📍 PASO 4: Iniciar servicios"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Función para iniciar un servicio en una terminal nueva
iniciar_servicio() {
    local NOMBRE=$1
    local DIR=$2
    local PUERTO=$3
    
    echo "▶️  Iniciando $NOMBRE en puerto $PUERTO..."
    
    gnome-terminal --tab --title="$NOMBRE" -- bash -c "
        cd $DIR
        echo '════════════════════════════════════════════'
        echo '  $NOMBRE - Puerto $PUERTO'
        echo '════════════════════════════════════════════'
        echo ''
        java -jar target/*.jar
        echo ''
        echo '❌ $NOMBRE se detuvo'
        read -p 'Presiona Enter para cerrar...'
    "
    
    sleep 2
}

# 1. Eureka Server (debe iniciar primero)
echo ""
echo "📡 1/6: Eureka Server (Service Discovery)"
iniciar_servicio "Eureka Server" "$BASE_DIR/eureka-server" "8761"
echo "⏳ Esperando 15 segundos a que Eureka esté listo..."
sleep 15

# 2. Auth Service
echo ""
echo "🔐 2/6: Auth Service (Autenticación)"
iniciar_servicio "Auth Service" "$BASE_DIR/auth-service" "8081"
sleep 3

# 3. Agenda Service
echo ""
echo "📅 3/6: Agenda Service (Reservas y Servicios)"
iniciar_servicio "Agenda Service" "$BASE_DIR/agenda-service" "8082"
sleep 3

# 4. Pagos Service
echo ""
echo "💳 4/6: Pagos Service (Pagos y Reembolsos)"
iniciar_servicio "Pagos Service" "$BASE_DIR/pagos-service" "8083"
sleep 3

# 5. Notificaciones Service
echo ""
echo "📧 5/6: Notificaciones Service (Emails)"
iniciar_servicio "Notificaciones Service" "$BASE_DIR/notificaciones-service" "8084"
sleep 3

# 6. API Gateway
echo ""
echo "🌐 6/6: API Gateway (Puerta de entrada única)"
iniciar_servicio "API Gateway" "$BASE_DIR/api-gateway" "8080"
sleep 5

echo ""
echo "════════════════════════════════════════════════════════════════"
echo -e "${GREEN}✅ Todos los servicios están iniciando...${NC}"
echo ""
echo "📊 Puertos de los servicios:"
echo "   • Eureka Server:          http://localhost:8761"
echo "   • API Gateway:            http://localhost:8080"
echo "   • Auth Service:           http://localhost:8081"
echo "   • Agenda Service:         http://localhost:8082"
echo "   • Pagos Service:          http://localhost:8083"
echo "   • Notificaciones Service: http://localhost:8084"
echo ""
echo "⏳ Espera 30-40 segundos para que todos los servicios se registren"
echo "   en Eureka antes de ejecutar pruebas."
echo ""
echo "🔍 Para verificar que todos están UP:"
echo "   ./verificar-demo.sh"
echo ""
echo "🧪 Para ejecutar el test interactivo:"
echo "   ./test-interactivo.sh"
echo ""
echo "🛑 Para detener todos los servicios:"
echo "   ./detener-servicios.sh"
echo "════════════════════════════════════════════════════════════════"
