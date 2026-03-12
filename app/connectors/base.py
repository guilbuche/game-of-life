"""Base connector interface for messaging platforms."""

from abc import ABC, abstractmethod
from app.models import Platform, Message


class BaseConnector(ABC):
    """Abstract base class for all platform connectors."""

    platform: Platform

    @abstractmethod
    def send_message(self, conversation_id: str, text: str) -> Message:
        """Send a message to a conversation. Returns the sent Message."""
        ...

    @abstractmethod
    def fetch_messages(self) -> list[Message]:
        """Fetch new messages from the platform. Returns list of new Messages."""
        ...
