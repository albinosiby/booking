// One-off email sender using the same SMTP settings as the team-access mailer.
// Usage (from backend/):
//   node --env-file=.env.mail scripts/send-email.mjs <to> "<subject>" <body.txt>
// .env.mail (git-ignored, never committed) needs SMTP_HOST, SMTP_PORT, SMTP_USER,
// SMTP_PASSWORD, SMTP_FROM. Optional MAIL_FROM overrides the sender address
// (it must be authorised by the SMTP provider, e.g. an address on a verified subdomain).
import { readFileSync } from "node:fs";
import nodemailer from "nodemailer";

const [to, subject, bodyFile] = process.argv.slice(2);
if (!to || !subject || !bodyFile) {
  console.error('Usage: send-email.mjs <to> "<subject>" <body.txt>');
  process.exit(1);
}
for (const k of ["SMTP_HOST", "SMTP_USER", "SMTP_PASSWORD"]) {
  if (!process.env[k]) {
    console.error(`Missing ${k}`);
    process.exit(1);
  }
}
const from = process.env.MAIL_FROM || process.env.SMTP_FROM;
if (!from) {
  console.error("Missing SMTP_FROM or MAIL_FROM");
  process.exit(1);
}
const port = Number(process.env.SMTP_PORT || 465);
const transport = nodemailer.createTransport({
  host: process.env.SMTP_HOST,
  port,
  secure: port === 465,
  auth: { user: process.env.SMTP_USER, pass: process.env.SMTP_PASSWORD },
  connectionTimeout: 10000,
  socketTimeout: 15000,
});
const info = await transport.sendMail({
  from,
  ...(process.env.REPLY_TO ? { replyTo: process.env.REPLY_TO } : {}),
  to,
  subject,
  text: readFileSync(bodyFile, "utf8"),
});
console.log("accepted:", info.accepted, "rejected:", info.rejected);
transport.close();
