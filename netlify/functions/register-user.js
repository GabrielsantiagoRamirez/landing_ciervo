'use strict';

const {
  ok,
  fail,
  json,
  sanitize,
  sanitizeList,
  escapeHtml,
  isEmail,
  isPhone,
  parseBody,
  isSpam,
  createTransporter,
  nowString,
  emailWrapper,
} = require('./_utils');

exports.handler = async function handler(event) {
  const origin =
    (event.headers && (event.headers.origin || event.headers.Origin)) || '';

  if (event.httpMethod === 'OPTIONS') {
    return json(204, {}, origin);
  }
  if (event.httpMethod !== 'POST') {
    return fail(origin, 405);
  }

  const body = parseBody(event);
  if (!body) return fail(origin, 400);

  if (isSpam(body)) return ok(origin);

  const data = {
    name: sanitize(body.name, 120),
    email: sanitize(body.email, 120),
    phone: sanitize(body.phone, 30),
    country: sanitize(body.country, 60),
    city: sanitize(body.city, 80),
    interests: sanitizeList(body.interests, 12, 80),
  };

  const requiredOk =
    data.name &&
    isEmail(data.email) &&
    data.country &&
    data.city &&
    data.interests.length > 0 &&
    (data.phone === '' || isPhone(data.phone));

  if (!requiredOk) return fail(origin, 400);

  const recipient = process.env.CONTACT_RECIPIENT_EMAIL;
  const from = process.env.SMTP_USER;
  if (!recipient || !from) return fail(origin, 500);

  const fecha = nowString();

  const rows = [
    ['Nombre', data.name],
    ['Correo', data.email],
    ['Teléfono', data.phone || '—'],
    ['País', data.country],
    ['Ciudad', data.city],
    ['Intereses', data.interests.join(', ')],
    ['Fecha y hora', fecha],
  ];

  const htmlRows = rows
    .map(
      ([label, value]) =>
        `<tr>
          <td style="padding:8px 10px;border-bottom:1px solid #2a2a2a;color:#D4AF37;font-weight:bold;vertical-align:top;width:140px;">${escapeHtml(label)}</td>
          <td style="padding:8px 10px;border-bottom:1px solid #2a2a2a;color:#E9E9E9;">${escapeHtml(value)}</td>
        </tr>`,
    )
    .join('');

  const internalHtml = emailWrapper(
    'Nuevo usuario interesado en Ciervo Club',
    `<p style="color:#B9B9B9;margin:0 0 16px;">Una persona dejó sus datos de interés (prerregistro).</p>
     <table role="presentation" width="100%" cellpadding="0" cellspacing="0" style="border-collapse:collapse;">${htmlRows}</table>`,
  );

  const internalText = rows.map(([l, v]) => `${l}: ${v}`).join('\n');

  const confirmationHtml = emailWrapper(
    `Hola, ${escapeHtml(data.name)}`,
    `<p style="color:#D7D7D7;line-height:1.6;">Gracias por unirte a la comunidad de Ciervo Club.</p>
     <p style="color:#D7D7D7;line-height:1.6;">Recibimos tus datos y te mantendremos informado para que puedas descubrir negocios, experiencias, beneficios y nuevos planes desde la aplicación.</p>
     <p style="color:#D7D7D7;line-height:1.6;">Tu próxima experiencia está más cerca.</p>
     <p style="color:#9E9E9E;margin-top:24px;">Equipo Ciervo Club</p>`,
  );

  const confirmationText =
    `Hola, ${data.name}.\n\n` +
    `Gracias por unirte a la comunidad de Ciervo Club.\n` +
    `Recibimos tus datos y te mantendremos informado para que puedas descubrir negocios, experiencias, beneficios y nuevos planes desde la aplicación.\n\n` +
    `Equipo Ciervo Club`;

  try {
    const transporter = createTransporter();
    await transporter.sendMail({
      from: `Ciervo Club <${from}>`,
      to: recipient,
      replyTo: data.email,
      subject: 'Nuevo usuario interesado en Ciervo Club',
      text: internalText,
      html: internalHtml,
    });

    await transporter.sendMail({
      from: `Ciervo Club <${from}>`,
      to: data.email,
      subject: 'Bienvenido a la comunidad Ciervo Club',
      text: confirmationText,
      html: confirmationHtml,
    });

    return ok(origin, 'Solicitud recibida correctamente.');
  } catch (_) {
    return fail(origin, 500);
  }
};
