const fetch = require("node-fetch");
require("dotenv").config();

async function checkModel() {
  const url = `https://generativelanguage.googleapis.com/v1beta/models?key=${process.env.GEMINI_API_KEY}`;
  const res = await fetch(url);
  const data = await res.json();
  const models = data.models || [];
  const flash = models.find(m => m.name.includes("gemini-1.5-flash"));
  if (flash) {
    console.log("Found:", flash.name);
  } else {
    console.log("gemini-1.5-flash NOT FOUND. Available models:");
    models.forEach(m => console.log(m.name));
  }
}

checkModel();
