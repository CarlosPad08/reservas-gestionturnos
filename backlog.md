# Product Backlog - Sistema de Reservas y Gestión de Turnos

**Proyecto:** Sistema de Reservas y Gestión de Turnos para Servicios Locales  
**Equipo:** Equipo de Desarrollo 3  
**Última actualización:** 3 de noviembre de 2025

---

## Estructura del Backlog

Este backlog está organizado en **5 Épicas principales**, cada una con **6-8 Historias de Usuario** detalladas con sus respectivos criterios de aceptación y prioridad.

---

## **ÉPICA 1: Gestión de Usuarios y Autenticación**

**Descripción:** Implementar un sistema robusto de gestión de usuarios con roles diferenciados (clientes, empleados, administradores) y autenticación segura mediante JWT.

### Historias de Usuario

#### **US-001: Registro de nuevos clientes**
**Como** visitante del sistema  
**Quiero** registrarme con mis datos personales  
**Para** poder acceder a la plataforma y realizar reservas

**Prioridad:** Alta  
**Estimación:** 5 puntos

**Criterios de Aceptación:**
- El usuario debe poder ingresar: nombre completo, correo electrónico, teléfono y contraseña
- El correo electrónico debe ser único en el sistema
- La contraseña debe tener al menos 8 caracteres, incluyendo mayúsculas, minúsculas y números
- El sistema debe validar el formato del correo electrónico
- Se debe enviar un correo de confirmación de registro
- Los datos sensibles deben almacenarse cifrados
- Se debe mostrar mensaje de error descriptivo si el registro falla

---

#### **US-002: Inicio de sesión con autenticación JWT**
**Como** usuario registrado  
**Quiero** iniciar sesión con mi correo y contraseña  
**Para** acceder a mi cuenta y funcionalidades personalizadas

**Prioridad:** Alta  
**Estimación:** 5 puntos

**Criterios de Aceptación:**
- El usuario debe ingresar correo electrónico y contraseña
- El sistema debe validar las credenciales contra la base de datos
- Si las credenciales son correctas, se genera un token JWT con expiración de 24 horas
- El token debe incluir información del rol del usuario (cliente/empleado/administrador)
- Si las credenciales son incorrectas, mostrar mensaje genérico sin revelar detalles
- El sistema debe implementar límite de 5 intentos fallidos antes de bloquear temporalmente la cuenta
- El token debe enviarse en el header de las peticiones subsecuentes

---

#### **US-003: Recuperación de contraseña**
**Como** usuario que olvidó su contraseña  
**Quiero** solicitar un restablecimiento de contraseña  
**Para** recuperar el acceso a mi cuenta

**Prioridad:** Media  
**Estimación:** 3 puntos

**Criterios de Aceptación:**
- El usuario debe ingresar su correo electrónico registrado
- El sistema debe enviar un enlace de restablecimiento con token de un solo uso
- El enlace debe expirar en 30 minutos
- El usuario debe poder crear una nueva contraseña cumpliendo los requisitos de seguridad
- El sistema debe invalidar todas las sesiones activas al cambiar la contraseña
- Se debe enviar notificación de confirmación del cambio de contraseña

---

#### **US-004: Gestión de perfiles de usuario**
**Como** usuario autenticado  
**Quiero** ver y actualizar mi información de perfil  
**Para** mantener mis datos personales actualizados

**Prioridad:** Media  
**Estimación:** 3 puntos

**Criterios de Aceptación:**
- El usuario debe poder visualizar todos sus datos de perfil
- Debe poder editar: nombre, teléfono y preferencias de notificaciones
- No debe poder cambiar el correo electrónico directamente (requiere verificación adicional)
- Los cambios deben guardarse en la base de datos
- Se debe mostrar confirmación de actualización exitosa
- El sistema debe validar los datos antes de guardar

---

#### **US-005: Creación de usuarios empleados por administrador**
**Como** administrador del negocio  
**Quiero** crear cuentas de empleados  
**Para** que puedan acceder al sistema y gestionar turnos

**Prioridad:** Alta  
**Estimación:** 5 puntos

**Criterios de Aceptación:**
- El administrador debe poder ingresar: nombre, correo, teléfono, rol y servicios asignados
- El sistema debe generar una contraseña temporal y enviarla por correo
- El empleado debe cambiar la contraseña en el primer inicio de sesión
- El administrador debe poder asignar permisos específicos al empleado
- Se debe poder desactivar/activar cuentas de empleados sin eliminarlas
- El sistema debe validar que el correo no esté registrado previamente

