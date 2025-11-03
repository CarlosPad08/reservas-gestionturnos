

# Documento de Arquitectura del Sistema de Reservas y Gestión de Turnos

## 1. Introducción  
Este documento describe la arquitectura inicial del sistema de reservas y gestión de turnos para servicios locales, incluyendo requisitos funcionales, requisitos de calidad y restricciones clave que deben ser consideradas en el diseño del software.

**Equipo:** _Equipo de Desarrollo 3_  
**Integrantes:**
- Andres Rojas
- Carlos Padilla
- Carlos Gutiérrez
- Jersson Gutiérrez
- Juan Camilo Gutierrez

**Fecha:** _22/09/2025_  

---

## 2. Requisitos Funcionales  
Los requisitos funcionales se presentan en forma de **historias de usuario**, especificando los **criterios de aceptación**.

### **Historias de Usuario**
| **ID**    | **Historia de Usuario**                                                                                                           | **Criterios de Aceptación**                                                                                                                                                                                                                                                                                            |
| --------- | --------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **US-01** | Como cliente, quiero registrarme e iniciar sesión en la plataforma para acceder a mi historial de turnos y realizar nuevas reservas. | - El usuario debe ingresar un correo y contraseña válidos.<br>- Si las credenciales son correctas, el usuario es redirigido a su perfil.<br>- Si las credenciales son incorrectas, se muestra un mensaje de error sin revelar detalles específicos.<br>- El usuario puede solicitar un restablecimiento de contraseña.<br>- Los nuevos usuarios deben poder registrarse con datos básicos (nombre, correo, teléfono). |
| **US-02** | Como cliente, quiero reservar un turno en línea para un servicio específico, para evitar tener que llamar por teléfono o ir presencialmente. | - El cliente debe poder ver un calendario con horarios disponibles.<br>- El cliente debe seleccionar un servicio, fecha y hora específica.<br>- El sistema debe confirmar la disponibilidad antes de confirmar la reserva.<br>- Se debe enviar una confirmación por email o SMS al cliente.<br>- El cliente debe poder cancelar o modificar la reserva con al menos 2 horas de anticipación. |
| **US-03** | Como administrador del negocio, quiero gestionar la disponibilidad de horarios y empleados, para optimizar la agenda y evitar conflictos de turnos. | - El administrador debe poder configurar horarios de trabajo por empleado.<br>- Debe poder bloquear horarios por vacaciones, feriados o ausencias.<br>- Puede asignar empleados específicos a servicios determinados.<br>- El sistema debe mostrar estadísticas de ocupación y turnos disponibles.<br>- Debe poder exportar reportes de turnos atendidos y cancelaciones. |
|           |                                                                                                                                   |                                                                                                                                                                                                                                                                                                                        |
|           |                                                                                                                                   |                                                                                                                                                                                                                                                                                                                        |

>  **Instrucciones:**  
> - Completar al menos **tres historias de usuario**.  
> - Asegurar que cada historia tenga criterios de aceptación claros y verificables.  

---

## 3. Requisitos de Calidad  
Los requisitos de calidad se presentan en forma de **historias de calidad**, siguiendo la estructura de Len Bass.

### **Historias de Calidad**
| **ID**    | **Fuente**         | **Estímulo**                                                                                         | **Artefactos**                               | **Entorno**         | **Respuesta**                                                        | **Medida de Respuesta**                                                                                 |
| --------- | ------------------ | ---------------------------------------------------------------------------------------------------- | -------------------------------------------- | ------------------- | -------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------- |
| **RQ-01** | Desarrollador      | Se solicita modificar la lógica de asignación de pedidos para incluir nuevos criterios de prioridad. | Código y configuración de reglas de negocio. | Tiempo de ejecución | Se debe modificar, probar y desplegar la nueva lógica de asignación. | El esfuerzo requerido no debe superar 2 horas de trabajo y no deben generarse más de 2 defectos nuevos. |
| **RQ-02** | Cliente            | Un cliente consulta la disponibilidad de turnos en horario pico (lunes 9:00 AM).                     | Base de datos y caché Redis.                 | Operación normal    | El sistema debe mostrar los horarios disponibles desde el caché.     | La consulta debe responder en menos de 300ms y soportar hasta 100 usuarios concurrentes.              |
| **RQ-03** | Administrador      | El sistema experimenta una falla en uno de los microservicios de notificaciones.                     | Microservicio de notificaciones.             | Falla del sistema   | El sistema debe continuar funcionando sin afectar las reservas.      | El sistema debe mantener 99.5% de disponibilidad y recuperarse automáticamente en menos de 2 minutos. |

>  **Instrucciones:**  
> - Completar al menos **tres historias de calidad**, alineadas con atributos clave como **rendimiento, escalabilidad y seguridad**.  
> - Definir cómo se medirá la respuesta esperada ante la situación planteada.  

---

## 4. Restricciones del Sistema  
Las restricciones establecen **limitaciones** en la arquitectura del sistema, ya sean tecnológicas, de negocio, regulatorias o de infraestructura.

### **Lista de Restricciones**
| **Tipo de Restricción** | **Descripción** |
|------------------------|----------------|
| Tecnológica | El sistema debe desarrollarse utilizando **Spring Boot y PostgreSQL**, debido a la infraestructura actual de la empresa y su compatibilidad con otros sistemas internos. |
| Tecnológica | El frontend debe implementarse en **Angular con Bootstrap 5** para garantizar una interfaz responsive y consistente con los estándares de la organización. |
| Tecnológica | Se debe utilizar **Redis** como sistema de caché para mejorar el rendimiento de consultas frecuentes de disponibilidad de turnos. |
| De infraestructura | El sistema debe ser desplegable mediante **Docker Compose** para facilitar el desarrollo local y la integración continua. |
| Regulatoria | Los pagos deben procesarse únicamente a través de **pasarelas homologadas (Stripe/MercadoPago/PayPal)** en modo sandbox para cumplir con normativas de seguridad financiera. |
| De negocio | El sistema debe soportar **múltiples tipos de servicios locales** (gimnasios, consultorios, barberías, salones, coworkings) con configuraciones personalizables para cada negocio. |

>  **Tipos de restricciones:**  
> - **Tecnológicas:** Lenguajes, frameworks o herramientas que deben utilizarse.  
> - **De negocio:** Normativas o estándares de la empresa.  
> - **Regulatorias:** Cumplimiento de normativas legales o de seguridad.  
> - **De infraestructura:** Limitaciones en hardware, red o almacenamiento.  


---

## 5. Formato de Entrega  
- **Formato:** Markdown (`.md`) en el repositorio de Codelabs, El documento debe llamarse `Arquitectura.md`.  
- **Extensión máxima:** 3 páginas.  

---

## **Tiempo estimado para completar el ejercicio: 50 minutos**  
**15 min** → Definir **3 historias de usuario con criterios de aceptación**.  
**15 min** → Definir **3 historias de calidad alineadas con atributos clave**.  
**10 min** → Identificar **2 restricciones relevantes**.  
**10 min** → Revisión y ajustes finales del documento.  

