"""Flask routes for aiMessage."""

import os
import uuid
from datetime import datetime

from flask import Blueprint, jsonify, render_template, request

from app.ai_suggest import get_suggestions
from app.models import Message, Platform, store

main = Blueprint("main", __name__)

# Load demo data on startup if in demo mode
_demo_loaded = False


@main.before_request
def _ensure_demo_data():
    global _demo_loaded
    if not _demo_loaded:
        demo_mode = os.getenv("DEMO_MODE", "true").lower() == "true"
        if demo_mode:
            from app.connectors.demo import load_demo_data
            load_demo_data()
        _demo_loaded = True


# ---------- Pages ----------

@main.route("/")
def index():
    return render_template("index.html")


# ---------- API ----------

@main.route("/api/conversations")
def api_conversations():
    """List all conversations, optionally filtered by platform."""
    platform_filter = request.args.get("platform")

    if platform_filter:
        try:
            platform = Platform(platform_filter)
            convs = store.get_conversations_by_platform(platform)
        except ValueError:
            convs = store.get_all_conversations()
    else:
        convs = store.get_all_conversations()

    return jsonify([
        {
            "id": c.id,
            "platform": c.platform.value,
            "contact_name": c.contact_name,
            "last_message": c.last_message.content if c.last_message else "",
            "last_activity": c.last_activity.isoformat() if c.last_activity else "",
            "unread_count": c.unread_count,
        }
        for c in convs
    ])


@main.route("/api/conversations/<conv_id>")
def api_conversation_detail(conv_id):
    """Get a conversation with all its messages."""
    conv = store.get_conversation(conv_id)
    if not conv:
        return jsonify({"error": "Conversation not found"}), 404

    return jsonify({
        "id": conv.id,
        "platform": conv.platform.value,
        "contact_name": conv.contact_name,
        "messages": [
            {
                "id": m.id,
                "sender": m.sender,
                "content": m.content,
                "timestamp": m.timestamp.isoformat(),
                "is_from_me": m.is_from_me,
            }
            for m in conv.messages
        ],
    })


@main.route("/api/conversations/<conv_id>/suggest")
def api_suggest(conv_id):
    """Get AI-generated reply suggestions for a conversation."""
    conv = store.get_conversation(conv_id)
    if not conv:
        return jsonify({"error": "Conversation not found"}), 404

    suggestions = get_suggestions(conv)
    return jsonify({"suggestions": suggestions})


@main.route("/api/conversations/<conv_id>/send", methods=["POST"])
def api_send(conv_id):
    """Send a message in a conversation."""
    data = request.get_json()
    if not data or "text" not in data:
        return jsonify({"error": "Missing 'text' field"}), 400

    conv = store.get_conversation(conv_id)
    if not conv:
        return jsonify({"error": "Conversation not found"}), 404

    msg = Message(
        id=str(uuid.uuid4()),
        platform=conv.platform,
        conversation_id=conv_id,
        sender="Me",
        content=data["text"],
        timestamp=datetime.now(),
        is_from_me=True,
    )
    store.add_message(msg)

    return jsonify({
        "id": msg.id,
        "content": msg.content,
        "timestamp": msg.timestamp.isoformat(),
    })
