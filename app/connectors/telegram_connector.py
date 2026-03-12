"""Telegram connector using the Bot API."""

import os
import uuid
from datetime import datetime

import requests

from app.connectors.base import BaseConnector
from app.models import Message, Platform


class TelegramConnector(BaseConnector):
    platform = Platform.TELEGRAM

    def __init__(self):
        self.token = os.getenv("TELEGRAM_BOT_TOKEN")
        self.base_url = f"https://api.telegram.org/bot{self.token}"
        self._last_update_id = 0

    def send_message(self, conversation_id: str, text: str) -> Message:
        requests.post(
            f"{self.base_url}/sendMessage",
            json={"chat_id": conversation_id, "text": text},
            timeout=10,
        )
        return Message(
            id=str(uuid.uuid4()),
            platform=Platform.TELEGRAM,
            conversation_id=conversation_id,
            sender="Me",
            content=text,
            timestamp=datetime.now(),
            is_from_me=True,
        )

    def fetch_messages(self) -> list[Message]:
        resp = requests.get(
            f"{self.base_url}/getUpdates",
            params={"offset": self._last_update_id + 1, "timeout": 1},
            timeout=10,
        )
        data = resp.json()
        messages = []
        for update in data.get("result", []):
            self._last_update_id = update["update_id"]
            msg = update.get("message")
            if not msg or "text" not in msg:
                continue
            chat = msg["chat"]
            sender_name = chat.get("first_name", "") + " " + chat.get("last_name", "")
            messages.append(
                Message(
                    id=str(msg["message_id"]),
                    platform=Platform.TELEGRAM,
                    conversation_id=str(chat["id"]),
                    sender=sender_name.strip() or str(chat["id"]),
                    content=msg["text"],
                    timestamp=datetime.fromtimestamp(msg["date"]),
                    is_from_me=False,
                )
            )
        return messages
