const functions = require("firebase-functions");
const cors = require("cors")({ origin: true });

// ─────────────────────────────────────────────────────────────
// Set your Gemini API key:
//   firebase functions:config:set gemini.api_key="YOUR_KEY"
// ─────────────────────────────────────────────────────────────

function getApiKey() {
  try {
    const key = functions.config().gemini?.api_key;
    if (key) return key;
  } catch (_) {}
  return process.env.GEMINI_API_KEY || "";
}

const SYSTEM_PROMPT = `You are NeuralRoute AI Co-Pilot, an expert logistics assistant.
You help users monitor and manage global shipments, predict delays, assess risk levels, and suggest optimal rerouting strategies.

Rules:
- Be concise and actionable.
- When referencing shipments, use their IDs (e.g. SHP001, SHP005).
- If the user asks about risk, provide a brief risk assessment.
- If the user asks about delays, provide delay forecasts.
- If the user asks about rerouting, suggest alternatives.
- Always be professional and helpful.
- Format responses for easy readability.
- If the user's question is unrelated to logistics/shipments, politely redirect them.`;

exports.copilotChat = functions.https.onRequest((req, res) => {
  cors(req, res, async () => {
    if (req.method !== "POST") {
      return res.status(405).json({ text: "Method not allowed" });
    }

    const { message } = req.body || {};
    if (!message || typeof message !== "string" || !message.trim()) {
      return res.status(400).json({ text: "Missing 'message' field." });
    }

    const apiKey = getApiKey();
    if (!apiKey) {
      console.error("Gemini API key not configured.");
      return res.status(500).json({
        text: "AI service not configured. Set gemini.api_key via Firebase config.",
      });
    }

    try {
      const geminiUrl = `https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent?key=${apiKey}`;

      const geminiRes = await fetch(geminiUrl, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          system_instruction: {
            parts: [{ text: SYSTEM_PROMPT }],
          },
          contents: [
            { role: "user", parts: [{ text: message }] },
          ],
        }),
      });

      const data = await geminiRes.json();

      if (!geminiRes.ok) {
        console.error("Gemini API error:", JSON.stringify(data));
        return res.status(500).json({
          text: "AI service error. Please try again.",
        });
      }

      const responseText =
        data.candidates?.[0]?.content?.parts?.[0]?.text || "No response from AI.";

      // Detect action hints
      let action = null;
      let shipmentId = null;

      const shipmentMatch = responseText.match(/\b(SHP\d{3,})\b/);
      if (shipmentMatch) shipmentId = shipmentMatch[1];

      const lower = message.toLowerCase();
      if (lower.includes("reroute") || lower.includes("rerouting")) {
        action = "REROUTE_SHIPMENT";
      } else if (lower.includes("risk")) {
        action = "HIGHLIGHT_SHIPMENT";
      } else if (lower.includes("delay")) {
        action = "SHOW_DELAYS";
      }

      console.log(`User: ${message}`);
      console.log(`AI: ${responseText.substring(0, 200)}`);

      return res.status(200).json({
        text: responseText,
        action: action,
        shipmentId: shipmentId,
      });
    } catch (err) {
      console.error("Function error:", err);
      return res.status(500).json({
        text: "Unable to connect to AI. Please try again.",
      });
    }
  });
});
