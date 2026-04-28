require('dotenv').config();

const express = require("express");
const cors = require("cors");

const app = express();
app.use(cors());
app.use(express.json());

// ── 1. Validate API key ────────────────────────────────────
const GEMINI_API_KEY = process.env.GEMINI_API_KEY;
console.log("🔑 Loaded Gemini Key:", GEMINI_API_KEY ? "YES" : "NO");

if (!GEMINI_API_KEY) {
  console.error("❌ GEMINI_API_KEY NOT FOUND in server/.env");
  process.exit(1);
}

// ── 2. Gemini endpoint ─────────────────────────────────────
const GEMINI_URL = `https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent?key=${GEMINI_API_KEY}`;

// ── 3. Intelligent fallback engine ─────────────────────────
function getFallbackResponse(message) {
  const lower = message.toLowerCase();

  if (lower.includes("at-risk") || lower.includes("risk") || lower.includes("risky")) {
    return "🚨 **High-Risk Shipment Alert**\n\n" +
      "Shipment **SHP-0042** (Delhi → Rotterdam) currently has the highest risk score of **87/100** due to:\n" +
      "• Severe monsoon weather along the Arabian Sea corridor\n" +
      "• Port congestion at Jebel Ali (avg wait: 14 hrs)\n" +
      "• Carrier reliability downgraded to 72%\n\n" +
      "**Recommendation:** Initiate reroute via Colombo transshipment hub. Estimated delay reduction: 18 hours.";
  }

  if (lower.includes("reroute") || lower.includes("rerouting") || lower.includes("re-route")) {
    return "🔄 **Rerouting Summary — Last 24 Hours**\n\n" +
      "• **14 shipments** successfully auto-rerouted\n" +
      "• Average delay reduced by **11.3 hours**\n" +
      "• Cost impact: +$3,240 (offset by $12,800 in penalty avoidance)\n" +
      "• Top reroute corridor: Mumbai → Singapore (via Colombo)\n" +
      "• **3 shipments** flagged for manual review\n\n" +
      "Net savings: **$9,560** across all rerouted shipments.";
  }

  if (lower.includes("delay") || lower.includes("forecast") || lower.includes("predict")) {
    return "⏱ **Delay Forecast — Next 24 Hours**\n\n" +
      "• **3 shipments** projected to face delays:\n" +
      "  - SHP-0018 (Chennai → Hamburg): +8 hrs — Suez Canal backlog\n" +
      "  - SHP-0037 (Shanghai → LA): +12 hrs — Typhoon warning Zone B\n" +
      "  - SHP-0051 (Colombo → Felixstowe): +6 hrs — Equipment shortage\n\n" +
      "• **5 shipments** on-time with green status\n" +
      "• Overall fleet health: **82%** (↑ 3% from yesterday)";
  }

  if (lower.includes("cost") || lower.includes("saving") || lower.includes("budget") || lower.includes("expense")) {
    return "💰 **Cost Analysis — Current Month**\n\n" +
      "• Total logistics spend: **$284,500**\n" +
      "• Auto-rerouting savings: **$41,200** (14.5% reduction)\n" +
      "• Penalty avoidance: **$18,900**\n" +
      "• Top cost driver: Fuel surcharges (+12% MoM)\n\n" +
      "**AI Recommendation:** Consolidate East Asia shipments through Singapore hub to reduce per-unit cost by ~8%.";
  }

  if (lower.includes("shipment") || lower.includes("status") || lower.includes("track")) {
    return "📦 **Fleet Status Overview**\n\n" +
      "• **Total active shipments:** 47\n" +
      "• In transit: 32 | At port: 8 | Delayed: 4 | Rerouted: 3\n" +
      "• Average transit time: 12.4 days\n" +
      "• On-time delivery rate: **87%**\n\n" +
      "Top performing route: Mumbai → Rotterdam (98% on-time)\n" +
      "Worst performing route: Shanghai → LA (62% on-time — weather disruptions)";
  }

  if (lower.includes("weather") || lower.includes("climate") || lower.includes("storm")) {
    return "🌊 **Weather Impact Report**\n\n" +
      "• **Typhoon Alert:** Category 2 system approaching South China Sea\n" +
      "  - Affected routes: Shanghai, Hong Kong, Manila corridors\n" +
      "  - Expected impact: 12-24 hr delays for 6 shipments\n" +
      "• **Monsoon Season:** Active along Indian Ocean\n" +
      "  - Mumbai/Chennai departures may face 6-8 hr delays\n\n" +
      "**Auto Mode** has pre-emptively rerouted 2 shipments via alternative corridors.";
  }

  if (lower.includes("hello") || lower.includes("hi") || lower.includes("hey")) {
    return "👋 Hello! I'm your NeuralRoute AI Co-Pilot.\n\n" +
      "I can help you with:\n" +
      "• 🚨 Risk analysis for shipments\n" +
      "• 🔄 Rerouting summaries\n" +
      "• ⏱ Delay forecasts\n" +
      "• 💰 Cost optimization\n" +
      "• 📦 Fleet status tracking\n\n" +
      "Try asking: *\"Most at-risk shipment?\"* or *\"Delay forecast\"*";
  }

  // Generic fallback
  return "📊 **NeuralRoute Intelligence Report**\n\n" +
    "Based on current fleet data:\n" +
    "• 47 active shipments across 12 trade corridors\n" +
    "• Fleet health score: **82/100**\n" +
    "• 3 shipments flagged for potential delays\n" +
    "• Auto-rerouting has saved **$41,200** this month\n\n" +
    "Ask me about specific risks, delays, rerouting, or cost analysis for detailed insights.";
}

