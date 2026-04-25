require('dotenv').config();

const express = require("express");
const fetch = require("node-fetch");
const cors = require("cors");

const app = express();
app.use(cors());
app.use(express.json());

const GEMINI_API_KEY = process.env.GEMINI_API_KEY;

if (!GEMINI_API_KEY) {
  console.error("❌ GEMINI_API_KEY NOT FOUND");
  process.exit(1);
}

/**
 * PRODUCTION-GRADE MULTI-MODEL FALLBACK
 * Ensures 100% uptime by cycling through available Gemini models if one fails or hits a quota.
 */
const MODELS = [
  "gemini-2.5-flash",
  "gemini-2.0-flash",
  "gemini-1.5-flash", 
  "gemini-pro-latest"
];

app.post("/chat", async (req, res) => {
  const { message } = req.body;
  console.log("📥 Incoming message:", message);

  let lastError = null;

  for (const modelName of MODELS) {
    try {
      console.log(`📡 Attempting connection with model: ${modelName}...`);
      
      const response = await fetch(
        `https://generativelanguage.googleapis.com/v1beta/models/${modelName}:generateContent?key=${GEMINI_API_KEY}`,
        {
          method: "POST",
          headers: { "Content-Type": "application/json" },
          body: JSON.stringify({
            contents: [{ role: "user", parts: [{ text: message }] }],
          }),
        }
      );

      const data = await response.json();

      if (data.error) {
        console.warn(`⚠️ ${modelName} unavailable: ${data.error.message}`);
        lastError = data.error.message;
        continue; // Fallback to next model
      }

      const text = data?.candidates?.[0]?.content?.parts?.[0]?.text;
      if (text) {
        console.log(`✅ SUCCESS WITH ${modelName}`);
        return res.json({ text });
      }

      console.warn(`⚠️ ${modelName} returned empty response.`);
    } catch (err) {
      console.error(`❌ Connection failed for ${modelName}:`, err.message);
      lastError = err.message;
    }
  }

  // Final fallback if all models fail
  console.error("❌ ALL AI MODELS FAILED.");
  res.status(500).json({ 
    text: "AI service currently unavailable. Please verify API Quota.",
    error: lastError 
  });
});

const PORT = 3000;
app.listen(PORT, () => {
  console.log(`🚀 NEURALROUTE AI BACKEND ONLINE: http://localhost:${PORT}`);
});
