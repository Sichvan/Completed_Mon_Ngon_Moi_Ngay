// backend/routes/auth.js

const express = require('express');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const User = require('../models/User');
const router = express.Router();

// --- API ĐĂNG KÝ --- (Không thay đổi)
router.post('/register', async (req, res) => {
  try {
    const { email, password } = req.body;

    // Kiểm tra đầu vào
    if (!email || !password || !email.endsWith('@gmail.com')) {
      return res.status(400).json({ msg: 'Vui lòng cung cấp email @gmail.com và mật khẩu hợp lệ.' });
    }

    // Kiểm tra người dùng đã tồn tại chưa
    let user = await User.findOne({ email });
    if (user) {
      return res.status(400).json({ msg: 'Email này đã được sử dụng.' });
    }

    // Tạo người dùng mới và băm mật khẩu
    user = new User({ email, password });
    const salt = await bcrypt.genSalt(10);
    user.password = await bcrypt.hash(password, salt);

    await user.save();
    res.status(201).json({ msg: 'Tạo tài khoản thành công' });

  } catch (error) {
    console.error(error.message);
    res.status(500).json({ msg: 'Lỗi server' });
  }
});


// --- API ĐĂNG NHẬP (ĐÃ SỬA LỖI LOGIC) ---
router.post('/login', async (req, res) => {
  try {
    const { email, password } = req.body;

    // 1. Tìm người dùng bằng email
    const user = await User.findOne({ email });
    if (!user) {
      return res.status(400).json({ msg: 'Email hoặc mật khẩu không chính xác' });
    }

    // 2. So sánh mật khẩu
    const isMatch = await bcrypt.compare(password, user.password);
    if (!isMatch) {
      return res.status(400).json({ msg: 'Email hoặc mật khẩu không chính xác' });
    }

    // 3. ❗️ SỬA LẠI CHỖ NÀY: Thêm `role` vào payload của token
    // (Việc này quan trọng để middleware `admin.js` hoạt động)
    const payload = {
      userId: user.id,
      role: user.role // Thêm vai trò vào token
    };
    const token = jwt.sign(payload, 'your_jwt_secret', { expiresIn: 3600 }); // 1 giờ

    // ❗️ SỬA LẠI CHỖ NÀY: Trả về `role` cho Flutter
    // (Đây là mấu chốt để app Flutter biết bạn là admin)
    res.json({ token, email: user.email, role: user.role });

  } catch (error) {
    console.error(error.message);
    res.status(500).json({ msg: 'Lỗi server' });
  }
});

module.exports = router;