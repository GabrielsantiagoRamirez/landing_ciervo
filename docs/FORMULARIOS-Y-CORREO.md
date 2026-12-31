# Formularios de registro y envío de correo

Este documento explica cómo funcionan los formularios de **registro de comercios**
y **prerregistro de usuarios** de la landing de Ciervo Club, y cómo configurar el
envío de correo de forma segura en Netlify.

## Arquitectura

- **Frontend:** Flutter Web. Los formularios son widgets Flutter que hacen
  `POST` de JSON al mismo origen.
  - Comercios: `lib/features/registration/widgets/commerce_registration_section.dart`
  - Usuarios: `lib/features/registration/widgets/user_registration_section.dart`
  - Servicio HTTP reutilizable: `lib/core/services/registration_service.dart`
  - Campos reutilizables: `lib/shared/forms/ciervo_form_fields.dart`
- **Backend (serverless):** Netlify Functions con Nodemailer.
  - `netlify/functions/register-commerce.js`
  - `netlify/functions/register-user.js`
  - Utilidades compartidas: `netlify/functions/_utils.js`
- **Endpoints (mismo origen):**
  - `/.netlify/functions/register-commerce`
  - `/.netlify/functions/register-user`

Ninguna credencial vive en el frontend. Las contraseñas SMTP solo existen como
variables de entorno en Netlify.

## Variables de entorno requeridas

Ver `.env.example`. Se configuran en **Netlify → Site configuration →
Environment variables** (no en el repositorio):

| Variable | Descripción | Ejemplo |
| --- | --- | --- |
| `SMTP_HOST` | Servidor SMTP | `smtp.gmail.com` |
| `SMTP_PORT` | Puerto SMTP | `587` |
| `SMTP_SECURE` | `true` solo si usas TLS directo (puerto 465) | `false` |
| `SMTP_USER` | Correo remitente | `tucorreo@gmail.com` |
| `SMTP_PASS` | **Contraseña de aplicación** de Google | `xxxx xxxx xxxx xxxx` |
| `CONTACT_RECIPIENT_EMAIL` | Correo que recibe las solicitudes | `contacto@ciervo.club` |
| `ALLOWED_ORIGIN` | Origen(es) permitido(s) para CORS | `https://ciervo.club` |

> Para varios orígenes, sepáralos con comas:
> `ALLOWED_ORIGIN=https://ciervo.club,https://www.ciervo.club`

## Cómo crear una contraseña de aplicación de Google

1. Activa la **verificación en dos pasos** en tu cuenta de Google.
2. Entra a <https://myaccount.google.com/apppasswords>.
3. Crea una contraseña de aplicación (por ejemplo, nombre "Ciervo Netlify").
4. Copia los 16 caracteres y pégalos en `SMTP_PASS` en Netlify (los espacios no
   importan).
5. **Nunca** uses la contraseña normal de la cuenta ni la escribas en el código.

> Si una contraseña de aplicación se filtra o se comparte, **revócala** desde
> esa misma pantalla y genera una nueva.

## Configurar variables en Netlify (paso a paso)

1. Ve a tu sitio en Netlify.
2. `Site configuration` → `Environment variables` → `Add a variable`.
3. Agrega cada variable de la tabla anterior con su valor real.
4. Marca el alcance (scope) para **Functions** (y Builds si aplica).
5. Vuelve a desplegar el sitio (`Deploys` → `Trigger deploy`) para que las
   funciones tomen los nuevos valores.

## Despliegue del frontend en Netlify

Netlify no incluye Flutter por defecto. Hay dos opciones:

1. **Build en Netlify (configurado en `netlify.toml`):** clona Flutter estable y
   ejecuta `flutter build web --release`. `publish = build/web`.
2. **Build local + deploy del directorio:** ejecuta `flutter build web --release`
   en tu máquina y despliega `build/web`. En ese caso puedes dejar vacío el
   `command` de `netlify.toml`.

## Probar localmente

Requiere [Netlify CLI](https://docs.netlify.com/cli/get-started/):

```bash
npm install
npm install -g netlify-cli   # si no lo tienes
flutter build web --release
netlify dev
```

`netlify dev` sirve `build/web` y expone las funciones en
`http://localhost:8888/.netlify/functions/register-commerce`.

Para las variables en local, crea un archivo `.env` (ya está en `.gitignore`)
con las mismas claves de `.env.example`.

Prueba manual de una función:

```bash
curl -X POST http://localhost:8888/.netlify/functions/register-user \
  -H "Content-Type: application/json" \
  -d '{"formType":"user","name":"Prueba","email":"test@example.com","country":"Colombia","city":"Bogotá","interests":["Eventos"],"elapsedMs":5000}'
```

## Probar en producción

1. Diligencia el formulario en la landing publicada.
2. Verifica que llegue el **correo interno** a `CONTACT_RECIPIENT_EMAIL` y el
   **correo de confirmación** al correo ingresado.
3. Revisa `Deploys` → función → `Functions log` en Netlify si algo falla.

## Cambiar el correo receptor

Actualiza la variable `CONTACT_RECIPIENT_EMAIL` en Netlify y vuelve a desplegar.
No requiere cambios de código.

## Si Gmail rechaza el acceso

- Confirma que usas una **contraseña de aplicación** (no la normal).
- Verifica que la verificación en dos pasos esté activa.
- Revisa `SMTP_PORT`/`SMTP_SECURE` (Gmail: `587`/`false` con STARTTLS, o
  `465`/`true`).
- Considera usar un proveedor transaccional (SendGrid, Resend, Mailgun) si el
  volumen crece; solo cambia las variables SMTP.

## Revisar logs sin exponer datos sensibles

- Las funciones **no** registran contraseñas, variables completas, tokens ni
  datos personales completos.
- Los errores devuelven un mensaje genérico al frontend (sin stack traces).
- En Netlify: `Deploys` → selecciona el deploy → `Functions` → logs.

## Protección contra spam

- **Honeypot:** campo oculto `company`. Si llega con contenido, la función
  responde de forma neutra y no envía correo.
- **Tiempo mínimo:** envíos en menos de 1.2 s se descartan silenciosamente.
- **Validación y saneado** en el servidor, con límites de longitud.
- **CORS** restringido a `ALLOWED_ORIGIN`.
- Estructura lista para añadir **Cloudflare Turnstile** o reCAPTCHA más adelante
  (validando el token en `_utils.js`).

## Privacidad

- Checkbox obligatorio de aceptación de la Política de Privacidad (enlaza a
  `/privacy`).
- Consentimiento de marketing **opcional** y desmarcado por defecto.
- No se guardan datos personales en `localStorage` ni se envían a analítica.