---

#### **US-006: Gestión de roles y permisos**
**Como** administrador del sistema  
**Quiero** definir roles y permisos específicos  
**Para** controlar el acceso a diferentes funcionalidades

**Prioridad:** Media  
**Estimación:** 8 puntos

**Criterios de Aceptación:**
- Debe existir tres roles principales: Cliente, Empleado, Administrador
- Cada rol debe tener permisos predefinidos
- El administrador debe poder crear roles personalizados
- Los permisos deben incluir: crear, leer, actualizar, eliminar turnos y configuraciones
- El sistema debe validar permisos en cada operación del backend
- Los cambios en roles deben reflejarse inmediatamente en las sesiones activas

---

#### **US-007: Cierre de sesión y revocación de tokens**
**Como** usuario autenticado  
**Quiero** cerrar sesión de forma segura  
**Para** proteger mi cuenta cuando no esté usando la aplicación

**Prioridad:** Media  
**Estimación:** 2 puntos

**Criterios de Aceptación:**
- El usuario debe poder cerrar sesión desde cualquier página
- El token JWT debe invalidarse en el servidor
- El usuario debe ser redirigido a la página de inicio de sesión
- Debe existir opción de "cerrar todas las sesiones activas"
- Los datos locales del navegador deben limpiarse al cerrar sesión

---

#### **US-008: Historial de actividad de usuario**
**Como** usuario autenticado  
**Quiero** ver un registro de mis accesos y actividades  
**Para** monitorear la seguridad de mi cuenta

**Prioridad:** Baja  
**Estimación:** 3 puntos

**Criterios de Aceptación:**
- El sistema debe registrar: fecha, hora, IP y dispositivo de cada inicio de sesión
- El usuario debe poder ver los últimos 20 accesos a su cuenta
- Se debe mostrar alerta si hay actividad sospechosa desde ubicaciones desconocidas
- El usuario debe poder cerrar sesiones activas remotas
- El historial debe incluir acciones importantes (cambio de contraseña, modificación de datos)

---

## **ÉPICA 2: Gestión de Agenda y Disponibilidad**

**Descripción:** Desarrollar el sistema central de gestión de horarios, calendarios y disponibilidad de empleados y servicios, con optimización mediante caché Redis.

### Historias de Usuario

#### **US-009: Configuración de horarios de negocio**
**Como** administrador del negocio  
**Quiero** configurar los horarios de atención del establecimiento  
**Para** definir cuándo está disponible el servicio

**Prioridad:** Alta  
**Estimación:** 5 puntos

**Criterios de Aceptación:**
- El administrador debe poder definir horarios por día de la semana
- Debe poder configurar múltiples bloques horarios por día (ejemplo: mañana y tarde)
- El sistema debe permitir configurar días festivos y cierres especiales
- Los cambios deben reflejarse inmediatamente en el calendario de disponibilidad
- Debe poder definir diferentes horarios para servicios específicos
- El sistema debe validar que los horarios de cierre sean posteriores a los de apertura

---

#### **US-010: Asignación de horarios a empleados**
**Como** administrador del negocio  
**Quiero** definir los horarios de trabajo de cada empleado  
**Para** organizar la disponibilidad del personal

**Prioridad:** Alta  
**Estimación:** 8 puntos

**Criterios de Aceptación:**
- El administrador debe poder asignar turnos semanales a cada empleado
- Debe poder definir horarios diferentes por día de la semana
- El sistema debe permitir asignar descansos y pausas durante el día
- Debe poder marcar ausencias, vacaciones o días libres
- El sistema debe validar que no haya sobreposición de horarios
- Los cambios deben sincronizarse con el calendario de disponibilidad
- Debe existir vista de calendario mensual con todos los empleados

---

#### **US-011: Visualización de calendario de disponibilidad**
**Como** cliente  
**Quiero** ver un calendario con los horarios disponibles  
**Para** elegir el mejor momento para mi reserva

**Prioridad:** Alta  
**Estimación:** 8 puntos

