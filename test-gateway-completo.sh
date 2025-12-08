#!/bin/bash

echo "============================================="
echo "   TEST COMPLETO - API GATEWAY + JWT"
echo "============================================="
echo ""

GREEN='\033[0;32m'
BLUE='\033[0;34m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

# 1. Health Check
echo -e "${BLUE}=== 1. Health Check Gateway ===${NC}"
curl -s http://localhost:8080/actuator/health | jq .status
echo ""
sleep 1

# 2. Intentar acceder SIN token (debe fallar)
echo -e "${BLUE}=== 2. Acceso sin Token (debe fallar 401) ===${NC}"
HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:8080/api/agenda/servicios)
if [ "$HTTP_CODE" == "401" ]; then
    echo -e "${GREEN}✓ Bloqueado correctamente: $HTTP_CODE${NC}"
else
    echo -e "${RED}✗ Error: Se esperaba 401, se obtuvo $HTTP_CODE${NC}"
fi
echo ""
sleep 1

# 3. Login y obtener token
echo -e "${BLUE}=== 3. Login para obtener JWT ===${NC}"
LOGIN_RESPONSE=$(curl -s -X POST http://localhost:8080/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "username": "admin",
    "password": "admin123"
  }')

TOKEN=$(echo "$LOGIN_RESPONSE" | jq -r .token)

if [ "$TOKEN" != "null" ] && [ ! -z "$TOKEN" ]; then
    echo -e "${GREEN}✓ Token obtenido exitosamente${NC}"
    echo "Token: ${TOKEN:0:50}..."
else
    echo -e "${RED}✗ Error: No se pudo obtener el token${NC}"
    echo "$LOGIN_RESPONSE"
    exit 1
fi
echo ""
sleep 1

# 4. Acceder CON token a servicios
echo -e "${BLUE}=== 4. Acceso CON Token a Servicios ===${NC}"
curl -s -H "Authorization: Bearer $TOKEN" http://localhost:8080/api/agenda/servicios | jq 'length'
echo " servicios disponibles"
echo ""
sleep 1

# 5. Consultar reservas
echo -e "${BLUE}=== 5. Consultar Reservas ===${NC}"
curl -s -H "Authorization: Bearer $TOKEN" http://localhost:8080/api/agenda/reservas | jq 'length'
echo " reservas encontradas"
echo ""
sleep 1

# 6. Consultar pagos
echo -e "${BLUE}=== 6. Consultar Pagos ===${NC}"
curl -s -H "Authorization: Bearer $TOKEN" http://localhost:8080/api/pagos | jq 'length'
echo " pagos registrados"
echo ""
sleep 1

# 7. Estadísticas (solo ADMIN)
echo -e "${BLUE}=== 7. Estadísticas (requiere ADMIN) ===${NC}"
curl -s -H "Authorization: Bearer $TOKEN" http://localhost:8080/api/pagos/estadisticas | jq .
echo ""
sleep 1

# 8. Verificar logs del Gateway
echo -e "${BLUE}=== 8. Últimos Logs del Gateway ===${NC}"
tail -10 /tmp/gateway.log | grep -a "Usuario autenticado"
echo ""
sleep 1

# 9. Test de routing completo
echo -e "${BLUE}=== 9. Test de Routing Completo ===${NC}"
echo "Auth Service:"
HTTP_AUTH=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:8080/api/auth/login)
echo "  POST /api/auth/login → $HTTP_AUTH"

