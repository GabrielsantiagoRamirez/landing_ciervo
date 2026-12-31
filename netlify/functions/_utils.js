'use strict';

const nodemailer = require('nodemailer');

/**
 * Orígenes permitidos (CORS). Se configuran con ALLOWED_ORIGIN (puede ser una
 * lista separada por comas). Si no se define, se usa https://ciervo.club.
 */
function allowedOrigins() {
  const raw = process.env.ALLOWED_ORIGIN || 'https://ciervo.club';
  return raw
    .split(',')
    .map((o) => o.trim())
    .filter(Boolean);
}

function resolveOrigin(requestOrigin) {
  const origins = allowedOrigins();
  if (requestOrigin && origins.includes(requestOrigin)) return requestOrigin;
  return origins[0];
}

function corsHeaders(requestOrigin) {
  return {
    'Access-Control-Allow-Origin': resolveOrigin(requestOrigin),
    'Access-Control-Allow-Methods': 'POST, OPTIONS',
    'Access-Control-Allow-Headers': 'Content-Type',
    'Content-Type': 'application/json; charset=utf-8',
    Vary: 'Origin',
  };
}

function json(statusCode, bodyObj, requestOrigin) {
  return {
    statusCode,
    headers: corsHeaders(requestOrigin),
    body: JSON.stringify(bodyObj),
  };
}

const ok = (requestOrigin, message) =>
  json(200, { success: true, message: message || 'Solicitud recibida correctamente.' }, requestOrigin);

const fail = (requestOrigin, statusCode) =>
  json(statusCode || 400, { success: false, message: 'No fue posible procesar la solicitud.' }, requestOrigin);

/** Recorta, normaliza y limita longitud. Elimina caracteres de control. */
function sanitize(value, maxLen = 500) {
  if (value === undefined || value === null) return '';
  let str = String(value);
  // eslint-disable-next-line no-control-regex
  str = str.replace(/[\u0000-\u001F\u007F]/g, ' ').trim();
  if (str.length > maxLen) str = str.slice(0, maxLen);
  return str;
}

function sanitizeList(value, maxItems = 20, maxLen = 80) {
  if (!Array.isArray(value)) return [];
  return value.slice(0, maxItems).map((v) => sanitize(v, maxLen)).filter(Boolean);
}

/** Escapa HTML para prevenir inyección al construir correos. */
function escapeHtml(value) {
  return String(value === undefined || value === null ? '' : value)
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
    .replace(/'/g, '&#39;');
}

function isEmail(value) {
  return /^[^@\s]+@[^@\s]+\.[^@\s]{2,}$/.test(String(value || '').trim());
}

function isPhone(value) {
  return /^[0-9+()\s-]{7,20}$/.test(String(value || '').trim());
}

function parseBody(event) {
  const contentType = (event.headers &&
    (event.headers['content-type'] || event.headers['Content-Type'])) || '';
  if (!contentType.toLowerCase().includes('application/json')) return null;
  try {
    return JSON.parse(event.body || '{}');
  } catch (_) {
    return null;
  }
}

/**
 * Detecta spam básico: honeypot ("company" debe venir vacío) y tiempo mínimo
 * de diligenciamiento del formulario.
 */
function isSpam(body) {
  const honeypot = sanitize(body.company, 200);
  if (honeypot.length > 0) return true;
  const elapsed = Number(body.elapsedMs);
  if (Number.isFinite(elapsed) && elapsed >= 0 && elapsed < 1200) return true;
  return false;
}

function createTransporter() {
  return nodemailer.createTransport({
    host: process.env.SMTP_HOST,
    port: Number(process.env.SMTP_PORT || 587),
    secure: process.env.SMTP_SECURE === 'true',
    auth: {
      user: process.env.SMTP_USER,
      pass: process.env.SMTP_PASS,
    },
  });
}

/** Fecha/hora legible para los correos. */
function nowString() {
  try {
    return new Intl.DateTimeFormat('es-CO', {
      dateStyle: 'full',
      timeStyle: 'short',
      timeZone: 'America/Bogota',
    }).format(new Date());
  } catch (_) {
    return new Date().toISOString();
  }
}

/** Envoltorio HTML común (encabezado negro, detalles dorados). */
function emailWrapper(title, innerHtml) {
  return `<!DOCTYPE html><html lang="es"><body style="margin:0;background:#0B0B0B;font-family:Arial,Helvetica,sans-serif;color:#D7D7D7;">
  <table role="presentation" width="100%" cellpadding="0" cellspacing="0" style="background:#0B0B0B;padding:24px 0;">
    <tr><td align="center">
      <table role="presentation" width="600" cellpadding="0" cellspacing="0" style="max-width:600px;width:100%;background:#161616;border:1px solid #333;border-radius:16px;overflow:hidden;">
        <tr><td style="background:#0B0B0B;padding:24px 28px;border-bottom:2px solid #D4AF37;">
          <span style="color:#D4AF37;font-size:22px;font-weight:bold;letter-spacing:2px;">CIERVO CLUB</span>
        </td></tr>
        <tr><td style="padding:28px;">
          <h1 style="color:#ffffff;font-size:20px;margin:0 0 16px;">${escapeHtml(title)}</h1>
          ${innerHtml}
        </td></tr>
        <tr><td style="padding:18px 28px;border-top:1px solid #333;color:#9E9E9E;font-size:12px;">
          Ciervo Club — Origen: Landing Ciervo Club
        </td></tr>
      </table>
    </td></tr>
  </table>
</body></html>`;
}

module.exports = {
  allowedOrigins,
  resolveOrigin,
  corsHeaders,
  json,
  ok,
  fail,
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
};
