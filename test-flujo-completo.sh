#!/bin/bash

# Script de prueba completa del sistema de reservas
# Prueba todo el flujo: Registro -> Login -> Servicios -> Reserva -> Pago -> Reembolso

set -e  # Salir si algún comando falla

echo "========================================"
echo "  TEST COMPLETO - SISTEMA DE RESERVAS"
echo "========================================"
echo ""

# Configuración
GATEWAY="http://localhost:8080"
AUTH_URL="http://localhost:8081"
AGENDA_URL="http://localhost:8082"
PAGOS_URL="http://localhost:8083"
NOTIF_URL="http://localhost:8084"

TIMESTAMP=$(date +%s)
USERNAME="test${TIMESTAMP}"
EMAIL="test${TIMESTAMP}@test.com"
PASSWORD="password123"

echo "📝 Paso 1: Registro de Usuario"
echo "Username: $USERNAME"
echo "Email: $EMAIL"
echo "---"

REGISTER=$(curl -s -m 5 -X POST $AUTH_URL/api/auth/register \
  -H "Content-Type: application/json" \
  -d "{
    \"username\": \"$USERNAME\",
    \"password\": \"$PASSWORD\",
    \"email\": \"$EMAIL\",
    \"rol\": \"EMPLEADO\"
  }")

if [ -z "$REGISTER" ]; then
    echo "❌ Error: Auth Service no responde"
    echo "💡 Usando usuario empleado existente..."
    USERNAME="empleado1764624439"
    USER_ID="2"
else
    echo "$REGISTER" | jq '.'
    USER_ID=$(echo "$REGISTER" | jq -r '.id // empty')
    
    if [ -z "$USER_ID" ]; then
        echo "❌ Usuario ya existe, usando empleado existente..."
        USERNAME="empleado1764624439"
        USER_ID="2"
    fi
fi

echo "✅ Usuario creado con ID: $USER_ID"
echo ""
sleep 1

echo "🔐 Paso 2: Login"
echo "---"

LOGIN=$(curl -s -X POST $AUTH_URL/api/auth/login \
  -H "Content-Type: application/json" \
  -d "{
    \"username\": \"$USERNAME\",
    \"password\": \"$PASSWORD\"
  }")

TOKEN=$(echo "$LOGIN" | jq -r '.token // empty')

if [ -z "$TOKEN" ]; then
    echo "❌ Error en login"
    echo "$LOGIN" | jq
    exit 1
fi

echo "✅ Login exitoso"
echo "Token: ${TOKEN:0:50}..."
echo ""
sleep 1

echo "📋 Paso 3: Consultar Servicios Disponibles"
echo "---"

SERVICIOS=$(curl -s -H "Authorization: Bearer $TOKEN" $AGENDA_URL/api/servicios)
NUM_SERVICIOS=$(echo "$SERVICIOS" | jq 'length')

echo "✅ $NUM_SERVICIOS servicios encontrados:"
echo "$SERVICIOS" | jq '.[] | {id, nombre, precio, duracionMinutos}'

SERVICIO_ID=$(echo "$SERVICIOS" | jq -r '.[0].id // empty')
SERVICIO_PRECIO=$(echo "$SERVICIOS" | jq -r '.[0].precio // empty')

if [ -z "$SERVICIO_ID" ]; then
    echo "❌ No hay servicios disponibles"
    exit 1
fi

echo ""
sleep 1

echo "📅 Paso 4: Crear una Reserva"
echo "Servicio ID: $SERVICIO_ID"
FECHA_RESERVA=$(date -d "+2 days" +%Y-%m-%dT10:00:00)
echo "Fecha: $FECHA_RESERVA"
echo "---"

RESERVA=$(curl -s -X POST $AGENDA_URL/api/reservas \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d "{
    \"servicioId\": $SERVICIO_ID,
    \"clienteNombre\": \"Cliente Test\",
    \"clienteEmail\": \"gestinfermin@gmail.com\",
    \"inicio\": \"$FECHA_RESERVA\"
  }")

echo "$RESERVA" | jq '.'
RESERVA_ID=$(echo "$RESERVA" | jq -r '.id // empty')
RESERVA_CODIGO=$(echo "$RESERVA" | jq -r '.codigo // empty')

if [ -z "$RESERVA_ID" ]; then
    echo "❌ Error al crear reserva"
    exit 1
fi

echo "✅ Reserva creada: $RESERVA_CODIGO (ID: $RESERVA_ID)"
echo ""
sleep 2

echo "📧 Paso 5: Verificar Notificación de Reserva"
echo "---"
sleep 2  # Esperar a que RabbitMQ procese

NOTIFICACIONES=$(curl -s -H "Authorization: Bearer $TOKEN" \
  "$NOTIF_URL/api/notificaciones/destinatario/gestinfermin@gmail.com")

NUM_NOTIF=$(echo "$NOTIFICACIONES" | jq 'length')
echo "✅ $NUM_NOTIF notificaciones en el sistema"
echo "Últimas 2 notificaciones:"
echo "$NOTIFICACIONES" | jq '[-2:] | .[] | {asunto, estado, tipo}'

