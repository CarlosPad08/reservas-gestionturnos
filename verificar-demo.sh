#!/bin/bash

# Script de verificación pre-demo
# Verifica que todos los servicios estén funcionando correctamente

echo "╔════════════════════════════════════════════════════════════════╗"
echo "║                                                                ║"
echo "║           🎬 VERIFICACIÓN PRE-DEMO COMPLETA                   ║"
echo "║                                                                ║"
echo "╚════════════════════════════════════════════════════════════════╝"
echo ""

# Colores
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

ALL_OK=true

# Función para verificar un servicio
check_service() {
    local NAME=$1
    local PORT=$2
    local MAX_RETRIES=10
    local RETRY=0
    
    echo -n "Verificando $NAME (puerto $PORT)... "
    
    while [ $RETRY -lt $MAX_RETRIES ]; do
        STATUS=$(curl -s http://localhost:$PORT/actuator/health 2>/dev/null | jq -r '.status // "DOWN"')
        
        if [ "$STATUS" = "UP" ]; then
            echo -e "${GREEN}✅ UP${NC}"
            return 0
        fi
        
        RETRY=$((RETRY + 1))
        sleep 3
    done
    
    echo -e "${RED}❌ DOWN (timeout después de 30s)${NC}"
    ALL_OK=false
    return 1
}

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "1️⃣  SERVICIOS"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

check_service "Eureka Server" "8761"
check_service "API Gateway" "8080"
check_service "Auth Service" "8081"
check_service "Agenda Service" "8082"
check_service "Pagos Service" "8083"
check_service "Notificaciones Service" "8084"

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "2️⃣  DEPENDENCIAS EXTERNAS"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Verificar RabbitMQ
echo -n "RabbitMQ (puerto 5672)... "
if nc -z localhost 5672 2>/dev/null; then
    echo -e "${GREEN}✅ UP${NC}"
else
    echo -e "${YELLOW}⚠️  No disponible${NC}"
    echo "   💡 Puedes iniciarlo con: sudo systemctl start rabbitmq-server"
fi

# Verificar Redis
echo -n "Redis (puerto 6379)... "
if nc -z localhost 6379 2>/dev/null; then
    echo -e "${GREEN}✅ UP${NC}"
else
    echo -e "${YELLOW}⚠️  No disponible (opcional)${NC}"
fi

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "3️⃣  REGISTRO EN EUREKA"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

REGISTERED=$(curl -s http://localhost:8761/eureka/apps 2>/dev/null | grep -o "<app>[^<]*</app>" | sed 's/<app>//g; s/<\/app>//g' | sort -u | wc -l)

if [ "$REGISTERED" -ge 5 ]; then
    echo -e "${GREEN}✅ $REGISTERED servicios registrados en Eureka${NC}"
    curl -s http://localhost:8761/eureka/apps 2>/dev/null | grep -o "<app>[^<]*</app>" | sed 's/<app>//g; s/<\/app>//g' | sort -u | while read app; do
        echo "   • $app"
    done
else
    echo -e "${YELLOW}⚠️  Solo $REGISTERED servicios registrados (esperados: 5)${NC}"
    echo "   Esperando más tiempo para que se registren..."
fi

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "4️⃣  TEST FUNCIONAL BÁSICO"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Test de login
echo -n "Test de autenticación... "
LOGIN_RESPONSE=$(curl -s -X POST http://localhost:8081/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"username":"admin","password":"admin"}' 2>/dev/null)

if echo "$LOGIN_RESPONSE" | jq -e .token > /dev/null 2>&1; then
    echo -e "${GREEN}✅ Login funciona${NC}"
    TOKEN=$(echo "$LOGIN_RESPONSE" | jq -r .token)
else
    echo -e "${RED}❌ Login falla${NC}"
    echo "   Respuesta: $LOGIN_RESPONSE"
    ALL_OK=false
fi

# Test de servicios a través del Gateway
if [ ! -z "$TOKEN" ]; then
    echo -n "Test de consulta de servicios (Gateway)... "
    SERVICIOS=$(curl -s -H "Authorization: Bearer $TOKEN" http://localhost:8080/api/agenda/servicios 2>/dev/null)
    
    if echo "$SERVICIOS" | jq -e 'type == "array"' > /dev/null 2>/dev/null; then
        NUM=$(echo "$SERVICIOS" | jq 'length')
        echo -e "${GREEN}✅ Gateway funciona ($NUM servicios disponibles)${NC}"
    else
        echo -e "${RED}❌ Gateway no responde correctamente${NC}"
        ALL_OK=false
    fi
fi

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "5️⃣  CONFIGURACIÓN"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Verificar archivo .env
echo -n "Archivo .env de notificaciones... "
if [ -f "notificaciones-service/.env" ]; then
    echo -e "${GREEN}✅ Existe${NC}"
    if grep -q "SPRING_MAIL_USERNAME" notificaciones-service/.env; then
        EMAIL=$(grep "SPRING_MAIL_USERNAME" notificaciones-service/.env | cut -d= -f2)
        echo "   📧 Email configurado: $EMAIL"
    fi
else
    echo -e "${YELLOW}⚠️  No existe (emails no funcionarán)${NC}"
fi

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

if [ "$ALL_OK" = true ]; then
    echo -e "${GREEN}"
    echo "╔════════════════════════════════════════════════════════════════╗"
    echo "║                                                                ║"
    echo "║              ✅ SISTEMA LISTO PARA EL DEMO ✅                 ║"
    echo "║                                                                ║"
    echo "╚════════════════════════════════════════════════════════════════╝"
    echo -e "${NC}"
    echo ""
    echo "🎬 Puedes ejecutar el test interactivo:"
    echo "   ./test-interactivo.sh"
    echo ""
    echo "📖 URLs importantes:"
    echo "   • Eureka Dashboard: http://localhost:8761"
    echo "   • API Gateway: http://localhost:8080"
    echo ""
else
    echo -e "${RED}"
    echo "╔════════════════════════════════════════════════════════════════╗"
    echo "║                                                                ║"
    echo "║          ⚠️  ALGUNOS SERVICIOS TIENEN PROBLEMAS ⚠️           ║"
    echo "║                                                                ║"
    echo "╚════════════════════════════════════════════════════════════════╝"
    echo -e "${NC}"
    echo ""
    echo "💡 Sugerencias:"
    echo "   1. Revisa los logs en las terminales de cada servicio"
    echo "   2. Verifica que RabbitMQ esté corriendo"
    echo "   3. Espera 1-2 minutos más y vuelve a ejecutar este script"
    echo ""
fi

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
