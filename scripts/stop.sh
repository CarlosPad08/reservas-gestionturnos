# Script para detener los microservicios

echo "🛑 Deteniendo Sistema de Reservas..."
echo ""

# Colores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
NC='\033[0m'

# Detener servicios Spring Boot
if [ -d "logs" ]; then
    for pid_file in logs/*.pid; do
        if [ -f "$pid_file" ]; then
            pid=$(cat "$pid_file")
            service=$(basename "$pid_file" .pid)
            
            if ps -p $pid > /dev/null; then
                echo -e "Deteniendo $service (PID: $pid)..."
                kill $pid
                rm "$pid_file"
            else
                echo -e "${RED}$service ya no está corriendo${NC}"
                rm "$pid_file"
            fi
        fi
    done
else
    echo "No se encontraron servicios corriendo"
fi

# Detener Docker containers
echo ""
echo "🐳 Deteniendo contenedores Docker..."
docker-compose stop

echo ""
echo -e "${GREEN}✅ Todos los servicios han sido detenidos${NC}"
