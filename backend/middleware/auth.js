// backend/middleware/auth.js (FILE NÀY MỚI LÀ FILE GÂY LỖI)

const jwt = require('jsonwebtoken');

module.exports = function(req, res, next) {
  // 1. Lấy token từ header
  const token = req.header('Authorization')?.split(' ')[1]; // Lấy phần token sau "Bearer "

  // 2. Kiểm tra nếu không có token
  if (!token) {
    return res.status(401).json({ msg: 'No token, authorization denied' });
  }

  // 3. Xác thực token
  try {
    const decoded = jwt.verify(token, 'your_jwt_secret'); // Phải dùng cùng secret key

    // ❗️❗️ DÒNG QUAN TRỌNG NHẤT LÀ ĐÂY ❗️❗️
    // Gắn thông tin user (payload) đã giải mã vào đối tượng `req`
    // để các middleware sau (như admin.js) có thể sử dụng.
    req.user = decoded;

    next(); // Cho phép đi tiếp
  } catch (err) {
    // Nếu token sai (không hợp lệ, hết hạn), nó sẽ nhảy vào đây
    res.status(401).json({ msg: 'Token is not valid' });
  }
};