# aiMessage

All your messages in one place, powered by AI.

**aiMessage** is a unified messaging app that connects WhatsApp, SMS, Telegram, and Discord into a single interface. An AI assistant (Claude) analyzes your conversations and suggests smart replies.

## Features

- **Unified inbox** — All platforms in one clean, dark-themed UI
- **AI reply suggestions** — Claude reads the conversation context and proposes natural replies
- **Platform filtering** — Quickly switch between WhatsApp, SMS, Telegram, and Discord
- **Demo mode** — Try it instantly with realistic mock conversations (no API keys needed)
- **Real connectors** — Twilio (WhatsApp + SMS), Telegram Bot API, Discord Bot API

## Quick Start

```bash
# Install dependencies
pip install -r requirements.txt

# Copy env file (demo mode works out of the box)
cp .env.example .env

# Run the app
python run.py
```

Open [http://localhost:5000](http://localhost:5000) in your browser.

## Connecting Real Platforms

Edit `.env` and set `DEMO_MODE=false`, then configure:

| Platform | What you need |
|----------|--------------|
| WhatsApp | Twilio account + WhatsApp sandbox |
| SMS | Twilio account + phone number |
| Telegram | Bot token from @BotFather |
| Discord | Bot token from Discord Developer Portal |
| AI Suggestions | Anthropic API key |

## Project Structure

```
app/
  __init__.py          # Flask app factory
  routes.py            # API endpoints and page routes
  models.py            # Message store and data models
  ai_suggest.py        # Claude-powered reply suggestions
  connectors/
    base.py            # Abstract connector interface
    twilio_connector.py  # WhatsApp + SMS via Twilio
    telegram_connector.py # Telegram Bot API
    discord_connector.py  # Discord Bot API
    demo.py            # Mock data for demo mode
  templates/
    index.html         # Single-page app template
  static/
    css/style.css      # Dark theme UI styles
    js/app.js          # Frontend logic
```

## Tech Stack

- **Backend**: Python, Flask
- **Frontend**: Vanilla HTML/CSS/JS (no build step)
- **AI**: Claude API (Anthropic)
- **Messaging**: Twilio, Telegram Bot API, Discord API
