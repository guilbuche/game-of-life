"""Twilio connector for WhatsApp and SMS."""

import os
import uuid
from datetime import datetime

from app.connectors.base import BaseConnector
from app.models import Message, Platform


class TwilioConnector(BaseConnector):
    """Handles both WhatsApp and SMS via Twilio API."""

    def __init__(self, platform: Platform):
        self.platform = platform
        self.account_sid = os.getenv("TWILIO_ACCOUNT_SID")
        self.auth_token = os.getenv("TWILIO_AUTH_TOKEN")
        self.from_number = (
            os.getenv("TWILIO_WHATSAPP_NUMBER")
            if platform == Platform.WHATSAPP
            else os.getenv("TWILIO_PHONE_NUMBER")
        )
        self._client = None

    @property
    def client(self):
        if self._client is None:
            from twilio.rest import Client
            self._client = Client(self.account_sid, self.auth_token)
        return self._client

    def send_message(self, conversation_id: str, text: str) -> Message:
        to_number = conversation_id
        if self.platform == Platform.WHATSAPP and not to_number.startswith("whatsapp:"):
            to_number = f"whatsapp:{to_number}"

        self.client.messages.create(
            body=text,
            from_=self.from_number,
            to=to_number,
        )

        return Message(
            id=str(uuid.uuid4()),
            platform=self.platform,
            conversation_id=conversation_id,
            sender="Me",
            content=text,
            timestamp=datetime.now(),
            is_from_me=True,
        )

    def fetch_messages(self) -> list[Message]:
        messages = []
        for msg in self.client.messages.list(to=self.from_number, limit=50):
            sender = msg.from_
            if self.platform == Platform.WHATSAPP:
                sender = sender.replace("whatsapp:", "")
            messages.append(
                Message(
                    id=msg.sid,
                    platform=self.platform,
                    conversation_id=sender,
                    sender=sender,
                    content=msg.body,
                    timestamp=msg.date_sent or datetime.now(),
                    is_from_me=False,
                )
            )
        return messages
