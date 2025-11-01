// backend/models/SavedRecipe.js
const mongoose = require('mongoose');

const savedRecipeSchema = new mongoose.Schema({
  user: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
  recipe: { type: mongoose.Schema.Types.ObjectId, ref: 'Recipe', required: true },
});

// Đảm bảo một user chỉ có thể lưu một món ăn một lần
savedRecipeSchema.index({ user: 1, recipe: 1 }, { unique: true });

module.exports = mongoose.model('SavedRecipe', savedRecipeSchema);