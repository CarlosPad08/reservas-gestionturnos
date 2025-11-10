# Script para iniciar los microservicios localmente

echo "🚀 Iniciando Sistema de Reservas..."
echo ""

# Colores para output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Verificar requisitos
echo "📋 Verificando requisitos..."

if ! command -v java &> /dev/null; then
    echo -e "${RED}❌ Java no está instalado${NC}"
    exit 1
fi

if ! command -v mvn &> /dev/null; then
    echo -e "${RED}❌ Maven no está instalado${NC}"
    exit 1
fi

if ! command -v docker &> /dev/null; then
    echo -e "${RED}❌ Docker no está instalado${NC}"
    exit 1
fi

echo -e "${GREEN}✅ Todos los requisitos están instalados${NC}"
echo ""

# Verificar archivo .env
if [ ! -f .env ]; then
    echo -e "${BLUE}📝 Creando archivo .env desde .env.example...${NC}"
    cp .env.example .env
    echo -e "${RED}⚠️  Por favor configura las variables en .env antes de continuar${NC}"
    echo "   Presiona Enter cuando hayas configurado el archivo..."
    read
fi

# Levantar infraestructura
echo -e "${BLUE}🐳 Levantando infraestructura (Redis, RabbitMQ)...${NC}"
docker-compose up -d redis rabbitmq

# Esperar a que estén listos
echo "⏳ Esperando a que los servicios estén listos..."
sleep 10

# Compilar proyecto
echo -e "${BLUE}🔨 Compilando proyecto...${NC}"
mvn clean install -DskipTests

if [ $? -ne 0 ]; then
    echo -e "${RED}❌ Error al compilar el proyecto${NC}"
    exit 1
fi

echo -e "${GREEN}✅ Proyecto compilado exitosamente${NC}"
echo ""

# Crear directorio para logs
mkdir -p logs

# Función para iniciar un servicio
start_service() {
    local service=$1
    local port=$2
    local wait_time=$3
    
    echo -e "${BLUE}▶️  Iniciando $service en puerto $port...${NC}"
    cd $service
    nohup mvn spring-boot:run > ../logs/$service.log 2>&1 &
    echo $! > ../logs/$service.pid
    cd ..
    
    echo "   Esperando $wait_time segundos..."
    sleep $wait_time
}

# Iniciar servicios en orden
echo -e "${BLUE}🚀 Iniciando microservicios...${NC}"
echo ""

start_service "eureka-server" "8761" "20"
start_service "api-gateway" "8080" "15"
start_service "auth-service" "8081" "10"
start_service "agenda-service" "8082" "10"
start_service "pagos-service" "8083" "10"
start_service "notificaciones-service" "8084" "10"

echo ""
echo -e "${GREEN}✅ Todos los servicios están iniciados${NC}"
echo ""
echo "📊 URLs importantes:"
echo "   • Eureka Dashboard: http://localhost:8761"
echo "   • API Gateway: http://localhost:8080"
echo "   • Swagger UI: http://localhost:8080/swagger-ui.html"
echo "   • RabbitMQ Management: http://localhost:15672 (guest/guest)"
echo ""
echo "📝 Los logs están en el directorio 'logs/'"
echo ""
echo "🛑 Para detener todos los servicios ejecuta: ./scripts/stop.sh"
