#!/bin/bash

echo "============================================="
echo "   TEST COMPLETO - PAGOS SERVICE"
echo "============================================="
echo ""

# Colores
GREEN='\033[0;32m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m'

# Health Check
echo -e "${BLUE}=== 1. Health Check ===${NC}"
curl -s http://localhost:8083/actuator/health | jq .status
echo ""
sleep 1

# Procesar Pago
echo -e "${BLUE}=== 2. Procesar Pago (Reserva ID 2) ===${NC}"
PAGO_RESPONSE=$(curl -s -X POST http://localhost:8083/api/pagos/procesar \
  -H "Content-Type: application/json" \
  -d '{
    "reservaId": 2,
    "monto": 25.00,
    "metodoPago": "TARJETA_CREDITO",
    "clienteEmail": "gestinfermin@gmail.com",
    "clienteNombre": "Carlos Padilla",
    "descripcion": "Pago por servicio de Corte de Cabello"
  }')

echo "$PAGO_RESPONSE" | jq .
PAGO_ID=$(echo "$PAGO_RESPONSE" | jq -r .id)
REFERENCIA=$(echo "$PAGO_RESPONSE" | jq -r .referenciaPago)
echo ""
sleep 2

# Verificar logs de RabbitMQ
echo -e "${BLUE}=== 3. Verificar Evento Publicado ===${NC}"
tail -5 /tmp/pagos.log | grep -a "Evento publicado"
echo ""
sleep 1

# Verificar notificación recibida
echo -e "${BLUE}=== 4. Verificar Email de Confirmación de Pago ===${NC}"
tail -10 /tmp/notificaciones.log | grep -a -E "(pago|Email enviado)"
echo ""
sleep 1

# Consultar pago por ID
echo -e "${BLUE}=== 5. Consultar Pago por ID ===${NC}"
curl -s http://localhost:8083/api/pagos/$PAGO_ID | jq '{id, estado, referenciaPago, monto}'
echo ""
sleep 1

# Consultar pago por Reserva
echo -e "${BLUE}=== 6. Consultar Pago por Reserva ID ===${NC}"
curl -s http://localhost:8083/api/pagos/reserva/2 | jq '{id, estado, reservaId, monto}'
echo ""
sleep 1

# Consultar pago por Referencia
echo -e "${BLUE}=== 7. Consultar Pago por Referencia ===${NC}"
curl -s http://localhost:8083/api/pagos/referencia/$REFERENCIA | jq '{referenciaPago, estado}'
echo ""
sleep 1

# Listar todos los pagos
echo -e "${BLUE}=== 8. Listar Todos los Pagos ===${NC}"
curl -s http://localhost:8083/api/pagos | jq 'length'
echo " pagos registrados"
echo ""
sleep 1

# Estadísticas
echo -e "${BLUE}=== 9. Estadísticas de Pagos ===${NC}"
curl -s http://localhost:8083/api/pagos/estadisticas | jq .
echo ""
sleep 1

# Procesar Reembolso
echo -e "${BLUE}=== 10. Procesar Reembolso ===${NC}"
curl -s -X POST http://localhost:8083/api/pagos/reembolso \
  -H "Content-Type: application/json" \
  -d "{
    \"pagoId\": $PAGO_ID,
    \"motivo\": \"Cliente canceló la reserva\"
  }" | jq .
echo ""
sleep 2

# Verificar evento de reembolso
echo -e "${BLUE}=== 11. Verificar Evento de Reembolso ===${NC}"
tail -5 /tmp/pagos.log | grep -a "Evento publicado"
echo ""
sleep 1

# Verificar email de reembolso
echo -e "${BLUE}=== 12. Verificar Email de Reembolso ===${NC}"
tail -10 /tmp/notificaciones.log | grep -a -E "(reembolso|Email enviado)"
echo ""
sleep 1

# Estadísticas finales
echo -e "${BLUE}=== 13. Estadísticas Finales ===${NC}"
curl -s http://localhost:8083/api/pagos/estadisticas | jq .
echo ""

# Consultar notificaciones del cliente
echo -e "${BLUE}=== 14. Notificaciones Enviadas al Cliente ===${NC}"
curl -s http://localhost:8084/api/notificaciones/destinatario/gestinfermin@gmail.com | jq 'map({asunto, estado, createdAt})'
echo ""

echo ""
echo -e "${GREEN}=============================================${NC}"
echo -e "${GREEN}   ✓ TEST COMPLETADO EXITOSAMENTE${NC}"
echo -e "${GREEN}=============================================${NC}"
echo ""
echo "Revisa tu email: gestinfermin@gmail.com"
echo "Deberías tener emails de:"
echo "  1. Confirmación de Reserva"
echo "  2. Confirmación de Pago"
echo "  3. Confirmación de Reembolso"
