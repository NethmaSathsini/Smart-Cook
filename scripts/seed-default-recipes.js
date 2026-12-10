const { initializeApp, applicationDefault } = require('firebase-admin/app');
const { getFirestore, FieldValue } = require('firebase-admin/firestore');
const { execFileSync } = require('node:child_process');
const path = require('node:path');

const recipes = require('./default-recipes.json');

const projectId = 'smart-cook-ada0d';

async function seedRecipes() {
    if (process.env.FIRESTORE_EMULATOR_HOST) {
        throw new Error('Firestore emulator is enabled.');
    }

    execFileSync(
        process.execPath,
        [path.join(__dirname, 'validate-recipes.js')],
        { stdio: 'inherit' }
    );

    if (recipes.length !== 20) {
        throw new Error('Expected exactly 20 recipes.');
    }

    initializeApp({
        credential: applicationDefault(),
        projectId: projectId
    });

    const db = getFirestore();
    const collection = db.collection('default_recipes');
    const existing = await collection.get();

    if (!existing.empty) {
        throw new Error(
            'Collection already contains documents. Import cancelled.'
        );
    }

    const batch = db.batch();

    for (const recipe of recipes) {
        const { id, ...recipeData } = recipe;

        const document = collection.doc(id);

        batch.create(document, {
            ...recipeData,
            createdAt: FieldValue.serverTimestamp(),
            updatedAt: FieldValue.serverTimestamp()
        });
    }

    await batch.commit();

    console.log('Recipe seeding successful!');
    console.log('Project ID:', projectId);
    console.log('Collection: default_recipes');
    console.log('Recipes inserted:', recipes.length);

    const snapshot = await collection.get();

    console.log('Total documents in Firestore:', snapshot.size);
}

seedRecipes().catch(error => {
    console.error('Recipe seeding failed:', error.message);
    process.exitCode = 1;
});