**Criterios de Aceptación:**
- El cliente debe ver un calendario mensual con días disponibles resaltados
- Al seleccionar un día, debe mostrar los horarios disponibles en intervalos de 30 minutos
- Los horarios ya reservados deben aparecer bloqueados o en gris
- El calendario debe filtrar por tipo de servicio seleccionado
- Debe mostrar el empleado disponible para cada horario (opcional)
- La consulta debe responder desde caché Redis en menos de 300ms
- El calendario debe actualizarse en tiempo real si hay nuevas reservas

---

#### **US-012: Bloqueo de horarios por el administrador**
**Como** administrador del negocio  
**Quiero** bloquear horarios específicos manualmente  
**Para** reservar tiempo para mantenimiento, reuniones o situaciones especiales

**Prioridad:** Media  
**Estimación:** 5 puntos

**Criterios de Aceptación:**
- El administrador debe poder seleccionar fechas y horarios específicos para bloquear
- Debe poder agregar un motivo o nota al bloqueo
- Los horarios bloqueados no deben aparecer disponibles para clientes
- Debe poder desbloquear horarios previamente bloqueados
- El sistema debe validar que no haya reservas confirmadas en el horario a bloquear
- Se debe enviar notificación a empleados afectados por el bloqueo

---

#### **US-013: Configuración de duración de servicios**
**Como** administrador del negocio  
**Quiero** definir la duración de cada tipo de servicio  
**Para** calcular correctamente la disponibilidad y evitar solapamientos

**Prioridad:** Alta  
**Estimación:** 5 puntos

**Criterios de Aceptación:**
- El administrador debe poder crear servicios con nombre, descripción y duración (15, 30, 45, 60+ minutos)
- Debe poder definir tiempo de preparación/limpieza entre servicios
- El sistema debe usar esta información para calcular slots disponibles
- Debe poder asignar precios a cada servicio
- Los servicios deben poder tener variaciones (corte básico, corte premium, etc.)
- Debe poder activar/desactivar servicios sin eliminarlos

---

#### **US-014: Asignación de servicios a empleados**
**Como** administrador del negocio  
**Quiero** asignar qué servicios puede realizar cada empleado  
**Para** asegurar que solo personal capacitado atienda servicios específicos

**Prioridad:** Media  
**Estimación:** 5 puntos

**Criterios de Aceptación:**
- El administrador debe poder seleccionar múltiples servicios por empleado
- El sistema debe filtrar disponibilidad según empleados capacitados para el servicio
- Debe poder establecer nivel de experiencia o especialización por empleado
- Los clientes deben poder filtrar empleados según el servicio deseado
- Debe existir validación que impida reservar un servicio con empleado no capacitado

---

#### **US-015: Caché de disponibilidad en Redis**
**Como** desarrollador del sistema  
**Quiero** implementar caché de consultas de disponibilidad en Redis  
**Para** mejorar el rendimiento y reducir carga en la base de datos

**Prioridad:** Alta  
**Estimación:** 8 puntos

**Criterios de Aceptación:**
- El sistema debe almacenar en Redis la disponibilidad de los próximos 30 días
- El caché debe actualizarse automáticamente cuando se crea, modifica o cancela una reserva
- Las consultas de disponibilidad deben buscar primero en Redis
- Si el dato no está en caché, debe consultar PostgreSQL y luego cachear el resultado
- El caché debe tener TTL (Time To Live) de 1 hora
- Debe existir endpoint administrativo para limpiar caché manualmente
- El sistema debe monitorear hit rate del caché (objetivo: >80%)

---

#### **US-016: Vista de agenda diaria para empleados**
**Como** empleado  
**Quiero** ver mi agenda del día con todos mis turnos programados  
**Para** organizarme y preparar mi jornada laboral

**Prioridad:** Media  
**Estimación:** 5 puntos

**Criterios de Aceptación:**
- El empleado debe ver lista cronológica de sus turnos del día
- Cada turno debe mostrar: hora, cliente, servicio, duración y estado
- Debe poder ver detalles del cliente y notas especiales
- La vista debe actualizarse automáticamente si hay cambios
- Debe poder filtrar por fecha (hoy, mañana, semana)
- Debe poder marcar turnos como completados o no presentados
- Debe existir indicador visual de tiempo restante para el próximo turno

---

## **ÉPICA 3: Reservas y Gestión de Turnos**

