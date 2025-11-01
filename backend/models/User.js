// backend/models/User.js
const mongoose = require('mongoose');

const userSchema = new mongoose.Schema({
  email: { type: String, required: true, unique: true },
  password: { type: String, required: true },
  // ❗️ THÊM MỚI: Thêm trường role
  role: {
    type: String,
    enum: ['user', 'admin'], // Chỉ cho phép 2 giá trị này
    default: 'user', // Mặc định là 'user'
  },
});

module.exports = mongoose.model('User', userSchema);