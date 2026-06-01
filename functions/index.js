const functions = require("firebase-functions");
const admin = require("firebase-admin");
admin.initializeApp();

exports.onSOSCreated = functions.firestore
  .document("sessions/{sessionId}/emergency/current")
  .onWrite(async (change, context) => {
    const data = change.after.data();
    
    // Only proceed if the SOS is active
    if (!data || data.active === false) return null;

    const sessionId = context.params.sessionId;
    
    // 1. Get the session to find all participants
    const sessionDoc = await admin.firestore().collection("sessions").doc(sessionId).get();
    if (!sessionDoc.exists) return null;
    
    const members = sessionDoc.data().members || [];

    // 2. Collect FCM tokens for everyone except the person who sent the SOS
    const tokens = [];
    for (const uid of members) {
      if (uid === data.riderId) continue; 
      
      const userDoc = await admin.firestore().collection("users").doc(uid).get();
      if (userDoc.exists && userDoc.data().fcmToken) {
        tokens.push(userDoc.data().fcmToken);
      }
    }

    if (tokens.length === 0) {
        console.log("No recipient tokens found.");
        return null;
    }

    // 3. Send the Push Notification
    const message = {
      notification: {
        title: "🚨 EMERGENCY ALERT",
        body: `${data.riderName} needs assistance immediately!`,
      },
      data: {
        type: "sos",
        sessionId: sessionId,
        lat: String(data.lat),
        lng: String(data.lng),
      },
      tokens: tokens,
    };

    try {
        const response = await admin.messaging().sendEachForMulticast(message);
        console.log(`Successfully sent SOS to ${response.successCount} riders.`);
        return null;
    } catch (error) {
        console.error("Error sending message:", error);
        return null;
    }
  });