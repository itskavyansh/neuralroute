const admin = require("firebase-admin");

// 🔥 IMPORTANT: point to YOUR KEY
const serviceAccount = require("./serviceAccountKey.json");

// 🔥 YOUR DATA
const data = require("./shipments.json");

// 🔥 INIT FIREBASE
admin.initializeApp({
  credential: admin.credential.cert(serviceAccount),
});

// 🔥 CONNECT FIRESTORE
const db = admin.firestore();

async function uploadData() {
  try {
    for (const item of data) {
  const id =
    item["ShipmentID"] ||
    item["Shipment ID"] ||
    item["shipmentID"] ||
    item["shipment_id"];

  if (!id) {
    console.log("❌ SKIPPING INVALID ITEM:", item);
    continue;
  }

  await db.collection("shipments").doc(id).set(item);

  console.log("Uploaded:", id);
}

    console.log("🔥 ALL DATA UPLOADED SUCCESSFULLY");
  } catch (error) {
    console.error("ERROR:", error);
  }
}

uploadData();