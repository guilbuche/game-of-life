"""In-memory message store and data models for aiMessage."""

from dataclasses import dataclass, field
from datetime import datetime
from enum import Enum
from typing import Optional


class Platform(Enum):
    WHATSAPP = "whatsapp"
    SMS = "sms"
    TELEGRAM = "telegram"
    DISCORD = "discord"


@dataclass
class Message:
    id: str
    platform: Platform
    conversation_id: str
    sender: str
    content: str
    timestamp: datetime
    is_from_me: bool = False


@dataclass
class Conversation:
    id: str
    platform: Platform
    contact_name: str
    contact_id: str
    messages: list[Message] = field(default_factory=list)
    last_activity: Optional[datetime] = None

    @property
    def last_message(self) -> Optional[Message]:
        return self.messages[-1] if self.messages else None

    @property
    def unread_count(self) -> int:
        count = 0
        for msg in reversed(self.messages):
            if msg.is_from_me:
                break
            count += 1
        return count


class MessageStore:
    """In-memory store for all conversations across platforms."""

    def __init__(self):
        self.conversations: dict[str, Conversation] = {}

    def add_message(self, msg: Message) -> Conversation:
        if msg.conversation_id not in self.conversations:
            self.conversations[msg.conversation_id] = Conversation(
                id=msg.conversation_id,
                platform=msg.platform,
                contact_name=msg.sender,
                contact_id=msg.sender,
            )
        conv = self.conversations[msg.conversation_id]
        conv.messages.append(msg)
        conv.last_activity = msg.timestamp
        return conv

    def get_conversation(self, conv_id: str) -> Optional[Conversation]:
        return self.conversations.get(conv_id)

    def get_all_conversations(self) -> list[Conversation]:
        convs = list(self.conversations.values())
        convs.sort(key=lambda c: c.last_activity or datetime.min, reverse=True)
        return convs

    def get_conversations_by_platform(self, platform: Platform) -> list[Conversation]:
        return [
            c for c in self.get_all_conversations() if c.platform == platform
        ]


# Global store instance
store = MessageStore()
