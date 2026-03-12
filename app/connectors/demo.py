"""Demo connector that provides mock conversations for testing."""

import uuid
from datetime import datetime, timedelta

from app.models import Message, Platform, store


def load_demo_data():
    """Populate the message store with realistic mock conversations."""

    now = datetime.now()

    # WhatsApp conversations
    _add_conversation(
        Platform.WHATSAPP,
        "whatsapp-alice",
        "Alice Martin",
        [
            ("Hey! Are we still on for dinner tonight?", False, -30),
            ("Yes! 7pm at the Italian place?", True, -28),
            ("Perfect. Should I invite Sarah too?", False, -5),
        ],
        now,
    )
    _add_conversation(
        Platform.WHATSAPP,
        "whatsapp-mom",
        "Mom",
        [
            ("Don't forget grandma's birthday next week!", False, -120),
            ("I won't! Already got her a gift", True, -115),
            ("What did you get her?", False, -110),
            ("A nice scarf and some chocolates", True, -108),
            ("She'll love that. Call me when you can 💕", False, -2),
        ],
        now,
    )

    # SMS conversations
    _add_conversation(
        Platform.SMS,
        "sms-doctor",
        "Dr. Patel's Office",
        [
            ("Reminder: Your appointment is tomorrow at 3:00 PM. Reply Y to confirm.", False, -60),
        ],
        now,
    )
    _add_conversation(
        Platform.SMS,
        "sms-james",
        "James Wilson",
        [
            ("Bro did you see the game last night?", False, -45),
            ("Insane finish! That last-minute goal was unreal", True, -43),
            ("We should go to the next match. I can get tickets", False, -10),
        ],
        now,
    )

    # Telegram conversations
    _add_conversation(
        Platform.TELEGRAM,
        "tg-dev-group",
        "Dev Team",
        [
            ("Pushed the fix for the auth bug", False, -90),
            ("Nice, I'll review it this afternoon", True, -88),
            ("Also, standup is moved to 10:30 tomorrow", False, -15),
            ("Can someone look at PR #42? It's been open for 3 days", False, -3),
        ],
        now,
    )
    _add_conversation(
        Platform.TELEGRAM,
        "tg-sophie",
        "Sophie Chen",
        [
            ("Have you tried that new coffee shop on 5th?", False, -200),
            ("Not yet, is it good?", True, -198),
            ("Amazing cold brew. Let's go this weekend?", False, -195),
        ],
        now,
    )

    # Discord conversations
    _add_conversation(
        Platform.DISCORD,
        "dc-gaming",
        "Gaming Squad",
        [
            ("Anyone up for ranked tonight?", False, -50),
            ("I'm in, what time?", True, -48),
            ("9pm? @everyone", False, -47),
            ("Let's gooo 🎮", False, -46),
            ("Actually can we do 9:30? Running late", False, -1),
        ],
        now,
    )
    _add_conversation(
        Platform.DISCORD,
        "dc-marcus",
        "Marcus Lee",
        [
            ("Hey, saw your project on GitHub. Really cool stuff!", False, -300),
            ("Thanks! Still a work in progress", True, -295),
            ("Would you be open to collaborating? I have some ideas for the UI", False, -20),
        ],
        now,
    )


def _add_conversation(
    platform: Platform,
    conv_id: str,
    contact_name: str,
    messages: list[tuple[str, bool, int]],
    now: datetime,
):
    for content, is_from_me, minutes_ago in messages:
        msg = Message(
            id=str(uuid.uuid4()),
            platform=platform,
            conversation_id=conv_id,
            sender="Me" if is_from_me else contact_name,
            content=content,
            timestamp=now + timedelta(minutes=minutes_ago),
            is_from_me=is_from_me,
        )
        store.add_message(msg)
