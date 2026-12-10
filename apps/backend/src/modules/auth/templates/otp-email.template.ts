import { existsSync, readFileSync } from 'fs';
import { join } from 'path';

const LOGO_CID = 'helptab-logo';
let cachedLogoBase64: string | null | undefined;

function getLogoBase64(): string | null {
  if (cachedLogoBase64 !== undefined) {
    return cachedLogoBase64;
  }

  const candidates = [
    join(__dirname, '..', '..', '..', 'assets', 'helptab-logo.png'),
    join(process.cwd(), 'src', 'assets', 'helptab-logo.png'),
    join(process.cwd(), 'apps', 'backend', 'src', 'assets', 'helptab-logo.png'),
    join(process.cwd(), 'dist', 'assets', 'helptab-logo.png'),
  ];

  for (const filePath of candidates) {
    if (existsSync(filePath)) {
      cachedLogoBase64 = readFileSync(filePath).toString('base64');
      return cachedLogoBase64;
    }
  }

  cachedLogoBase64 = null;
  return null;
}

function escapeHtml(value: string): string {
  return value
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;');
}

export interface OtpEmailPayload {
  subject: string;
  text: string;
  html: string;
  attachments?: Array<{
    filename: string;
    content: string;
    content_id: string;
  }>;
}

/**
 * Builds the Resend payload (HTML + plain text + inline CID logo) for OTP sign-in emails.
 */
export function buildOtpEmailPayload(otp: string, expiryMinutes: number): OtpEmailPayload {
  const safeOtp = escapeHtml(otp);
  const logoBase64 = getLogoBase64();

  const headerHtml = logoBase64
    ? `<img src="cid:${LOGO_CID}" alt="HelpTab" width="148" style="display:block;height:auto;border:0;outline:none;" />`
    : `<span style="font-size:22px;font-weight:700;color:#2B2111;letter-spacing:-0.4px;">HelpTab</span>`;

  const html = `<!DOCTYPE html>
<html lang="en">
  <head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>Your HelpTab sign-in code</title>
  </head>
  <body style="margin:0;padding:0;background-color:#FAF8F5;font-family:-apple-system,BlinkMacSystemFont,'Segoe UI',Roboto,Helvetica,Arial,sans-serif;color:#2B2111;">
    <table role="presentation" width="100%" cellspacing="0" cellpadding="0" border="0" style="background-color:#FAF8F5;padding:32px 16px;">
      <tr>
        <td align="center">
          <table role="presentation" width="100%" cellspacing="0" cellpadding="0" border="0" style="max-width:480px;background-color:#FFFFFF;border:1px solid #E7E2DA;border-radius:20px;overflow:hidden;">
            <tr>
              <td style="padding:28px 32px 20px;border-bottom:1px solid #ECE7E0;">
                ${headerHtml}
              </td>
            </tr>
            <tr>
              <td style="padding:28px 32px;">
                <h1 style="margin:0 0 10px;font-size:22px;line-height:28px;font-weight:700;color:#2B2111;">
                  Your sign-in verification code
                </h1>
                <p style="margin:0 0 24px;font-size:15px;line-height:22px;color:#6B7280;">
                  Enter the code below to sign in to your HelpTab account. This code expires in <strong style="color:#2B2111;">${expiryMinutes} minutes</strong>.
                </p>
                <div style="background-color:#F2EEE8;border:1px solid #E7E2DA;border-radius:16px;padding:20px 16px;text-align:center;margin:0 0 24px;">
                  <span style="display:inline-block;font-size:32px;line-height:38px;font-weight:700;letter-spacing:8px;color:#1F1F1F;font-family:'SFMono-Regular',Consolas,'Liberation Mono',Menlo,monospace;">
                    ${safeOtp}
                  </span>
                </div>
                <p style="margin:0;font-size:13px;line-height:20px;color:#6B7280;">
                  If you did not request this code, you can safely ignore this email. Never share your verification code with anyone.
                </p>
              </td>
            </tr>
            <tr>
              <td style="padding:18px 32px;background-color:#FAF8F5;border-top:1px solid #ECE7E0;">
                <p style="margin:0;font-size:12px;line-height:18px;color:#9CA3AF;">
                  HelpTab &middot; Hyperlocal Home Service Platform
                </p>
              </td>
            </tr>
          </table>
        </td>
      </tr>
    </table>
  </body>
</html>`;

  const payload: OtpEmailPayload = {
    subject: 'Your HelpTab sign-in code',
    text: `Your HelpTab sign-in code is ${otp}. It expires in ${expiryMinutes} minutes. If you did not request this code, please ignore this email.`,
    html,
  };

  if (logoBase64) {
    payload.attachments = [
      {
        filename: 'helptab-logo.png',
        content: logoBase64,
        content_id: LOGO_CID,
      },
    ];
  }

  return payload;
}
