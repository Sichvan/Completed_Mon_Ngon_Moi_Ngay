// backend/models/Recipe.js
const mongoose = require('mongoose');
const recipeSchema = new mongoose.Schema({
  name: { type: String, required: true },
  description: { type: String, required: true },
  imageUrl: { type: String, required: true },
  ingredients: [{ type: String }],
  instructions: [{ type: String }],
  category: { type: String, required: true, enum: ['breakfast', 'lunch', 'dinner', 'dessert'] }
});
module.exports = mongoose.model('Recipe', recipeSchema);