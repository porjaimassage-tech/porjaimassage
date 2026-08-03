const multer = require('multer');
const path = require('path');
const fs = require('fs');

// Create uploads directories
const qrcodesDir = path.join(__dirname, '../../uploads', 'qrcodes');
const mediaDir = path.join(__dirname, '../../uploads', 'media');

[qrcodesDir, mediaDir].forEach(dir => {
  if (!fs.existsSync(dir)) {
    fs.mkdirSync(dir, { recursive: true });
    console.log(`📁 Created uploads directory: ${dir}`);
  }

  // Check directory permissions
  try {
    fs.accessSync(dir, fs.constants.W_OK);
    console.log(`✅ Uploads directory is writable: ${dir}`);
  } catch (err) {
    console.error(`❌ Uploads directory is NOT writable: ${dir}`, err);
    try {
      fs.chmodSync(dir, 0o777);
      console.log(`🔧 Fixed permissions for: ${dir}`);
    } catch (chmodErr) {
      console.error(`❌ Failed to fix permissions:`, chmodErr);
    }
  }
});

// QR Code storage configuration
const qrcodeStorage = multer.diskStorage({
  destination: (req, file, cb) => {
    if (!fs.existsSync(qrcodesDir)) {
      fs.mkdirSync(qrcodesDir, { recursive: true });
    }
    cb(null, qrcodesDir);
  },
  filename: (req, file, cb) => {
    const uniqueSuffix = Date.now() + '-' + Math.round(Math.random() * 1E9);
    const filename = file.fieldname + '-' + uniqueSuffix + path.extname(file.originalname);
    cb(null, filename);
  }
});

// Media storage configuration
const mediaStorage = multer.diskStorage({
  destination: (req, file, cb) => {
    if (!fs.existsSync(mediaDir)) {
      fs.mkdirSync(mediaDir, { recursive: true });
    }
    cb(null, mediaDir);
  },
  filename: (req, file, cb) => {
    const uniqueSuffix = Date.now() + '-' + Math.round(Math.random() * 1E9);
    const filename = 'media-' + uniqueSuffix + path.extname(file.originalname);
    cb(null, filename);
  }
});

// File filter for images only
const imageFileFilter = (req, file, cb) => {
  if (file.mimetype.startsWith('image/')) {
    cb(null, true);
  } else {
    cb(new Error('Only image files are allowed'), false);
  }
};

// Upload configurations
const uploadQRCode = multer({
  storage: qrcodeStorage,
  limits: { fileSize: 5 * 1024 * 1024 }, // 5MB
  fileFilter: imageFileFilter
});

const uploadMedia = multer({
  storage: mediaStorage,
  limits: { fileSize: 10 * 1024 * 1024 }, // 10MB
  fileFilter: imageFileFilter
});

// Error handling middleware
const handleMulterError = (err, req, res, next) => {
  if (err instanceof multer.MulterError) {
    console.error('❌ Multer error:', err);
    if (err.code === 'LIMIT_FILE_SIZE') {
      return res.status(400).json({ error: 'File too large. Maximum size is 5MB' });
    }
    return res.status(400).json({ error: err.message });
  } else if (err) {
    console.error('❌ Upload error:', err);
    return res.status(400).json({ error: err.message || 'File upload failed' });
  }
  next();
};

module.exports = {
  uploadQRCode,
  uploadMedia,
  handleMulterError
};
