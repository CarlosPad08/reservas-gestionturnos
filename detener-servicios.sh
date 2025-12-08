#!/bin/bash

# Script para detener todos los microservicios

echo "🛑 Deteniendo todos los servicios..."
echo ""

# Detener cada servicio
echo "Deteniendo Eureka Server..."
pkill -f "eureka-server"

echo "Deteniendo API Gateway..."
pkill -f "api-gateway"

echo "Deteniendo Auth Service..."
pkill -f "auth-service"

echo "Deteniendo Agenda Service..."
pkill -f "agenda-service"

echo "Deteniendo Pagos Service..."
pkill -f "pagos-service"

echo "Deteniendo Notificaciones Service..."
pkill -f "notificaciones-service"

sleep 2

# Verificar que se detuvieron
PROCESOS=$(ps aux | grep -E "eureka-server|api-gateway|auth-service|agenda-service|pagos-service|notificaciones-service" | grep -v grep | wc -l)

if [ $PROCESOS -eq 0 ]; then
    echo ""
    echo "✅ Todos los servicios se detuvieron correctamente"
else
    echo ""
    echo "⚠️  Algunos servicios aún están corriendo:"
    ps aux | grep -E "eureka-server|api-gateway|auth-service|agenda-service|pagos-service|notificaciones-service" | grep -v grep
    echo ""
    echo "💡 Para forzar el cierre, ejecuta:"
    echo "   pkill -9 -f 'java.*jar'"
fi

echo ""
