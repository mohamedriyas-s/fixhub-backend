export const PRIVACY_POLICY_HTML = `<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>Privacy Policy — HelpTab &amp; HelpTab Partner</title>
  <style>
    body { font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif; line-height: 1.65; color: #2b2111; background: #faf8f5; margin: 0; padding: 24px 16px; }
    main { max-width: 780px; margin: 0 auto; background: #ffffff; border: 1px solid #e7e2da; border-radius: 16px; padding: 32px; }
    h1 { font-size: 28px; margin-top: 0; }
    h2 { font-size: 18px; margin-top: 28px; }
    p, li { color: #374151; font-size: 15px; }
    .meta { color: #6b7280; font-size: 13px; margin-bottom: 24px; }
    a { color: #1f1f1f; }
  </style>
</head>
<body>
  <main>
    <h1>Privacy Policy</h1>
    <p class="meta">Effective Date: December 4, 2026 &middot; Applies to <strong>HelpTab</strong> (<code>com.helptab.customer</code>) and <strong>HelpTab Partner</strong> (<code>com.helptab.partner</code>)</p>

    <p>HelpTab (&ldquo;we&rdquo;, &ldquo;our&rdquo;, or &ldquo;us&rdquo;) operates the <strong>HelpTab</strong> customer application and the <strong>HelpTab Partner</strong> technician application. This Privacy Policy explains how we collect, use, store, and protect your personal information.</p>

    <h2>1. Information We Collect</h2>
    <ul>
      <li><strong>Account &amp; Contact Information:</strong> Phone number, name, email address (if provided), and service addresses.</li>
      <li><strong>Location Data:</strong> Approximate and precise GPS location (with your permission) to match customers with nearby technicians, display service locations on maps, and enable live job tracking.</li>
      <li><strong>Photos &amp; Media:</strong> Images you choose to upload from your camera or gallery (for example, appliance/issue photos, profile photos, or partner verification/job completion photos).</li>
      <li><strong>Device &amp; Notification Identifiers:</strong> Firebase Cloud Messaging (FCM) device tokens used strictly to deliver booking alerts and service updates.</li>
      <li><strong>Payment Information:</strong> For HelpTab customers, payment transactions are processed securely through <strong>Razorpay</strong>. We do not store your raw card, UPI PIN, or banking credentials on our servers.</li>
    </ul>

    <h2>2. How We Use Your Information</h2>
    <ul>
      <li>To authenticate your account via OTP and manage your profile.</li>
      <li>To schedule, dispatch, track, and complete home service bookings.</li>
      <li>To send real-time booking status updates and push notifications.</li>
      <li>To process payments, issue receipts, and prevent fraud.</li>
      <li>To provide customer and partner support.</li>
    </ul>

    <h2>3. Third-Party Services</h2>
    <p>We share only the minimum required data with trusted service providers to operate the platform:</p>
    <ul>
      <li><strong>Google Maps Platform:</strong> Address lookup and map rendering.</li>
      <li><strong>Firebase Cloud Messaging (Google):</strong> Push notification delivery.</li>
      <li><strong>Razorpay:</strong> Payment processing for customer bookings.</li>
    </ul>
    <p>We do <strong>not</strong> sell your personal data to third parties.</p>

    <h2>4. Data Security &amp; Retention</h2>
    <p>All data transmitted between our mobile apps and servers is encrypted in transit using HTTPS/TLS. We retain your account and booking records only as long as necessary to provide services and comply with legal, tax, and regulatory obligations.</p>

    <h2>5. Account &amp; Data Deletion</h2>
    <p>You may request deletion of your HelpTab or HelpTab Partner account and associated personal data at any time. Visit our <a href="/delete-account">Account Deletion page</a> or email <a href="mailto:support@helptab.in">support@helptab.in</a>.</p>

    <h2>6. Contact Us</h2>
    <p>If you have questions about this Privacy Policy or your data, contact us at <a href="mailto:support@helptab.in">support@helptab.in</a>.</p>
  </main>
</body>
</html>`;

export const DELETE_ACCOUNT_HTML = `<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>Account Deletion — HelpTab &amp; HelpTab Partner</title>
  <style>
    body { font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif; line-height: 1.65; color: #2b2111; background: #faf8f5; margin: 0; padding: 24px 16px; }
    main { max-width: 720px; margin: 0 auto; background: #ffffff; border: 1px solid #e7e2da; border-radius: 16px; padding: 32px; }
    h1 { font-size: 28px; margin-top: 0; }
    h2 { font-size: 18px; margin-top: 24px; }
    p, li { color: #374151; font-size: 15px; }
    .meta { color: #6b7280; font-size: 13px; margin-bottom: 24px; }
    a { color: #1f1f1f; }
  </style>
</head>
<body>
  <main>
    <h1>Account &amp; Data Deletion</h1>
    <p class="meta">Applies to <strong>HelpTab</strong> (<code>com.helptab.customer</code>) and <strong>HelpTab Partner</strong> (<code>com.helptab.partner</code>)</p>

    <h2>How to Request Deletion</h2>
    <ol>
      <li>Send an email to <a href="mailto:support@helptab.in?subject=Account%20Deletion%20Request">support@helptab.in</a> from your registered email or include your <strong>registered email address or phone number</strong> and which app you use (<strong>HelpTab</strong> or <strong>HelpTab Partner</strong>).</li>
      <li>Our team will verify your identity via your registered email address or phone number and process your request within <strong>7 business days</strong>.</li>
    </ol>

    <h2>What Data Is Deleted</h2>
    <ul>
      <li>Your user profile, saved addresses, uploaded profile/issue photos, and FCM push notification tokens.</li>
    </ul>

    <h2>What Data May Be Retained</h2>
    <ul>
      <li>Completed invoice, payment, and payout records may be retained where required for tax, accounting, or fraud-prevention compliance.</li>
    </ul>
  </main>
</body>
</html>`;
