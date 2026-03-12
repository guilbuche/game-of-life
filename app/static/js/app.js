/* aiMessage — Frontend Logic */

const state = {
    conversations: [],
    activeConversation: null,
    activeFilter: null,
};

// ---------- API ----------

async function fetchConversations(platform = null) {
    const url = platform
        ? `/api/conversations?platform=${platform}`
        : "/api/conversations";
    const res = await fetch(url);
    return res.json();
}

async function fetchMessages(convId) {
    const res = await fetch(`/api/conversations/${convId}`);
    return res.json();
}

async function fetchSuggestions(convId) {
    const res = await fetch(`/api/conversations/${convId}/suggest`);
    const data = await res.json();
    return data.suggestions;
}

async function sendMessage(convId, text) {
    const res = await fetch(`/api/conversations/${convId}/send`, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ text }),
    });
    return res.json();
}

// ---------- Rendering ----------

function getInitials(name) {
    return name
        .split(" ")
        .map((w) => w[0])
        .join("")
        .toUpperCase()
        .slice(0, 2);
}

function formatTime(iso) {
    const d = new Date(iso);
    const now = new Date();
    const diffMs = now - d;
    const diffMins = Math.floor(diffMs / 60000);

    if (diffMins < 1) return "now";
    if (diffMins < 60) return `${diffMins}m`;
    if (diffMins < 1440) return `${Math.floor(diffMins / 60)}h`;
    return d.toLocaleDateString([], { month: "short", day: "numeric" });
}

function platformIcon(platform) {
    const icons = {
        whatsapp: "\u{1F4F1}",
        sms: "\u{1F4AC}",
        telegram: "\u{2708}\uFE0F",
        discord: "\u{1F3AE}",
    };
    return icons[platform] || "\u{1F4E8}";
}

function renderConversationList(conversations) {
    const list = document.getElementById("conversation-list");
    list.innerHTML = conversations
        .map(
            (c) => `
        <div class="conversation-item ${state.activeConversation?.id === c.id ? "active" : ""}"
             data-id="${c.id}">
            <div class="conv-avatar ${c.platform}">${getInitials(c.contact_name)}</div>
            <div class="conv-info">
                <div class="conv-top">
                    <span class="conv-name">${c.contact_name}</span>
                    <span class="conv-time">${c.last_activity ? formatTime(c.last_activity) : ""}</span>
                </div>
                <div class="conv-preview">${platformIcon(c.platform)} ${escapeHtml(c.last_message)}</div>
            </div>
            ${c.unread_count > 0 ? `<div class="conv-badge">${c.unread_count}</div>` : ""}
        </div>
    `
        )
        .join("");

    list.querySelectorAll(".conversation-item").forEach((el) => {
        el.addEventListener("click", () => openConversation(el.dataset.id));
    });
}

function renderMessages(conv) {
    const container = document.getElementById("messages-container");
    container.innerHTML = conv.messages
        .map(
            (m) => `
        <div class="message ${m.is_from_me ? "sent" : "received"}">
            ${escapeHtml(m.content)}
            <div class="msg-time">${new Date(m.timestamp).toLocaleTimeString([], { hour: "2-digit", minute: "2-digit" })}</div>
        </div>
    `
        )
        .join("");

    container.scrollTop = container.scrollHeight;
}

function renderSuggestions(suggestions) {
    const list = document.getElementById("suggestions-list");
    list.innerHTML = suggestions
        .map(
            (s) =>
                `<div class="suggestion-chip" data-text="${escapeAttr(s)}">${escapeHtml(s)}</div>`
        )
        .join("");

    list.querySelectorAll(".suggestion-chip").forEach((el) => {
        el.addEventListener("click", () => {
            document.getElementById("message-input").value = el.dataset.text;
            document.getElementById("message-input").focus();
        });
    });
}

function showLoadingSuggestions() {
    const list = document.getElementById("suggestions-list");
    list.innerHTML = `<div class="loading-dots"><span></span><span></span><span></span></div>`;
}

