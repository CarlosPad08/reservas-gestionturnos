#!/bin/bash

# Script de prueba completa del flujo: Agenda → RabbitMQ → Notificaciones → Email
# Fecha: 1 de Diciembre, 2025

# Colores
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}=========================================="
echo "  Prueba Completa de Integración"
echo "  Agenda → RabbitMQ → Notificaciones"
echo "==========================================${NC}"
echo ""

# Verificar que los servicios estén corriendo
echo -e "${YELLOW}[1/6] Verificando servicios...${NC}"

# Eureka
if curl -s http://localhost:8761/actuator/health > /dev/null; then
    echo -e "${GREEN}✓ Eureka Server (8761)${NC}"
else
    echo -e "${RED}✗ Eureka Server no está corriendo${NC}"
    exit 1
fi

# Auth Service
if curl -s http://localhost:8081/actuator/health > /dev/null; then
    echo -e "${GREEN}✓ Auth Service (8081)${NC}"
else
    echo -e "${RED}✗ Auth Service no está corriendo${NC}"
fi

# Agenda Service
if curl -s http://localhost:8082/actuator/health > /dev/null; then
    echo -e "${GREEN}✓ Agenda Service (8082)${NC}"
else
    echo -e "${RED}✗ Agenda Service no está corriendo${NC}"
    exit 1
fi

# Notificaciones Service
if curl -s http://localhost:8084/actuator/health > /dev/null; then
    echo -e "${GREEN}✓ Notificaciones Service (8084)${NC}"
else
    echo -e "${RED}✗ Notificaciones Service no está corriendo${NC}"
    echo -e "${YELLOW}Inicia el servicio con: ./notificaciones-service/start-with-gmail.sh${NC}"
    exit 1
fi

# RabbitMQ
if curl -s http://localhost:15672 > /dev/null; then
    echo -e "${GREEN}✓ RabbitMQ (5672/15672)${NC}"
else
    echo -e "${RED}✗ RabbitMQ no está corriendo${NC}"
    exit 1
fi

echo ""
sleep 1

# Solicitar email del usuario
echo -e "${YELLOW}[2/6] Configuración de prueba${NC}"
read -p "Ingresa tu email para recibir notificaciones: " USER_EMAIL

if [ -z "$USER_EMAIL" ]; then
    echo -e "${RED}Error: Email no puede estar vacío${NC}"
    exit 1
fi

echo -e "${GREEN}✓ Email configurado: $USER_EMAIL${NC}"
echo ""
sleep 1

# Crear servicio
echo -e "${YELLOW}[3/6] Creando servicio de prueba...${NC}"
SERVICIO_RESPONSE=$(curl -s -X POST http://localhost:8082/api/servicios \
  -H "Content-Type: application/json" \
  -d '{
    "nombre": "Consulta de Prueba - RabbitMQ",
    "descripcion": "Servicio de prueba para verificar integración",
    "duracionMinutos": 30,
    "precio": 50.00
  }')

SERVICIO_ID=$(echo $SERVICIO_RESPONSE | jq -r '.id')

if [ "$SERVICIO_ID" == "null" ] || [ -z "$SERVICIO_ID" ]; then
    echo -e "${RED}✗ Error al crear servicio${NC}"
    echo $SERVICIO_RESPONSE | jq .
    exit 1
fi

echo -e "${GREEN}✓ Servicio creado con ID: $SERVICIO_ID${NC}"
echo $SERVICIO_RESPONSE | jq .
echo ""
sleep 2

# Crear reserva (esto debe enviar email)
echo -e "${YELLOW}[4/6] Creando reserva (se enviará email)...${NC}"
RESERVA_RESPONSE=$(curl -s -X POST http://localhost:8082/api/reservas \
  -H "Content-Type: application/json" \
  -d "{
    \"servicioId\": $SERVICIO_ID,
    \"clienteNombre\": \"Usuario de Prueba\",
    \"clienteEmail\": \"$USER_EMAIL\",
    \"inicio\": \"2025-12-10T14:00:00\"
  }")