**Descripción:** Implementar el flujo completo de reservas de turnos, incluyendo creación, modificación, cancelación y confirmación de citas por parte de clientes y administradores.

### Historias de Usuario

#### **US-017: Creación de reserva por cliente**
**Como** cliente autenticado  
**Quiero** reservar un turno seleccionando servicio, fecha y hora  
**Para** asegurar mi atención en el negocio

**Prioridad:** Alta  
**Estimación:** 8 puntos

**Criterios de Aceptación:**
- El cliente debe seleccionar: tipo de servicio, fecha, hora y empleado (opcional)
- El sistema debe validar disponibilidad en tiempo real antes de confirmar
- Debe poder agregar notas o solicitudes especiales
- El sistema debe prevenir dobles reservas mediante locks en base de datos
- Se debe generar código único de confirmación
- Se debe enviar confirmación por email y/o SMS al cliente
- El turno debe guardarse con estado "confirmado"
- El caché de disponibilidad debe actualizarse inmediatamente

---

#### **US-018: Modificación de reserva por cliente**
**Como** cliente con reserva confirmada  
**Quiero** cambiar la fecha u hora de mi turno  
**Para** adaptarme a cambios en mi agenda

**Prioridad:** Media  
**Estimación:** 5 puntos

**Criterios de Aceptación:**
- El cliente debe poder modificar reservas con al menos 2 horas de anticipación
- Debe poder cambiar fecha, hora o servicio
- El sistema debe validar nueva disponibilidad antes de confirmar el cambio
- Se debe enviar notificación de modificación al cliente y al negocio
- El código de confirmación debe mantenerse
- Debe quedar registro del cambio en el historial
- Si el cambio no es posible, debe ofrecer alternativas cercanas

---

#### **US-019: Cancelación de reserva por cliente**
**Como** cliente con reserva confirmada  
**Quiero** cancelar mi turno si no puedo asistir  
**Para** liberar el horario y notificar al negocio

**Prioridad:** Alta  
**Estimación:** 5 puntos

**Criterios de Aceptación:**
- El cliente debe poder cancelar con al menos 2 horas de anticipación
- Debe ingresar motivo de cancelación (opcional)
- El sistema debe cambiar el estado de la reserva a "cancelado"
- Se debe enviar confirmación de cancelación al cliente
- El horario debe liberarse inmediatamente en el calendario
- El caché debe actualizarse para mostrar disponibilidad
- Debe existir política de penalización por cancelaciones frecuentes
- Si la reserva incluía pago anticipado, debe iniciarse proceso de reembolso

---

#### **US-020: Creación de reserva por administrador**
**Como** administrador del negocio  
**Quiero** crear reservas manualmente para clientes  
**Para** registrar turnos tomados por teléfono o presencialmente

**Prioridad:** Alta  
**Estimación:** 5 puntos

**Criterios de Aceptación:**
- El administrador debe poder buscar cliente existente o crear uno nuevo
- Debe poder seleccionar cualquier horario disponible u ocupado (con advertencia)
- Debe poder asignar empleado específico
- Puede marcar la reserva como "pagada" o "pendiente de pago"
- Debe poder agregar notas internas no visibles para el cliente
- El sistema debe enviar confirmación al cliente si tiene email/teléfono registrado
- Debe poder crear múltiples reservas consecutivas para el mismo cliente

---

#### **US-021: Visualización de historial de reservas**
**Como** cliente autenticado  
**Quiero** ver todas mis reservas pasadas y futuras  
**Para** llevar control de mis citas

**Prioridad:** Media  
**Estimación:** 3 puntos

**Criterios de Aceptación:**
- El cliente debe ver lista de todas sus reservas ordenadas por fecha
- Debe poder filtrar por: próximas, pasadas, canceladas
- Cada reserva debe mostrar: fecha, hora, servicio, empleado, estado y precio
- Debe poder acceder a detalles completos de cada reserva
- Las reservas futuras deben tener opciones de modificar/cancelar
- Debe poder descargar comprobante en PDF de reservas pasadas

---

#### **US-022: Confirmación de asistencia por cliente**
**Como** cliente con reserva próxima  
**Quiero** confirmar mi asistencia al turno  
**Para** informar al negocio que sí voy a presentarme

**Prioridad:** Baja  
**Estimación:** 3 puntos

