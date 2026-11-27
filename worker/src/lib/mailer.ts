import type { Env } from '../env';
import { logger } from './logger';

export interface Mail {
  to: string;
  subject: string;
  text: string;
  html?: string;
}

export async function sendMail(env: Env, mail: Mail): Promise<void> {
  if (env.MAILER === 'log' || env.ENVIRONMENT === 'test') {
    logger.info('mail.log', { to: mail.to, subject: mail.subject, text: mail.text });
    return;
  }
  if (env.RESEND_API_KEY) {
    const res = await fetch('https://api.resend.com/emails', {
      method: 'POST',
      headers: {
        authorization: `Bearer ${env.RESEND_API_KEY}`,
        'content-type': 'application/json',
      },
      body: JSON.stringify({
        from: env.EMAIL_FROM,
        to: [mail.to],
        subject: mail.subject,
        text: mail.text,
        html: mail.html,
      }),
    });
    if (res.ok) return;
    logger.warn('mail.resend_failed', { status: res.status });
  }
  if (!env.EMAIL) {
    logger.warn('mail.not_configured', { subject: mail.subject });
    return;
  }
  try {
    const { EmailMessage } = await import('cloudflare:email');
    const raw = buildMime(env.EMAIL_FROM, mail);
    await env.EMAIL.send(new EmailMessage(env.EMAIL_FROM, mail.to, raw));
  } catch (e) {
    logger.error('mail.send_failed', { error: (e as Error).message });
    throw e;
  }
}

function buildMime(from: string, mail: Mail): string {
  const boundary = `cartwise-${Math.random().toString(36).slice(2)}`;
  const headers = [
    `From: ${from}`,
    `To: ${mail.to}`,
    `Subject: ${encodeHeader(mail.subject)}`,
    'MIME-Version: 1.0',
    `Content-Type: multipart/alternative; boundary="${boundary}"`,
  ];
  const body = [
    '',
    `--${boundary}`,
    'Content-Type: text/plain; charset=utf-8',
    'Content-Transfer-Encoding: 8bit',
    '',
    mail.text,
    '',
    `--${boundary}`,
    'Content-Type: text/html; charset=utf-8',
    'Content-Transfer-Encoding: 8bit',
    '',
    mail.html ?? `<p>${escapeHtml(mail.text).replace(/\n/g, '<br>')}</p>`,
    '',
    `--${boundary}--`,
    '',
  ];
  return headers.join('\r\n') + '\r\n' + body.join('\r\n');
}

function encodeHeader(value: string): string {
  return /^[\x20-\x7E]*$/.test(value) ? value : `=?UTF-8?B?${btoa(unescape(encodeURIComponent(value)))}?=`;
}

function escapeHtml(value: string): string {
  return value.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');
}

export function verificationEmail(env: Env, token: string): Mail {
  const link = `${env.PUBLIC_ORIGIN}/auth/verify?token=${encodeURIComponent(token)}`;
  return {
    to: '',
    subject: 'Confirm your Cartwise email',
    text: `Welcome to Cartwise.\n\nConfirm your email address: ${link}\n\nThis link expires in 7 days.`,
  };
}

export function resetEmail(env: Env, token: string): Mail {
  const link = `${env.PUBLIC_ORIGIN}/auth/reset?token=${encodeURIComponent(token)}`;
  return {
    to: '',
    subject: 'Reset your Cartwise password',
    text: `Reset your Cartwise password: ${link}\n\nThis link expires in 1 hour. If you did not ask for this, ignore this email.`,
  };
}

export function inviteEmail(env: Env, houseName: string, inviter: string, code: string): Mail {
  const link = `${env.PUBLIC_ORIGIN}/join/${code.replace(/-/g, '')}`;
  return {
    to: '',
    subject: `${inviter} invited you to ${houseName} on Cartwise`,
    text: `Join ${houseName} on Cartwise with the code ${code}, or open ${link}.\n\nThe code expires in 7 days.`,
  };
}
