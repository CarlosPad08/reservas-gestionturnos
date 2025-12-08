#!/bin/bash

# Script para iniciar todos los microservicios en terminales separadas
# Cada servicio se ejecuta en su propia ventana de gnome-terminal

echo "🚀 Iniciando Sistema de Microservicios..."
echo ""

BASE_DIR="/home/carp/Documentos/reservas-gestionturnos"

# Función para iniciar un servicio en una terminal nueva
iniciar_servicio() {
    local NOMBRE=$1
    local DIR=$2
    local PUERTO=$3
    local COLOR=$4
    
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
echo "📡 Paso 1/6: Eureka Server (Service Discovery)"
iniciar_servicio "Eureka Server" "$BASE_DIR/eureka-server" "8761" "blue"
echo "⏳ Esperando 15 segundos a que Eureka esté listo..."
sleep 15

# 2. Auth Service
echo ""
echo "🔐 Paso 2/6: Auth Service (Autenticación)"
iniciar_servicio "Auth Service" "$BASE_DIR/auth-service" "8081" "green"
sleep 3

# 3. Agenda Service
echo ""
echo "📅 Paso 3/6: Agenda Service (Reservas y Servicios)"
iniciar_servicio "Agenda Service" "$BASE_DIR/agenda-service" "8082" "yellow"
sleep 3

# 4. Pagos Service
echo ""
echo "💳 Paso 4/6: Pagos Service (Pagos y Reembolsos)"
iniciar_servicio "Pagos Service" "$BASE_DIR/pagos-service" "8083" "magenta"
sleep 3

# 5. Notificaciones Service
echo ""
echo "📧 Paso 5/6: Notificaciones Service (Emails)"
iniciar_servicio "Notificaciones Service" "$BASE_DIR/notificaciones-service" "8084" "cyan"
sleep 3

# 6. API Gateway
echo ""
echo "🌐 Paso 6/6: API Gateway (Puerta de entrada única)"
iniciar_servicio "API Gateway" "$BASE_DIR/api-gateway" "8080" "red"
sleep 5

echo ""
echo "════════════════════════════════════════════════════════════════"
echo "✅ Todos los servicios están iniciando..."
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
echo "   curl http://localhost:8761/actuator/health"
echo ""
echo "🧪 Para ejecutar el test interactivo:"
echo "   ./test-interactivo.sh"
echo ""
echo "🛑 Para detener todos los servicios:"
echo "   ./detener-servicios.sh"
echo "════════════════════════════════════════════════════════════════"