**Criterios de Aceptación:**
- El sistema debe enviar recordatorio 24 horas antes con opción de confirmar
- El cliente debe poder confirmar con un clic desde el email/SMS
- El estado de la reserva debe cambiar a "confirmada por cliente"
- Si no confirma, la reserva permanece activa pero marcada como "sin confirmar"
- El negocio debe poder ver qué reservas fueron confirmadas
- Debe existir configuración para hacer la confirmación obligatoria u opcional

---

#### **US-023: Gestión de lista de espera**
**Como** cliente  
**Quiero** inscribirme en lista de espera si no hay horarios disponibles  
**Para** ser notificado si se libera un cupo

**Prioridad:** Baja  
**Estimación:** 5 puntos

**Criterios de Aceptación:**
- El cliente debe poder inscribirse en lista de espera especificando fecha preferida
- Debe poder seleccionar rango de horarios aceptables
- Si se cancela una reserva que coincide con preferencias, el sistema debe notificar automáticamente
- El cliente tiene 1 hora para confirmar antes de notificar al siguiente en lista
- Debe poder ver su posición en la lista de espera
- Debe poder salir de la lista de espera en cualquier momento
- El administrador debe poder ver y gestionar lista de espera

---

#### **US-024: Marcar estado final de reserva por empleado**
**Como** empleado  
**Quiero** marcar el estado final de cada turno (completado, no presentado, cancelado)  
**Para** mantener registros precisos de atención

**Prioridad:** Media  
**Estimación:** 3 puntos

**Criterios de Aceptación:**
- El empleado debe poder marcar turno como: "completado", "no se presentó", "cancelado en el momento"
- Solo debe poder marcar turnos asignados a él
- Debe poder agregar notas sobre la atención brindada
- El sistema debe registrar timestamp del cambio de estado
- Los turnos marcados como "no presentado" deben generar estadística de ausentismo
- Debe poder revertir estado si se equivocó (con registro de auditoría)

---

## **ÉPICA 4: Pagos y Facturación**

**Descripción:** Integrar sistema de pagos anticipados mediante pasarelas homologadas (Stripe/MercadoPago/PayPal) en modo sandbox y gestionar facturación de servicios.

### Historias de Usuario

#### **US-025: Configuración de métodos de pago**
**Como** administrador del negocio  
**Quiero** configurar las pasarelas de pago disponibles  
**Para** que los clientes puedan pagar sus reservas en línea

**Prioridad:** Alta  
**Estimación:** 8 puntos

**Criterios de Aceptación:**
- El administrador debe poder activar/desactivar Stripe, MercadoPago o PayPal
- Debe poder ingresar credenciales API de cada pasarela (modo sandbox)
- El sistema debe validar las credenciales antes de activar la pasarela
- Debe poder configurar qué servicios requieren pago anticipado obligatorio
- Debe poder establecer porcentaje de pago anticipado (50%, 100%)
- El sistema debe soportar múltiples monedas configurables
- Debe existir modo de prueba claramente identificado

---

#### **US-026: Pago anticipado de reserva por cliente**
**Como** cliente que está reservando un turno  
**Quiero** realizar el pago anticipado mediante tarjeta o método digital  
**Para** confirmar y asegurar mi reserva

**Prioridad:** Alta  
**Estimación:** 13 puntos

**Criterios de Aceptación:**
- El cliente debe poder elegir entre las pasarelas de pago habilitadas
- Debe poder ingresar datos de tarjeta de forma segura (sin almacenamiento en nuestro servidor)
- El sistema debe procesar el pago y recibir confirmación de la pasarela
- Si el pago es exitoso, la reserva se confirma automáticamente
- Si el pago falla, la reserva no se crea y se muestra mensaje de error
- Debe generarse comprobante de pago descargable en PDF
- El cliente debe recibir confirmación de pago por email
- Los datos sensibles de pago nunca deben almacenarse en nuestra base de datos

---

#### **US-027: Reembolso de pago por cancelación**
**Como** cliente que canceló una reserva pagada  
**Quiero** recibir reembolso según la política del negocio  
**Para** recuperar mi dinero si cancelo con suficiente anticipación

**Prioridad:** Media  
**Estimación:** 8 puntos

