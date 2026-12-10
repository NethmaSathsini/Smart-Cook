const recipes = require('./default-recipes.json');

const categories = [
    'Breakfast', 'Lunch', 'Dinner',
    'Snacks', 'Desserts', 'Beverages', 'Other'
];

const difficulties = ['Easy', 'Medium', 'Hard'];

const units = [
    'g', 'kg', 'ml', 'l', 'cup', 'tbsp',
    'tsp', 'piece', 'pinch', 'clove', 'slice', 'Other'
];

const ids = new Set();
const errors = [];

const isText = value =>
    typeof value === 'string' && value.trim().length > 0;

function validateRecipe(recipe) {
    const id = recipe.id;

    function check(condition, message) {
        if (!condition) {
            errors.push(`${id}: ${message}`);
        }
    }

    check(isText(id), 'Invalid recipe ID');
    check(!ids.has(id), 'Duplicate recipe ID');

    ids.add(id);

    check(
        isText(recipe.name) && recipe.name.length <= 100,
        'Invalid recipe name'
    );

    check(
        typeof recipe.description === 'string' &&
        recipe.description.length <= 500,
        'Invalid description'
    );

    check(categories.includes(recipe.category), 'Invalid category');
    check(difficulties.includes(recipe.difficulty), 'Invalid difficulty');

    check(
        Number.isInteger(recipe.prepTime) && recipe.prepTime >= 0,
        'Invalid preparation time'
    );

    check(
        Number.isInteger(recipe.cookTime) && recipe.cookTime >= 0,
        'Invalid cooking time'
    );

    check(
        Number.isInteger(recipe.servings) &&
        recipe.servings >= 1 &&
        recipe.servings <= 12,
        'Invalid servings'
    );

    check(typeof recipe.imagePath === 'string', 'Invalid image path');

    check(
        Array.isArray(recipe.ingredients) &&
        recipe.ingredients.length > 0,
        'Ingredients are required'
    );

    if (Array.isArray(recipe.ingredients)) {
        const ingredientNames = new Set();

        for (const ingredient of recipe.ingredients) {
            check(isText(ingredient.name), 'Invalid ingredient name');

            if (isText(ingredient.name)) {
                const normalized = ingredient.name
                    .trim()
                    .toLowerCase()
                    .replace(/\s+/g, ' ');

                check(
                    ingredient.normalizedName === normalized,
                    `Invalid normalized name: ${ingredient.name}`
                );

                check(
                    !ingredientNames.has(normalized),
                    `Duplicate ingredient: ${ingredient.name}`
                );

                ingredientNames.add(normalized);
            }

            check(
                Number.isFinite(ingredient.quantity) &&
                ingredient.quantity > 0,
                `Invalid quantity: ${ingredient.name}`
            );

            check(
                units.includes(ingredient.unit),
                `Invalid unit: ${ingredient.name}`
            );
        }
    }

    check(
        Array.isArray(recipe.instructions) &&
        recipe.instructions.length > 0 &&
        recipe.instructions.every(isText),
        'Invalid cooking instructions'
    );
}

if (!Array.isArray(recipes) || recipes.length === 0) {
    console.error('Dataset must contain at least one recipe.');
    process.exit(1);
}

for (const recipe of recipes) {
    if (!recipe || typeof recipe !== 'object' || Array.isArray(recipe)) {
        errors.push('Invalid recipe object');
        continue;
    }

    validateRecipe(recipe);
}

if (errors.length > 0) {
    console.error('Dataset validation failed.');

    for (const error of errors) {
        console.error(error);
    }

    process.exitCode = 1;
} else {
    console.log('Dataset validation successful!');
    console.log('Total recipes:', recipes.length);
    console.log('Unique recipe IDs:', ids.size);
    console.log('Validation errors: 0');
}