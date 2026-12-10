// =============================================================================
// Luna Admin Dashboard — Firebase Config
// =============================================================================
// PASTE YOUR FIREBASE WEB CONFIG HERE (from Firebase Console > Project Settings > Web app)

const firebaseConfig = {
    apiKey: "YOUR_API_KEY",
    authDomain: "YOUR_PROJECT.firebaseapp.com",
    projectId: "YOUR_PROJECT_ID",
    storageBucket: "YOUR_PROJECT.appspot.com",
    messagingSenderId: "YOUR_SENDER_ID",
    appId: "YOUR_APP_ID"
};

// =============================================================================
// Initialize Firebase
// =============================================================================

firebase.initializeApp(firebaseConfig);
const db = firebase.firestore();
const auth = firebase.auth();

// Cache for loaded chat histories
const chatCache = {};

// =============================================================================
// Auth & Data Loading
// =============================================================================

async function init() {
    try {
        await auth.signInAnonymously();
        console.log("Dashboard authenticated");
        document.getElementById("lastUpdated").textContent = "Connected — live";
        listenToUsers();
    } catch (error) {
        console.error("Auth error:", error);
        document.getElementById("lastUpdated").textContent = "Auth error — check config";
    }
}

function listenToUsers() {
    db.collection("users")
        .orderBy("createdAt", "desc")
        .onSnapshot(snapshot => {
            const users = [];
            snapshot.forEach(doc => {
                users.push({ uid: doc.id, ...doc.data() });
            });
            updateStats(users);
            renderTable(users);
            document.getElementById("lastUpdated").textContent =
                `Live — ${new Date().toLocaleTimeString()}`;
        }, error => {
            console.error("Firestore listen error:", error);
            document.getElementById("lastUpdated").textContent = "Error loading data";
        });
}

// =============================================================================
// Stats
// =============================================================================

function updateStats(users) {
    const total = users.length;
    const completed = users.filter(u => u.onboardingState === "completed").length;
    const inProgress = total - completed;

    document.getElementById("totalSignups").textContent = total;
    document.getElementById("completedCount").textContent = completed;
    document.getElementById("inProgressCount").textContent = inProgress;

    // Progress bar toward 100 goal
    const pct = Math.min(100, Math.round((completed / 100) * 100));
    document.getElementById("progressText").textContent = `${completed} / 100`;
    document.getElementById("progressFill").style.width = `${pct}%`;
}

// =============================================================================
// User Table
// =============================================================================

function renderTable(users) {
    const container = document.getElementById("userTable");

    if (users.length === 0) {
        container.innerHTML = `
            <div class="empty-state">
                <div class="icon">&#x1F31F;</div>
                <p>No users yet. Share Luna and watch them appear here in real-time!</p>
            </div>
        `;
        return;
    }

    let html = `
        <table>
            <thead>
                <tr>
                    <th>Name</th>
                    <th>Phone</th>
                    <th>Age</th>
                    <th>City</th>
                    <th>Gender</th>
                    <th>Preference</th>
                    <th>Status</th>
                    <th>Signed Up</th>
                </tr>
            </thead>
            <tbody>
    `;

    for (const user of users) {
        const isCompleted = user.onboardingState === "completed";
        const statusClass = isCompleted ? "status-completed" : "status-inprogress";
        const statusLabel = isCompleted ? "Waitlisted" : formatState(user.onboardingState);

        const createdAt = user.createdAt
            ? user.createdAt.toDate().toLocaleDateString("en-US", {
                month: "short", day: "numeric", year: "numeric"
            })
            : "—";

        html += `
            <tr class="clickable" onclick="toggleChat('${user.uid}', this)">
                <td><strong>${escapeHtml(user.name || "—")}</strong></td>
                <td>${escapeHtml(user.phoneNumber || "—")}</td>
                <td>${user.age || "—"}</td>
                <td>${escapeHtml(user.city || "—")}</td>
                <td>${escapeHtml(user.gender || "—")}</td>
                <td>${escapeHtml(user.datingGenderPreference || "—")}</td>
                <td><span class="status-badge ${statusClass}">${statusLabel}</span></td>
                <td>${createdAt}</td>
            </tr>
            <tr id="chat-${user.uid}" style="display: none;">
                <td colspan="7" class="chat-history" id="chat-content-${user.uid}">
                    <div class="loading">Loading chat history...</div>
                </td>
            </tr>
        `;
    }

    html += `</tbody></table>`;
    container.innerHTML = html;
}

function formatState(state) {
    if (!state) return "Unknown";
    // Convert camelCase to readable: "awaitingName" → "Awaiting Name"
    return state
        .replace(/([A-Z])/g, " $1")
        .replace(/^./, s => s.toUpperCase())
        .trim();
}

// =============================================================================
// Chat History Expansion
// =============================================================================

async function toggleChat(uid, rowEl) {
    const chatRow = document.getElementById(`chat-${uid}`);
    if (!chatRow) return;

    const isVisible = chatRow.style.display !== "none";
    if (isVisible) {
        chatRow.style.display = "none";
        return;
    }

    chatRow.style.display = "table-row";

    // Load chat if not cached
    if (!chatCache[uid]) {
        try {
            const snapshot = await db.collection("users").document(uid)
                .collection("messages")
                .orderBy("timestamp", "asc")
                .get();

            const messages = [];
            snapshot.forEach(doc => messages.push(doc.data()));
            chatCache[uid] = messages;
        } catch (error) {
            console.error("Error loading chat:", error);
            chatCache[uid] = [];
        }
    }

    renderChat(uid, chatCache[uid]);
}

function renderChat(uid, messages) {
    const container = document.getElementById(`chat-content-${uid}`);

    if (messages.length === 0) {
        container.innerHTML = `<div style="color: rgba(255,255,255,0.3); text-align: center; padding: 20px;">No messages yet</div>`;
        return;
    }

    let html = "";
    let lastDate = "";

    for (const msg of messages) {
        // Date separator
        if (msg.timestamp) {
            const date = msg.timestamp.toDate().toLocaleDateString();
            if (date !== lastDate) {
                lastDate = date;
                html += `<div class="chat-timestamp">${date}</div>`;
            }
        }

        const side = msg.sender === "luna" ? "luna" : "user";
        const content = escapeHtml(msg.content || (msg.hasImage ? "[Photo]" : ""));
        if (!content) continue;

        html += `
            <div class="chat-message ${side}">
                <div class="chat-bubble">${content}</div>
            </div>
        `;
    }

    container.innerHTML = html;
}

// =============================================================================
// Utilities
// =============================================================================

function escapeHtml(text) {
    const div = document.createElement("div");
    div.textContent = text;
    return div.innerHTML;
}

// =============================================================================
// Start
// =============================================================================

init();