**Criterios de Aceptación:**
- El sistema debe aplicar política de reembolso configurable por el negocio
- Si cancela con >48 horas: reembolso 100%
- Si cancela entre 24-48 horas: reembolso 50%
- Si cancela con <24 horas: sin reembolso
- El reembolso debe procesarse automáticamente a través de la misma pasarela
- El cliente debe recibir confirmación de reembolso con tiempo estimado de acreditación
- El administrador debe poder autorizar excepciones de reembolso manual
- Debe quedar registro completo de la transacción y reembolso

---

#### **US-028: Visualización de historial de pagos**
**Como** cliente autenticado  
**Quiero** ver el historial de todos mis pagos realizados  
**Para** llevar control de mis gastos en el servicio

**Prioridad:** Baja  
**Estimación:** 3 puntos

**Criterios de Aceptación:**
- El cliente debe ver lista de todos sus pagos ordenados por fecha
- Cada pago debe mostrar: fecha, monto, método, concepto, estado
- Debe poder descargar comprobante de cada pago
- Debe poder filtrar por rango de fechas
- Los reembolsos deben aparecer claramente identificados
- Debe mostrar pagos pendientes o fallidos con opción de reintentar

---

#### **US-029: Panel de control financiero para administrador**
**Como** administrador del negocio  
**Quiero** ver un dashboard con resumen de ingresos y transacciones  
**Para** monitorear la salud financiera del negocio

**Prioridad:** Media  
**Estimación:** 8 puntos

**Criterios de Aceptación:**
- Debe mostrar total de ingresos del día, semana, mes y año
- Debe mostrar gráfico de evolución de ingresos en el tiempo
- Debe listar transacciones pendientes, completadas y fallidas
- Debe mostrar métodos de pago más utilizados
- Debe poder exportar reportes en Excel/CSV
- Debe mostrar comisiones cobradas por las pasarelas
- Debe poder filtrar por rango de fechas y tipo de servicio
- Debe mostrar tasa de cancelación y reembolsos

---

#### **US-030: Procesamiento de pago en el local**
**Como** empleado o administrador  
**Quiero** registrar pagos realizados presencialmente  
**Para** mantener registro completo de ingresos

**Prioridad:** Media  
**Estimación:** 5 puntos

**Criterios de Aceptación:**
- Debe poder registrar pago en efectivo, tarjeta de débito/crédito o transferencia
- Debe asociar el pago a una reserva existente
- Debe poder generar recibo o ticket de pago
- El pago debe reflejarse en el panel financiero
- Debe poder registrar pagos parciales
- Debe existir caja diaria con arqueo de efectivo
- Los pagos presenciales deben distinguirse de los online en reportes

---

#### **US-031: Gestión de descuentos y promociones**
**Como** administrador del negocio  
**Quiero** crear códigos de descuento y promociones  
**Para** incentivar reservas y fidelizar clientes

**Prioridad:** Baja  
**Estimación:** 8 puntos

**Criterios de Aceptación:**
- El administrador debe poder crear cupones con código único
- Debe poder definir: porcentaje o monto fijo de descuento
- Debe poder establecer fecha de inicio y fin de validez
- Debe poder limitar usos totales o por usuario
- Debe poder aplicar a servicios específicos o todos
- Los clientes deben poder ingresar código al momento de reservar y pagar
- El sistema debe validar cupón y aplicar descuento antes del pago
- Debe existir reporte de uso de cupones y efectividad de promociones

---

#### **US-032: Facturación electrónica**
**Como** cliente que realizó un pago  
**Quiero** recibir factura electrónica del servicio  
**Para** contar con respaldo fiscal de la transacción

**Prioridad:** Baja  
**Estimación:** 13 puntos

**Criterios de Aceptación:**
- El cliente debe poder solicitar factura ingresando datos fiscales
- Debe poder guardar datos fiscales en su perfil para uso futuro
- El sistema debe generar factura en formato XML y PDF según normativa local
- La factura debe incluir: datos del negocio, datos del cliente, detalle del servicio, impuestos
- Debe poder descargar factura desde su historial de pagos
- El administrador debe poder gestionar series de facturación
- Debe existir reporte de facturas emitidas para declaraciones fiscales

---

## **ÉPICA 5: Notificaciones y Comunicaciones**

**Descripción:** Implementar sistema completo de notificaciones por email y SMS utilizando colas de mensajería (RabbitMQ/Kafka) para confirmaciones, recordatorios y alertas.

### Historias de Usuario

