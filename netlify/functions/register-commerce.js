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

  // Anti-spam: honeypot + tiempo mínimo. Respuesta neutra (no se envía correo).
  if (isSpam(body)) return ok(origin);

  // Saneado
  const data = {
    establishment: sanitize(body.establishment, 120),
    responsible: sanitize(body.responsible, 120),
    role: sanitize(body.role, 80),
    email: sanitize(body.email, 120),
    phone: sanitize(body.phone, 30),
    country: sanitize(body.country, 60),
    city: sanitize(body.city, 80),
    category: sanitize(body.category, 60),
    address: sanitize(body.address, 160),
    description: sanitize(body.description, 600),
    goal: sanitize(body.goal, 400),
    objectives: sanitizeList(body.objectives, 12, 80),
    website: sanitize(body.website, 160),
    social: sanitize(body.social, 120),
    branches: sanitize(body.branches, 10),
    schedule: sanitize(body.schedule, 120),
    comments: sanitize(body.comments, 500),
  };

  // Validación servidor
  const requiredOk =
    data.establishment &&
    data.responsible &&
    data.role &&
    isEmail(data.email) &&
    isPhone(data.phone) &&
    data.country &&
    data.city &&
    data.category &&
    data.address &&
    data.description &&
    data.goal &&
    data.objectives.length > 0;

  if (!requiredOk) return fail(origin, 400);

  const recipient = process.env.CONTACT_RECIPIENT_EMAIL;
  const from = process.env.SMTP_USER;
  if (!recipient || !from) return fail(origin, 500);

  const fecha = nowString();

  const rows = [
    ['Establecimiento', data.establishment],
    ['Responsable', data.responsible],
    ['Cargo', data.role],
    ['Correo', data.email],
    ['Teléfono', data.phone],
    ['País', data.country],
    ['Ciudad', data.city],
    ['Categoría', data.category],
    ['Dirección', data.address],
    ['Sitio web', data.website || '—'],
    ['Red social', data.social || '—'],
    ['Número de sedes', data.branches || '—'],
    ['Horario', data.schedule || '—'],
    ['Objetivos', data.objectives.join(', ')],
    ['Descripción', data.description],
    ['Comentarios', data.comments || '—'],
    ['Fecha y hora', fecha],
  ];

  const htmlRows = rows
    .map(
      ([label, value]) =>
        `<tr>
          <td style="padding:8px 10px;border-bottom:1px solid #2a2a2a;color:#D4AF37;font-weight:bold;vertical-align:top;width:160px;">${escapeHtml(label)}</td>
          <td style="padding:8px 10px;border-bottom:1px solid #2a2a2a;color:#E9E9E9;">${escapeHtml(value)}</td>
        </tr>`,
    )
    .join('');

  const internalHtml = emailWrapper(
    'Nueva solicitud de comercio',
    `<p style="color:#B9B9B9;margin:0 0 16px;">Se recibió una nueva solicitud de registro para comercios.</p>
     <table role="presentation" width="100%" cellpadding="0" cellspacing="0" style="border-collapse:collapse;">${htmlRows}</table>
     <p style="margin:20px 0 0;">
       <a href="mailto:${escapeHtml(data.email)}" style="background:#D4AF37;color:#0B0B0B;text-decoration:none;padding:10px 18px;border-radius:8px;font-weight:bold;display:inline-block;">Responder al comercio</a>
     </p>`,
  );

  const internalText = rows
    .map(([label, value]) => `${label}: ${value}`)
    .join('\n');

  const confirmationHtml = emailWrapper(
    `Hola, ${escapeHtml(data.responsible)}`,
    `<p style="color:#D7D7D7;line-height:1.6;">Gracias por querer hacer parte de Ciervo Club.</p>
     <p style="color:#D7D7D7;line-height:1.6;">Recibimos la información de <strong style="color:#ffffff;">${escapeHtml(data.establishment)}</strong>. Nuestro equipo la revisará y se pondrá en contacto contigo para explicarte los siguientes pasos.</p>
     <p style="color:#D7D7D7;line-height:1.6;">Muy pronto tu negocio podrá formar parte de un ecosistema donde los usuarios descubren lugares, beneficios y nuevas experiencias.</p>
     <p style="color:#9E9E9E;margin-top:24px;">Equipo Ciervo Club</p>`,
  );

  const confirmationText =
    `Hola, ${data.responsible}.\n\n` +
    `Gracias por querer hacer parte de Ciervo Club.\n` +
    `Recibimos la información de ${data.establishment}. Nuestro equipo la revisará y se pondrá en contacto contigo para explicarte los siguientes pasos.\n\n` +
    `Equipo Ciervo Club`;

  try {
    const transporter = createTransporter();
    await transporter.sendMail({
      from: `Ciervo Club <${from}>`,
      to: recipient,
      replyTo: data.email,
      subject: 'Nueva solicitud de comercio | Ciervo Club',
      text: internalText,
      html: internalHtml,
    });

    await transporter.sendMail({
      from: `Ciervo Club <${from}>`,
      to: data.email,
      subject: 'Recibimos la solicitud de tu comercio | Ciervo Club',
      text: confirmationText,
      html: confirmationHtml,
    });

    return ok(origin, 'Solicitud recibida correctamente.');
  } catch (_) {
    // No se exponen detalles internos ni stack traces.
    return fail(origin, 500);
  }
};
