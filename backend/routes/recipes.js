const express = require('express');
const Recipe = require('../models/Recipe');
const SavedRecipe = require('../models/SavedRecipe');
const auth = require('../middleware/auth');
const admin = require('../middleware/admin');
const router = express.Router();

// ----------------------------------------------------
// --- API CÔNG KHAI (Public) ---
// ----------------------------------------------------

// GET /api/recipes - Lấy món ăn theo category VÀ tìm kiếm
router.get('/', async (req, res) => {
  try {
    const { category, search } = req.query;
    const filter = {};
    if (category) filter.category = category;

    if (search) {
      // 'i' = không phân biệt hoa thường
      filter.name = new RegExp(search, 'i');
    }

    const recipes = await Recipe.find(filter);
    res.json(recipes);
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
});

// ----------------------------------------------------
// --- API CHO USER ĐÃ ĐĂNG NHẬP (Auth required) ---
// ----------------------------------------------------

// GET /api/recipes/saved - Lấy các món ăn đã lưu
router.get('/saved', auth, async (req, res) => {
  try {
    const userId = req.user.userId;
    const savedRecipes = await SavedRecipe.find({ user: userId }).populate('recipe');
    // .populate('recipe') sẽ lấy toàn bộ thông tin chi tiết của món ăn
    res.json(savedRecipes.map(item => item.recipe));
  } catch (err) {
    console.error(err.message);
    res.status(500).json({ msg: 'Lỗi server khi lấy món ăn đã lưu' });
  }
});

// POST /api/recipes/save - Lưu một món ăn
router.post('/save', auth, async (req, res) => {
  try {
    const { recipeId } = req.body;
    const userId = req.user.userId;

    // Kiểm tra xem đã lưu chưa
    const existing = await SavedRecipe.findOne({ user: userId, recipe: recipeId });
    if (existing) {
      return res.status(400).json({ msg: 'Món ăn đã được lưu' });
    }

    const savedRecipe = new SavedRecipe({ user: userId, recipe: recipeId });
    await savedRecipe.save();
    res.status(201).json(savedRecipe);
  } catch (err) {
    console.error(err.message);
    res.status(500).json({ msg: 'Lỗi server khi lưu món ăn' });
  }
});

// DELETE /api/recipes/unsave/:recipeId - Bỏ lưu một món ăn
router.delete('/unsave/:recipeId', auth, async (req, res) => {
  try {
    const userId = req.user.userId;
    const { recipeId } = req.params; // Lấy ID từ URL parameter

    const deletedRecipe = await SavedRecipe.findOneAndDelete({
      user: userId,
      recipe: recipeId,
    });

    if (!deletedRecipe) {
      return res.status(404).json({ msg: 'Không tìm thấy món ăn đã lưu này.' });
    }

    res.status(200).json({ msg: 'Đã xóa món ăn khỏi danh sách đã lưu.' });
  } catch (err) {
    console.error(err.message);
    res.status(500).json({ msg: 'Lỗi server khi bỏ lưu món ăn' });
  }
});


// ----------------------------------------------------
// --- API CHO ADMIN (Admin required) ---
// ----------------------------------------------------

// POST /api/recipes - Tạo món ăn mới
router.post('/', [auth, admin], async (req, res) => {
  try {
    const { name, description, imageUrl, ingredients, instructions, category } = req.body;

    if (!name || !description || !imageUrl || !category) {
       return res.status(400).json({ msg: 'Vui lòng nhập các trường bắt buộc' });
    }

    const newRecipe = new Recipe({
      name, description, imageUrl, ingredients, instructions, category
    });

    const recipe = await newRecipe.save();
    res.status(201).json(recipe);
  } catch (err) {
    console.error(err.message);
    // ❗️ SỬA LỖI: Trả về JSON để Flutter không bị crash
    res.status(500).json({ msg: 'Lỗi server khi tạo món ăn', error: err.message });
  }
});

// PUT /api/recipes/:id - Cập nhật món ăn
router.put('/:id', [auth, admin], async (req, res) => {
  try {
    const { name, description, imageUrl, ingredients, instructions, category } = req.body;

    let recipe = await Recipe.findById(req.params.id);
    if (!recipe) return res.status(404).json({ msg: 'Không tìm thấy món ăn' });

    recipe = await Recipe.findByIdAndUpdate(
      req.params.id,
      { $set: { name, description, imageUrl, ingredients, instructions, category } },
      { new: true } // Trả về document đã được cập nhật
    );

    res.json(recipe);
  } catch (err) {
    console.error(err.message);
    // ❗️ SỬA LỖI: Trả về JSON để Flutter không bị crash
    res.status(500).json({ msg: 'Lỗi server khi cập nhật', error: err.message });
  }
});

// DELETE /api/recipes/:id - Xóa món ăn
router.delete('/:id', [auth, admin], async (req, res) => {
  try {
    let recipe = await Recipe.findById(req.params.id);
    if (!recipe) return res.status(404).json({ msg: 'Không tìm thấy món ăn' });

    // ❗️ SỬA LỖI 1: Dùng hàm Mongoose mới là findByIdAndDelete
    await Recipe.findByIdAndDelete(req.params.id);

    // Xóa món ăn này khỏi danh sách "đã lưu" của tất cả user
    await SavedRecipe.deleteMany({ recipe: req.params.id });

    // Gửi status 200 (OK) và thông báo JSON
    res.status(200).json({ msg: 'Đã xóa món ăn' });

  } catch (err) {
    console.error(err.message);
    // ❗️ SỬA LỖI 2: Trả về JSON để Flutter không bị crash
    res.status(500).json({ msg: 'Lỗi server khi xóa', error: err.message });
  }
});


module.exports = router;