#### **US-033: Configuración de preferencias de notificación**
**Como** usuario registrado  
**Quiero** configurar cómo y cuándo recibir notificaciones  
**Para** controlar las comunicaciones del sistema

**Prioridad:** Media  
**Estimación:** 5 puntos

**Criterios de Aceptación:**
- El usuario debe poder activar/desactivar notificaciones por email
- Debe poder activar/desactivar notificaciones por SMS
- Debe poder elegir qué tipos de notificaciones recibir: confirmaciones, recordatorios, promociones, cambios
- Debe poder establecer horario preferido para recordatorios
- Debe poder pausar notificaciones por un período determinado
- Las preferencias deben respetarse en todos los envíos
- Debe existir opción de darse de baja de todas las comunicaciones marketing

---

#### **US-034: Envío de confirmación de reserva**
**Como** cliente que acaba de reservar un turno  
**Quiero** recibir confirmación inmediata por email y/o SMS  
**Para** tener registro y seguridad de mi reserva

**Prioridad:** Alta  
**Estimación:** 8 puntos

**Criterios de Aceptación:**
- El sistema debe enviar confirmación dentro de los 30 segundos posteriores a la reserva
- El mensaje debe incluir: código de confirmación, fecha, hora, servicio, empleado, dirección del negocio
- Debe incluir botones/enlaces para modificar o cancelar la reserva
- El email debe tener formato HTML responsive
- El SMS debe ser conciso (máximo 160 caracteres) con enlace a detalles
- Los envíos deben encolarse en RabbitMQ para procesamiento asíncrono
- Debe existir reintento automático en caso de fallo de envío (hasta 3 intentos)
- Debe registrarse estado de envío (enviado, entregado, fallido)

---

#### **US-035: Envío de recordatorio previo a la cita**
**Como** cliente con reserva confirmada  
**Quiero** recibir recordatorio antes de mi turno  
**Para** no olvidar mi cita

**Prioridad:** Alta  
**Estimación:** 8 puntos

**Criterios de Aceptación:**
- El sistema debe enviar recordatorio 24 horas antes del turno
- Debe enviar segundo recordatorio 2 horas antes (opcional, configurable)
- El mensaje debe incluir toda la información de la reserva
- Debe incluir opción de confirmar asistencia con un clic
- Debe incluir enlace rápido para cancelar si es necesario
- Los recordatorios deben programarse mediante job scheduler (Cron/Spring Scheduler)
- No debe enviar recordatorio si la reserva fue cancelada
- Debe respetar preferencias de notificación del usuario

---

#### **US-036: Notificación de cancelación o modificación**
**Como** cliente cuya reserva fue modificada o cancelada  
**Quiero** recibir notificación inmediata  
**Para** estar informado de los cambios

**Prioridad:** Alta  
**Estimación:** 5 puntos

**Criterios de Aceptación:**
- El sistema debe enviar notificación inmediata ante cualquier cambio
- Debe especificar claramente qué cambió (fecha, hora, empleado)
- Si fue cancelada por el negocio, debe indicar motivo si está disponible
- Debe incluir disculpas y ofrecer opciones alternativas
- Si fue modificación, debe mostrar datos antiguos y nuevos
- El tono del mensaje debe ser apropiado según quién hizo el cambio
- Debe incluir contacto del negocio para consultas

---

#### **US-037: Sistema de cola de mensajes con RabbitMQ**
**Como** desarrollador del sistema  
**Quiero** implementar cola de mensajes para notificaciones  
**Para** garantizar envío confiable y desacoplado de notificaciones

**Prioridad:** Alta  
**Estimación:** 13 puntos

**Criterios de Aceptación:**
- El sistema debe implementar RabbitMQ o Kafka como message broker
- Debe existir cola separada para emails y SMS
- Debe existir cola de prioridad para notificaciones urgentes
- Los microservicios deben publicar eventos en lugar de enviar directamente
- El servicio de notificaciones debe consumir mensajes de las colas
- Debe implementar patrón de reintentos con backoff exponencial
- Los mensajes fallidos deben ir a cola de "dead letter" para análisis
- Debe existir monitoring de estado de colas y tasa de procesamiento
- El sistema debe soportar al menos 1000 notificaciones por minuto

---

#### **US-038: Envío de notificaciones al negocio**
**Como** administrador del negocio  
**Quiero** recibir notificaciones de eventos importantes  
**Para** estar al tanto de lo que sucede en el sistema