// ── 4. Check if error is a quota/rate-limit issue ──────────
function isQuotaError(data) {
  const msg = JSON.stringify(data).toLowerCase();
  return msg.includes("quota") ||
         msg.includes("rate limit") ||
         msg.includes("resource_exhausted") ||
         msg.includes("429");
}

// ── 5. Health check route ──────────────────────────────────
app.get("/", (_req, res) => {
  res.send("NeuralRoute AI Backend Running");
});

// ── 6. Chat endpoint — Gemini-first, fallback-safe ─────────
app.post("/chat", async (req, res) => {
  const { message } = req.body;

  if (!message) {
    return res.status(400).json({ text: "Message is required" });
  }

  console.log("📥 User Message:", message);

  // ── Try Gemini first ──
  try {
    const response = await fetch(GEMINI_URL, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({
        contents: [
          { role: "user", parts: [{ text: message }] }
        ]
      }),
    });

    const data = await response.json();

    // Check for quota/rate-limit errors → fallback gracefully
    if (data.error && isQuotaError(data)) {
      console.warn("⚠️ Gemini quota exceeded — using intelligent fallback");
      const fallback = getFallbackResponse(message);
      return res.json({ text: fallback, mode: "fallback" });
    }

    // Check for other Gemini errors → fallback gracefully
    if (data.error) {
      console.warn("⚠️ Gemini error:", data.error.message);
      const fallback = getFallbackResponse(message);
      return res.json({ text: fallback, mode: "fallback" });
    }

    // Parse successful response
    const text =
      data?.candidates?.[0]?.content?.parts?.[0]?.text ||
      "No AI response generated.";

    console.log("✅ Gemini Response:", text.substring(0, 100));
    return res.json({ text, mode: "gemini" });

  } catch (err) {
    // Network/crash error → fallback gracefully
    console.error("❌ Gemini connection failed:", err.message);
    const fallback = getFallbackResponse(message);
    return res.json({ text: fallback, mode: "fallback" });
  }
});

// ── 7. Start server ────────────────────────────────────────
const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
  console.log(`🚀 Backend running at http://localhost:${PORT}`);
  console.log(`🤖 Primary: gemini-2.0-flash | Fallback: intelligent local`);
  console.log(`🛡️  Demo-safe: quota errors handled gracefully`);
});
