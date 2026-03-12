"""Discord connector using the Discord Bot HTTP API."""

import os
import uuid
from datetime import datetime

import requests

from app.connectors.base import BaseConnector
from app.models import Message, Platform


class DiscordConnector(BaseConnector):
    platform = Platform.DISCORD

    def __init__(self):
        self.token = os.getenv("DISCORD_BOT_TOKEN")
        self.base_url = "https://discord.com/api/v10"
        self.headers = {
            "Authorization": f"Bot {self.token}",
            "Content-Type": "application/json",
        }

    def send_message(self, conversation_id: str, text: str) -> Message:
        requests.post(
            f"{self.base_url}/channels/{conversation_id}/messages",
            headers=self.headers,
            json={"content": text},
            timeout=10,
        )
        return Message(
            id=str(uuid.uuid4()),
            platform=Platform.DISCORD,
            conversation_id=conversation_id,
            sender="Me",
            content=text,
            timestamp=datetime.now(),
            is_from_me=True,
        )

    def fetch_messages(self) -> list[Message]:
        # Fetch DM channels
        resp = requests.get(
            f"{self.base_url}/users/@me/channels",
            headers=self.headers,
            timeout=10,
        )
        messages = []
        for channel in resp.json():
            ch_id = channel["id"]
            msg_resp = requests.get(
                f"{self.base_url}/channels/{ch_id}/messages?limit=10",
                headers=self.headers,
                timeout=10,
            )
            for msg in msg_resp.json():
                if msg["author"].get("bot"):
                    continue
                messages.append(
                    Message(
                        id=msg["id"],
                        platform=Platform.DISCORD,
                        conversation_id=ch_id,
                        sender=msg["author"]["username"],
                        content=msg["content"],
                        timestamp=datetime.fromisoformat(msg["timestamp"]),
                        is_from_me=False,
                    )
                )
        return messages