**Prioridad:** Media  
**Estimación:** 5 puntos

**Criterios de Aceptación:**
- El administrador debe recibir notificación de nuevas reservas
- Debe recibir alerta de cancelaciones de último momento
- Debe recibir resumen diario de actividad
- Debe recibir alertas de errores críticos del sistema
- Debe poder configurar umbrales para alertas (ejemplo: si cancelaciones >10%)
- Las notificaciones urgentes deben llegar por SMS y email
- Debe poder delegar notificaciones a múltiples administradores
- Debe existir dashboard de notificaciones pendientes de revisar

---

#### **US-039: Notificaciones push en tiempo real**
**Como** usuario con la aplicación abierta  
**Quiero** recibir notificaciones en tiempo real en la interfaz  
**Para** estar informado instantáneamente sin revisar email

**Prioridad:** Baja  
**Estimación:** 13 puntos

**Criterios de Aceptación:**
- El sistema debe implementar WebSockets o Server-Sent Events
- Las notificaciones deben aparecer como toast/snackbar en la interfaz
- Debe existir centro de notificaciones con historial
- Las notificaciones no leídas deben mostrar badge con contador
- El usuario debe poder marcar como leídas o eliminar notificaciones
- Debe soportar notificaciones push del navegador (con permiso del usuario)
- Las notificaciones deben persistir en base de datos
- Debe existir sistema de prioridad visual (info, warning, error, success)

---

#### **US-040: Campañas de comunicación masiva**
**Como** administrador del negocio  
**Quiero** enviar comunicaciones masivas a mis clientes  
**Para** informar novedades, promociones o cambios importantes

**Prioridad:** Baja  
**Estimación:** 8 puntos

**Criterios de Aceptación:**
- El administrador debe poder crear campañas de email o SMS
- Debe poder segmentar audiencia por: todos los clientes, clientes activos, clientes inactivos, por servicio
- Debe poder usar plantillas predefinidas o crear mensaje personalizado
- Debe poder programar envío para fecha/hora específica
- El sistema debe respetar preferencias de marketing de cada usuario
- Debe incluir opción de "darse de baja" en cada mensaje
- Debe mostrar estadísticas de campaña: enviados, abiertos, clicks, conversiones
- El envío masivo debe procesarse en lotes para no saturar el sistema

---

## **Resumen del Backlog**

### Estadísticas Generales
- **Total de Épicas:** 5
- **Total de Historias de Usuario:** 40
- **Distribución por Épica:**
  - Épica 1 (Gestión de Usuarios): 8 historias
  - Épica 2 (Agenda y Disponibilidad): 8 historias
  - Épica 3 (Reservas y Turnos): 8 historias
  - Épica 4 (Pagos y Facturación): 8 historias
  - Épica 5 (Notificaciones): 8 historias

### Priorización Sugerida

**Sprint 1 - Fundamentos (Semanas 1-2)**
- US-001, US-002, US-003 (Autenticación básica)
- US-009, US-010 (Configuración inicial de agenda)
- US-013 (Servicios)

**Sprint 2 - Reservas Core (Semanas 3-4)**
- US-011 (Visualización de calendario)
- US-017 (Creación de reservas)
- US-019 (Cancelación de reservas)
- US-034 (Confirmaciones)

**Sprint 3 - Gestión Avanzada (Semanas 5-6)**
- US-015 (Caché Redis)
- US-018 (Modificación de reservas)
- US-020 (Reservas por admin)
- US-037 (Cola de mensajes)

**Sprint 4 - Pagos (Semanas 7-8)**
- US-025, US-026 (Integración de pagos)
- US-027 (Reembolsos)
- US-029 (Panel financiero)

**Sprint 5 - Notificaciones y Finalización (Semanas 9-10)**
- US-035 (Recordatorios)
- US-036 (Notificaciones de cambios)
- US-016 (Vista empleados)
- US-021 (Historial cliente)

### Notas Técnicas
- Las estimaciones están en puntos de historia (escala Fibonacci)
- Se recomienda revisar y refinar este backlog en sesión de grooming con el equipo
- Las dependencias técnicas deben considerarse al planificar sprints
- Algunas historias pueden dividirse en tareas técnicas más pequeñas durante la planificación del sprint