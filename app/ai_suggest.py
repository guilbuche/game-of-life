"""AI-powered reply suggestion engine using Claude."""

import os
from app.models import Conversation

# Demo suggestions used when DEMO_MODE=true or no API key
DEMO_SUGGESTIONS = {
    "default": [
        "Sounds good, I'm in!",
        "Let me check and get back to you.",
        "Thanks for letting me know!",
    ],
    "question": [
        "Yes, that works for me!",
        "I'm not sure yet, can I let you know later?",
        "Good question — let me think about it.",
    ],
    "invitation": [
        "I'd love to! Count me in.",
        "What time works best?",
        "Thanks for the invite! I'll try to make it.",
    ],
}


def get_suggestions(conversation: Conversation, count: int = 3) -> list[str]:
    """Generate AI reply suggestions for a conversation.

    Uses Claude API when available, falls back to smart demo suggestions.
    """
    api_key = os.getenv("ANTHROPIC_API_KEY")
    demo_mode = os.getenv("DEMO_MODE", "true").lower() == "true"

    if demo_mode or not api_key or api_key == "your_anthropic_api_key":
        return _demo_suggestions(conversation)

    return _claude_suggestions(conversation, api_key, count)


def _claude_suggestions(
    conversation: Conversation, api_key: str, count: int
) -> list[str]:
    """Generate suggestions using Claude API."""
    import anthropic

    client = anthropic.Anthropic(api_key=api_key)

    # Build conversation context
    history = ""
    for msg in conversation.messages[-10:]:  # Last 10 messages for context
        prefix = "Me" if msg.is_from_me else conversation.contact_name
        history += f"{prefix}: {msg.content}\n"

    response = client.messages.create(
        model="claude-sonnet-4-20250514",
        max_tokens=300,
        system=(
            "You are a reply suggestion assistant. Given a messaging conversation, "
            f"suggest exactly {count} short, natural replies the user could send. "
            "Match the tone and formality of the conversation. "
            "Return ONLY the suggestions, one per line, numbered 1-3. "
            "No explanations or extra text."
        ),
        messages=[
            {
                "role": "user",
                "content": (
                    f"Platform: {conversation.platform.value}\n"
                    f"Conversation with: {conversation.contact_name}\n\n"
                    f"{history}\n"
                    "Suggest replies:"
                ),
            }
        ],
    )

    text = response.content[0].text
    suggestions = []
    for line in text.strip().split("\n"):
        line = line.strip()
        # Strip numbering like "1. " or "1) "
        if line and line[0].isdigit():
            line = line.lstrip("0123456789.)- ").strip()
        if line:
            suggestions.append(line)

    return suggestions[:count] if suggestions else DEMO_SUGGESTIONS["default"]


def _demo_suggestions(conversation: Conversation) -> list[str]:
    """Generate contextual demo suggestions based on last message content."""
    last = conversation.last_message
    if not last:
        return DEMO_SUGGESTIONS["default"]

    content = last.content.lower()

    if "?" in last.content:
        return DEMO_SUGGESTIONS["question"]
    if any(word in content for word in ["invite", "join", "come", "go to", "let's go"]):
        return DEMO_SUGGESTIONS["invitation"]

    return DEMO_SUGGESTIONS["default"]