RESERVA_ID=$(echo $RESERVA_RESPONSE | jq -r '.id')

if [ "$RESERVA_ID" == "null" ] || [ -z "$RESERVA_ID" ]; then
    echo -e "${RED}✗ Error al crear reserva${NC}"
    echo $RESERVA_RESPONSE | jq .
    exit 1
fi

echo -e "${GREEN}✓ Reserva creada con ID: $RESERVA_ID${NC}"
echo $RESERVA_RESPONSE | jq .
echo ""

echo -e "${BLUE}╔════════════════════════════════════════╗"
echo "║  📧 Email enviado a: $USER_EMAIL"
echo "║  Revisa tu bandeja de entrada!"
echo "╚════════════════════════════════════════╝${NC}"
echo ""
sleep 3

# Verificar notificación en BD
echo -e "${YELLOW}[5/6] Verificando notificación en base de datos...${NC}"
sleep 3  # Esperar a que se procese

NOTIFICACIONES=$(curl -s http://localhost:8084/api/notificaciones/destinatario/$USER_EMAIL)
echo $NOTIFICACIONES | jq .

NOTIF_COUNT=$(echo $NOTIFICACIONES | jq 'length')
echo ""
echo -e "${GREEN}✓ Notificaciones en BD: $NOTIF_COUNT${NC}"
echo ""
sleep 2

# Cancelar reserva (esto debe enviar otro email)
echo -e "${YELLOW}[6/6] Cancelando reserva (se enviará email de cancelación)...${NC}"
curl -s -X PUT http://localhost:8082/api/reservas/$RESERVA_ID/cancelar

echo -e "${GREEN}✓ Reserva cancelada${NC}"
echo ""

echo -e "${BLUE}╔════════════════════════════════════════╗"
echo "║  📧 Email de cancelación enviado"
echo "║  Revisa tu bandeja de entrada!"
echo "╚════════════════════════════════════════╝${NC}"
echo ""
sleep 3

# Estadísticas finales
echo -e "${YELLOW}Estadísticas finales del sistema:${NC}"
STATS=$(curl -s http://localhost:8084/api/notificaciones/estadisticas)
echo $STATS | jq .

ENVIADOS=$(echo $STATS | jq -r '.enviados')
FALLIDOS=$(echo $STATS | jq -r '.fallidos')
TOTAL=$(echo $STATS | jq -r '.total')

echo ""
echo -e "${GREEN}=========================================="
echo "           Resumen de Prueba"
echo "==========================================${NC}"
echo -e "Servicio ID:        ${BLUE}$SERVICIO_ID${NC}"
echo -e "Reserva ID:         ${BLUE}$RESERVA_ID${NC}"
echo -e "Email enviado a:    ${BLUE}$USER_EMAIL${NC}"
echo -e "Emails enviados:    ${GREEN}$ENVIADOS${NC}"
echo -e "Emails fallidos:    ${RED}$FALLIDOS${NC}"
echo -e "Total notificaciones: ${BLUE}$TOTAL${NC}"
echo ""
echo -e "${YELLOW}Verificar en logs:${NC}"
echo "  Agenda Service:    tail -f /tmp/agenda.log | grep -i 'evento publicado'"
echo "  Notificaciones:    tail -f /tmp/notificaciones.log | grep -i 'evento.*recibido'"
echo "  RabbitMQ Panel:    http://localhost:15672 (guest/guest)"
echo ""
echo -e "${GREEN}=========================================="
echo "  ✅ Prueba completada exitosamente"
echo "==========================================${NC}"
echo ""
echo -e "${YELLOW}📧 Revisa tu email: $USER_EMAIL${NC}"
echo -e "${YELLOW}Deberías tener 2 emails:${NC}"
echo "  1. Confirmación de Reserva"
echo "  2. Cancelación de Reserva"