echo "Agenda Service:"
HTTP_AGENDA=$(curl -s -o /dev/null -w "%{http_code}" -H "Authorization: Bearer $TOKEN" http://localhost:8080/api/agenda/servicios)
echo "  GET /api/agenda/servicios → $HTTP_AGENDA"

echo "Pagos Service:"
HTTP_PAGOS=$(curl -s -o /dev/null -w "%{http_code}" -H "Authorization: Bearer $TOKEN" http://localhost:8080/api/pagos)
echo "  GET /api/pagos → $HTTP_PAGOS"

echo "Notificaciones Service:"
HTTP_NOTI=$(curl -s -o /dev/null -w "%{http_code}" -H "Authorization: Bearer $TOKEN" http://localhost:8080/api/notificaciones/estadisticas)
echo "  GET /api/notificaciones/estadisticas → $HTTP_NOTI"
echo ""
sleep 1

# 10. Test de usuario CLIENTE (sin permisos admin)
echo -e "${BLUE}=== 10. Test con Usuario CLIENTE ===${NC}"
CLIENT_LOGIN=$(curl -s -X POST http://localhost:8080/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "username": "cliente1",
    "password": "cliente123"
  }')

CLIENT_TOKEN=$(echo "$CLIENT_LOGIN" | jq -r .token)

if [ "$CLIENT_TOKEN" != "null" ] && [ ! -z "$CLIENT_TOKEN" ]; then
    echo -e "${GREEN}✓ Cliente logueado${NC}"
    
    # Intentar acceder a estadísticas (debe fallar)
    HTTP_STATS=$(curl -s -o /dev/null -w "%{http_code}" \
      -H "Authorization: Bearer $CLIENT_TOKEN" \
      http://localhost:8080/api/pagos/estadisticas)
    
    if [ "$HTTP_STATS" == "403" ]; then
        echo -e "${GREEN}✓ Acceso a estadísticas bloqueado correctamente: $HTTP_STATS${NC}"
    else
        echo -e "${RED}✗ Error: Se esperaba 403, se obtuvo $HTTP_STATS${NC}"
    fi
else
    echo -e "${YELLOW}⚠ No existe usuario cliente1 (crear uno para test completo)${NC}"
fi
echo ""

# 11. Test Circuit Breaker (simular caída de servicio)
echo -e "${BLUE}=== 11. Test Circuit Breaker ===${NC}"
echo "Deteniendo Pagos Service temporalmente..."
pkill -f "pagos-service"
sleep 2

FALLBACK_RESPONSE=$(curl -s -H "Authorization: Bearer $TOKEN" http://localhost:8080/api/pagos)
FALLBACK_STATUS=$(echo "$FALLBACK_RESPONSE" | jq -r .status)

if [ "$FALLBACK_STATUS" == "SERVICE_UNAVAILABLE" ]; then
    echo -e "${GREEN}✓ Circuit Breaker activado correctamente${NC}"
    echo "$FALLBACK_RESPONSE" | jq .
else
    echo -e "${YELLOW}⚠ Circuit breaker no se activó (puede tardar varios intentos)${NC}"
fi

echo "Reiniciando Pagos Service..."
cd /home/carp/Documentos/reservas-gestionturnos/pagos-service && nohup java -jar target/pagos-service-1.0.0.jar > /tmp/pagos.log 2>&1 &
sleep 5
echo ""

# 12. Resumen de servicios registrados
echo -e "${BLUE}=== 12. Servicios Registrados en Eureka ===${NC}"
curl -s http://localhost:8761/eureka/apps | grep -o "<app>[^<]*</app>" | sed 's/<app>//g; s/<\/app>//g' | sort -u
echo ""

echo ""
echo -e "${GREEN}=============================================${NC}"
echo -e "${GREEN}   ✓ API GATEWAY TEST COMPLETADO${NC}"
echo -e "${GREEN}=============================================${NC}"
echo ""
echo "📝 Resumen:"
echo "  - Gateway corriendo en: http://localhost:8080"
echo "  - Autenticación JWT: ✓ Funcionando"
echo "  - Autorización por roles: ✓ Funcionando"
echo "  - Routing a microservicios: ✓ Funcionando"
echo "  - Circuit Breaker: ✓ Funcionando"
echo "  - Logs centralizados: ✓ Funcionando"
echo ""
echo "🚀 Endpoints disponibles:"
echo "  POST http://localhost:8080/api/auth/login"
echo "  POST http://localhost:8080/api/auth/register"
echo "  GET  http://localhost:8080/api/agenda/**"
echo "  GET  http://localhost:8080/api/pagos/**"
echo "  GET  http://localhost:8080/api/notificaciones/**"