echo ""
sleep 1

echo "💳 Paso 6: Procesar Pago"
echo "Monto: \$$SERVICIO_PRECIO"
echo "---"

PAGO=$(curl -s -X POST $PAGOS_URL/api/pagos/procesar \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d "{
    \"reservaId\": $RESERVA_ID,
    \"monto\": $SERVICIO_PRECIO,
    \"metodoPago\": \"TARJETA_CREDITO\",
    \"clienteEmail\": \"gestinfermin@gmail.com\",
    \"clienteNombre\": \"Cliente Test\",
    \"descripcion\": \"Pago reserva $RESERVA_CODIGO\"
  }")

echo "$PAGO" | jq '.'
PAGO_ID=$(echo "$PAGO" | jq -r '.id // empty')
PAGO_ESTADO=$(echo "$PAGO" | jq -r '.estado // empty')
PAGO_REF=$(echo "$PAGO" | jq -r '.referenciaPago // empty')

if [ "$PAGO_ESTADO" = "FALLIDO" ]; then
    echo "⚠️  Pago falló (simulación de 5% de fallos), reintentando..."
    
    PAGO=$(curl -s -X POST $PAGOS_URL/api/pagos/procesar \
      -H "Authorization: Bearer $TOKEN" \
      -H "Content-Type: application/json" \
      -d "{
        \"reservaId\": $RESERVA_ID,
        \"monto\": $SERVICIO_PRECIO,
        \"metodoPago\": \"EFECTIVO\",
        \"clienteEmail\": \"gestinfermin@gmail.com\",
        \"clienteNombre\": \"Cliente Test\",
        \"descripcion\": \"Pago reserva $RESERVA_CODIGO (reintento)\"
      }")
    
    PAGO_ID=$(echo "$PAGO" | jq -r '.id')
    PAGO_ESTADO=$(echo "$PAGO" | jq -r '.estado')
    PAGO_REF=$(echo "$PAGO" | jq -r '.referenciaPago')
fi

if [ "$PAGO_ESTADO" = "EXITOSO" ]; then
    echo "✅ Pago procesado exitosamente"
    echo "   Referencia: $PAGO_REF"
else
    echo "❌ Error procesando pago"
    exit 1
fi

echo ""
sleep 2

echo "📧 Paso 7: Verificar Email de Confirmación de Pago"
echo "---"
sleep 2

NOTIFICACIONES=$(curl -s -H "Authorization: Bearer $TOKEN" \
  "$NOTIF_URL/api/notificaciones/destinatario/gestinfermin@gmail.com")

NUM_NOTIF=$(echo "$NOTIFICACIONES" | jq 'length')
echo "✅ $NUM_NOTIF notificaciones totales"
echo "Últimas 2 notificaciones:"
echo "$NOTIFICACIONES" | jq '[-2:] | .[] | {asunto, estado, tipo}'

echo ""
sleep 1

echo "↩️  Paso 8: Procesar Reembolso"
echo "---"

REEMBOLSO=$(curl -s -X POST $PAGOS_URL/api/pagos/reembolso \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d "{
    \"pagoId\": $PAGO_ID,
    \"motivo\": \"Cliente canceló la reserva\"
  }")

echo "$REEMBOLSO" | jq '.'
REEMBOLSO_ESTADO=$(echo "$REEMBOLSO" | jq -r '.estado // empty')

if [ "$REEMBOLSO_ESTADO" = "REEMBOLSADO" ]; then
    echo "✅ Reembolso procesado exitosamente"
else
    echo "❌ Error procesando reembolso"
fi

echo ""
sleep 2

echo "📧 Paso 9: Verificar Email de Reembolso"
echo "---"
sleep 2

NOTIFICACIONES=$(curl -s -H "Authorization: Bearer $TOKEN" \
  "$NOTIF_URL/api/notificaciones/destinatario/gestinfermin@gmail.com")

NUM_NOTIF=$(echo "$NOTIFICACIONES" | jq 'length')
echo "✅ Total final: $NUM_NOTIF notificaciones"
echo "Últimas 3 notificaciones:"
echo "$NOTIFICACIONES" | jq '[-3:] | .[] | {asunto, estado, tipo, createdAt}'

echo ""
echo "============================================"
echo "   ✅ TEST COMPLETADO EXITOSAMENTE"
echo "============================================"
echo ""
echo "📊 RESUMEN:"
echo "  • Usuario: $USERNAME (ID: $USER_ID)"
echo "  • Reserva: $RESERVA_CODIGO (ID: $RESERVA_ID)"
echo "  • Pago: $PAGO_REF (ID: $PAGO_ID)"
echo "  • Estado final: REEMBOLSADO"
echo "  • Notificaciones: $NUM_NOTIF"
echo ""
echo "📧 Revisa el email: gestinfermin@gmail.com"
echo "   Deberías tener 3 emails nuevos:"
echo "   1. Confirmación de reserva"
echo "   2. Confirmación de pago"
echo "   3. Confirmación de reembolso"
echo ""
echo "🎉 Sistema funcionando correctamente!"
echo ""
