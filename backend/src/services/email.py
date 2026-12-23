from html import escape
import httpx
from src.utils.settings import settings
from src.services.codes import CODE_MINUTES

BREVO_URL = "https://api.brevo.com/v3/smtp/email"


async def send_email(to: str, subject: str, html: str):
    if not settings.BREVO_API_KEY:
        print(f"Email not sent, BREVO_API_KEY is empty. To: {to}. Subject: {subject}\n{html}")
        return
    async with httpx.AsyncClient(timeout=15) as client:
        response = await client.post(
            BREVO_URL,
            headers={"api-key": settings.BREVO_API_KEY},
            json={
                "sender": {"name": "CampusMind", "email": settings.MAIL_FROM},
                "to": [{"email": to}],
                "subject": subject,
                "htmlContent": html,
            },
        )
        if response.is_error:
            print("Brevo said:", response.text)
        response.raise_for_status()


def layout(title: str, body: str) -> str:
    return f"""
<div style="font-family:Arial,sans-serif;max-width:480px;margin:auto;padding:24px;color:#1D2A24">
  <h2 style="color:#1E7566;margin:0 0 4px">CampusMind</h2>
  <h3 style="margin:16px 0 8px">{title}</h3>
  {body}
  <p style="color:#4F5F57;font-size:12px;margin-top:32px">CampusMind is a self-check tool, not a medical diagnosis.</p>
</div>"""


async def send_code(to: str, name: str, code: str, purpose: str):
    if purpose == "verify":
        subject, title, reason = "Your CampusMind code", "Confirm your email", "to confirm your email"
    else:
        subject, title, reason = "Reset your CampusMind password", "Reset your password", "to choose a new password"
    body = f"""
  <p>Hi {escape(name)},</p>
  <p>Enter this code in the app {reason}:</p>
  <p style="font-size:32px;font-weight:bold;letter-spacing:8px;color:#1E7566">{code}</p>
  <p>The code works for {CODE_MINUTES} minutes. If you didn't ask for it, you can ignore this email.</p>"""
    await send_email(to, subject, layout(title, body))


async def send_welcome(to: str, name: str):
    body = f"""
  <p>Hi {escape(name)}, welcome to CampusMind!</p>
  <p>Here is how it works:</p>
  <ol>
    <li>Choose the time of your daily check.</li>
    <li>Each day, answer four quick questions in the notification.</li>
    <li>Get your wellbeing score and one small mission for the next day.</li>
  </ol>
  <p>Your phone measures your social media time and unlocks, so you never have to type them.</p>
  <p>Take care,<br>The CampusMind team</p>"""
    try:
        await send_email(to, "Welcome to CampusMind", layout("Welcome!", body))
    except Exception as e:
        print("Welcome email failed:", e)
