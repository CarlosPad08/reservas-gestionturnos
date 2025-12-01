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
