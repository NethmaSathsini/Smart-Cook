const { initializeApp, applicationDefault } = require('firebase-admin/app');
const { getFirestore } = require('firebase-admin/firestore');

initializeApp({
    credential: applicationDefault(),
    projectId: 'smart-cook-ada0d'
});

const db = getFirestore();

async function testConnection() {
    try {
        const snapshot = await db.collection('default_recipes').limit(1).get();

        console.log('Cloud Firestore connection successful!');
        console.log('Project ID: smart-cook-ada0d');
        console.log('Collection: default_recipes');
        console.log('Documents found:', snapshot.size);
    } catch (error) {
        console.error('Firestore connection failed:', error.message);
        process.exitCode = 1;
    }
}

testConnection();