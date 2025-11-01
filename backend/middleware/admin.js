// backend/middleware/admin.js (TẠO FILE MỚI)

// Middleware này phải được dùng SAU middleware `auth`
const admin = (req, res, next) => {
  try {
    // `req.user` được gán từ middleware `auth` (auth.js)
    // và chúng ta đã thêm `role` vào token
    if (req.user.role !== 'admin') {
      return res.status(403).json({ msg: 'Truy cập bị từ chối. Cần quyền Admin.' });
    }
    // Nếu là admin, cho đi tiếp
    next();
  } catch (err) {
    res.status(401).json({ msg: 'Token không hợp lệ hoặc đã xảy ra lỗi.' });
  }
};

module.exports = admin;