function renderChatView(conv) {
    const chatArea = document.getElementById("chat-area");
    chatArea.innerHTML = `
        <div class="chat-header">
            <div class="conv-avatar ${conv.platform}">${getInitials(conv.contact_name)}</div>
            <div class="chat-header-info">
                <h2>${escapeHtml(conv.contact_name)}</h2>
                <span class="platform-tag">${platformIcon(conv.platform)} ${conv.platform}</span>
            </div>
        </div>
        <div class="messages-container" id="messages-container"></div>
        <div class="suggestions-bar">
            <div class="suggestions-label">AI Suggestions</div>
            <div class="suggestions-list" id="suggestions-list"></div>
        </div>
        <div class="input-area">
            <textarea id="message-input" placeholder="Type a message..." rows="1"></textarea>
            <button class="send-btn" id="send-btn" title="Send">\u{27A4}</button>
        </div>
    `;

    // Auto-resize textarea
    const textarea = document.getElementById("message-input");
    textarea.addEventListener("input", () => {
        textarea.style.height = "auto";
        textarea.style.height = Math.min(textarea.scrollHeight, 120) + "px";
    });

    textarea.addEventListener("keydown", (e) => {
        if (e.key === "Enter" && !e.shiftKey) {
            e.preventDefault();
            handleSend();
        }
    });

    document.getElementById("send-btn").addEventListener("click", handleSend);

    // Mobile: add chat-open class
    document.querySelector(".app").classList.add("chat-open");
}

function renderPlaceholder() {
    const chatArea = document.getElementById("chat-area");
    chatArea.innerHTML = `
        <div class="chat-placeholder">
            <div class="logo">\u{1F4AC}</div>
            <p>Select a conversation to start chatting</p>
        </div>
    `;
}

// ---------- Actions ----------

async function openConversation(convId) {
    const conv = await fetchMessages(convId);
    state.activeConversation = conv;

    renderChatView(conv);
    renderMessages(conv);

    // Update active state in sidebar
    document.querySelectorAll(".conversation-item").forEach((el) => {
        el.classList.toggle("active", el.dataset.id === convId);
    });

    // Load AI suggestions
    showLoadingSuggestions();
    const suggestions = await fetchSuggestions(convId);
    renderSuggestions(suggestions);
}

async function handleSend() {
    const input = document.getElementById("message-input");
    const text = input.value.trim();
    if (!text || !state.activeConversation) return;

    input.value = "";
    input.style.height = "auto";

    // Optimistic UI update
    const container = document.getElementById("messages-container");
    const msgDiv = document.createElement("div");
    msgDiv.className = "message sent";
    msgDiv.innerHTML = `${escapeHtml(text)}<div class="msg-time">now</div>`;
    container.appendChild(msgDiv);
    container.scrollTop = container.scrollHeight;

    // Send to backend
    await sendMessage(state.activeConversation.id, text);

    // Refresh suggestions
    showLoadingSuggestions();
    const suggestions = await fetchSuggestions(state.activeConversation.id);
    renderSuggestions(suggestions);

    // Refresh conversation list
    const convs = await fetchConversations(state.activeFilter);
    renderConversationList(convs);
}

async function filterByPlatform(platform) {
    state.activeFilter = platform;

    document.querySelectorAll(".platform-filter").forEach((el) => {
        el.classList.toggle("active", el.dataset.platform === (platform || "all"));
    });

    const convs = await fetchConversations(platform);
    state.conversations = convs;
    renderConversationList(convs);
}

// ---------- Helpers ----------

function escapeHtml(text) {
    const div = document.createElement("div");
    div.textContent = text;
    return div.innerHTML;
}

function escapeAttr(text) {
    return text.replace(/"/g, "&quot;").replace(/'/g, "&#39;");
}

// ---------- Init ----------

document.addEventListener("DOMContentLoaded", async () => {
    // Load conversations
    const convs = await fetchConversations();
    state.conversations = convs;
    renderConversationList(convs);
    renderPlaceholder();

    // Platform filter buttons
    document.querySelectorAll(".platform-filter").forEach((el) => {
        el.addEventListener("click", () => {
            const p = el.dataset.platform;
            filterByPlatform(p === "all" ? null : p);
        });
    });
});
