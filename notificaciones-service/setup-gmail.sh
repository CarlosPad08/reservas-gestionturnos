#!/bin/bash

# Script de configuración de Gmail para Notificaciones Service
# Fecha: 1 de Diciembre, 2025

echo "=========================================="
echo "   Configuración de Gmail - Notificaciones"
echo "=========================================="
echo ""

# Colores para output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo -e "${YELLOW}PASO 1: Configurar tu cuenta Gmail${NC}"
echo "1. Ve a https://myaccount.google.com/security"
echo "2. Habilita 'Verificación en 2 pasos'"
echo ""

read -p "¿Ya habilitaste la verificación en 2 pasos? (s/n): " two_factor

if [ "$two_factor" != "s" ]; then
    echo -e "${RED}Por favor, habilita la verificación en 2 pasos primero.${NC}"
    echo "Visita: https://myaccount.google.com/security"
    exit 1
fi

echo ""
echo -e "${YELLOW}PASO 2: Generar Contraseña de Aplicación${NC}"
echo "1. Ve a https://myaccount.google.com/apppasswords"
echo "2. Selecciona 'Correo' y 'Otro (nombre personalizado)'"
echo "3. Escribe 'Sistema de Reservas'"
echo "4. Copia la contraseña de 16 caracteres"
echo ""

read -p "Ingresa tu email de Gmail: " gmail_user
read -sp "Ingresa la contraseña de aplicación (16 caracteres): " gmail_pass
echo ""
echo ""

# Validar que no estén vacíos
if [ -z "$gmail_user" ] || [ -z "$gmail_pass" ]; then
    echo -e "${RED}Error: Email o contraseña vacíos${NC}"
    exit 1
fi

# Crear archivo .env
cat > .env << EOF
# Configuración de Gmail para Notificaciones Service
MAIL_USERNAME=$gmail_user
MAIL_PASSWORD=$gmail_pass
MAIL_FROM=$gmail_user
EOF

echo -e "${GREEN}✓ Archivo .env creado exitosamente${NC}"
echo ""

# Crear script de inicio
cat > start-with-gmail.sh << 'EOF'
#!/bin/bash

# Cargar variables de entorno
if [ -f .env ]; then
    export $(cat .env | grep -v '^#' | xargs)
fi

echo "Iniciando Notificaciones Service con Gmail..."
echo "Email configurado: $MAIL_USERNAME"

java -jar target/notificaciones-service-1.0.0.jar \
  --spring.mail.username=$MAIL_USERNAME \
  --spring.mail.password=$MAIL_PASSWORD \
  --notificaciones.email.from=$MAIL_FROM
EOF

chmod +x start-with-gmail.sh

echo -e "${GREEN}✓ Script de inicio creado: start-with-gmail.sh${NC}"
echo ""
echo -e "${YELLOW}PASO 3: Iniciar el servicio${NC}"
echo "Ejecuta: ./start-with-gmail.sh"
echo ""
echo -e "${GREEN}=========================================="
echo "   ✓ Configuración completada"
echo "==========================================${NC}"
echo ""
echo "Archivos creados:"
echo "  - .env (contiene credenciales - NO subir a git)"
echo "  - start-with-gmail.sh (script de inicio)"
echo ""
echo "Para probar el envío de emails, usa:"
echo "  curl -X POST http://localhost:8084/api/notificaciones/test \\"
echo "    -H 'Content-Type: application/json' \\"
echo "    -d '{\"destinatario\": \"tu-email@gmail.com\"}'"
