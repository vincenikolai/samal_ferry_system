import { serve } from "https://deno.land/std/http/server.ts";

serve(async (req) => {
  const { email, type = 'welcome' } = await req.json();

  // SendGrid API Key (set in Supabase Edge Function secrets)
  const SENDGRID_API_KEY = Deno.env.get('SENDGRID_API_KEY') || 'SG.YOUR_KEY';

  try {
    let subject = 'Welcome to Ferry Admin Panel';
    let html = `
      <h2>Welcome to Ferry Admin Panel! 👋</h2>
      <p>Your account has been created successfully.</p>
      <p>You can now log in to manage ferry operations.</p>
      <br>
      <p>Best regards,<br>Ferry Admin Team</p>
    `;

    if (type === 'login_confirmation') {
      subject = 'Login Confirmation';
      html = `
        <h2>You have successfully logged in ✅</h2>
        <p>If you did not log in, please change your password immediately.</p>
        <br>
        <p>Best regards,<br>Ferry Admin Team</p>
      `;
    }

    const response = await fetch('https://api.sendgrid.com/v3/mail/send', {
      method: 'POST',
      headers: {
        'Authorization': `Bearer ${SENDGRID_API_KEY}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({
        personalizations: [
          {
            to: [{ email }],
            subject,
          },
        ],
        from: {
          email: 'noreply@ferryapp.com',
          name: 'Ferry Admin Panel',
        },
        content: [
          {
            type: 'text/html',
            value: html,
          },
        ],
      }),
    });

    if (!response.ok) {
      const error = await response.text();
      console.error('SendGrid error:', error);
      throw new Error(`SendGrid error: ${response.status}`);
    }

    return new Response(JSON.stringify({ success: true }), {
      headers: { 'Content-Type': 'application/json' },
    });
  } catch (error) {
    console.error('Email sending error:', error);
    return new Response(JSON.stringify({ success: false, error: error.message }), {
      headers: { 'Content-Type': 'application/json' },
      status: 500,
    });
  }
});