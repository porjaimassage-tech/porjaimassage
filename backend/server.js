const express = require('express');
const cors = require('cors');
const { Pool } = require('pg');
const multer = require('multer');
const path = require('path');
const fs = require('fs');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
require('dotenv').config();

// For fetch API (Node.js 18+ has built-in fetch, otherwise use node-fetch)
let fetch;
if (typeof globalThis.fetch === 'function') {
  fetch = globalThis.fetch;
} else {
  try {
    fetch = require('node-fetch');
  } catch (e) {
    console.warn('node-fetch not available. Translation feature may not work.');
    fetch = null;
  }
}

const JWT_SECRET = process.env.JWT_SECRET || 'thaimassage_secret_key_change_in_production';

const app = express();
const PORT = process.env.PORT || 3000;

// Database connection
const pool = new Pool({
  host: process.env.DB_HOST || 'db',
  port: process.env.DB_PORT || 5432,
  database: process.env.DB_NAME || 'thaimassage',
  user: process.env.DB_USER || 'thaimassage_user',
  password: process.env.DB_PASSWORD || 'thaimassage_pass',
  client_encoding: 'UTF8',
});

// Test database connection
pool.on('connect', () => {
  console.log('✅ Connected to PostgreSQL database');
});

pool.on('error', (err) => {
  console.error('❌ Unexpected error on idle client', err);
  process.exit(-1);
});

// Middleware
app.use(cors());
app.use(express.json({ charset: 'utf-8' }));
app.use(express.urlencoded({ extended: true, charset: 'utf-8' }));

// Set UTF-8 charset for all responses
app.use((req, res, next) => {
  res.setHeader('Content-Type', 'application/json; charset=utf-8');
  next();
});

// Create uploads directories if they don't exist
const qrcodesDir = path.join(__dirname, 'uploads', 'qrcodes');
const mediaDir = path.join(__dirname, 'uploads', 'media');

[qrcodesDir, mediaDir].forEach(dir => {
  if (!fs.existsSync(dir)) {
    fs.mkdirSync(dir, { recursive: true });
    console.log(`📁 Created uploads directory: ${dir}`);
  } else {
    console.log(`📁 Uploads directory exists: ${dir}`);
  }
  
  // Check directory permissions
  try {
    fs.accessSync(dir, fs.constants.W_OK);
    console.log(`✅ Uploads directory is writable: ${dir}`);
  } catch (err) {
    console.error(`❌ Uploads directory is NOT writable: ${dir}`, err);
    // Try to fix permissions (chmod 777)
    try {
      fs.chmodSync(dir, 0o777);
      console.log(`🔧 Fixed permissions for: ${dir}`);
    } catch (chmodErr) {
      console.error(`❌ Failed to fix permissions:`, chmodErr);
    }
  }
});

// Configure multer for QR code uploads
const qrcodeStorage = multer.diskStorage({
  destination: (req, file, cb) => {
    console.log(`📂 Multer destination: ${qrcodesDir}`);
    // Ensure directory exists before saving
    if (!fs.existsSync(qrcodesDir)) {
      fs.mkdirSync(qrcodesDir, { recursive: true });
    }
    cb(null, qrcodesDir);
  },
  filename: (req, file, cb) => {
    const uniqueSuffix = Date.now() + '-' + Math.round(Math.random() * 1E9);
    const filename = file.fieldname + '-' + uniqueSuffix + path.extname(file.originalname);
    console.log(`📝 Generated filename: ${filename}`);
    cb(null, filename);
  }
});

// Configure multer for media uploads
const mediaStorage = multer.diskStorage({
  destination: (req, file, cb) => {
    console.log(`📂 Multer destination: ${mediaDir}`);
    // Ensure directory exists before saving
    if (!fs.existsSync(mediaDir)) {
      fs.mkdirSync(mediaDir, { recursive: true });
    }
    cb(null, mediaDir);
  },
  filename: (req, file, cb) => {
    const uniqueSuffix = Date.now() + '-' + Math.round(Math.random() * 1E9);
    const filename = 'media-' + uniqueSuffix + path.extname(file.originalname);
    console.log(`📝 Generated filename: ${filename}`);
    cb(null, filename);
  }
});

const imageFileFilter = (req, file, cb) => {
  // Accept only image files
  if (file.mimetype.startsWith('image/')) {
    cb(null, true);
  } else {
    cb(new Error('Only image files are allowed'), false);
  }
};

const upload = multer({
  storage: qrcodeStorage,
  limits: {
    fileSize: 5 * 1024 * 1024 // 5MB limit
  },
  fileFilter: imageFileFilter
});

const mediaUpload = multer({
  storage: mediaStorage,
  limits: {
    fileSize: 10 * 1024 * 1024 // 10MB limit for media
  },
  fileFilter: imageFileFilter
});

// Error handling middleware for multer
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

// Serve uploaded files
app.use('/uploads', express.static(path.join(__dirname, 'uploads')));

// ========== AUTHENTICATION MIDDLEWARE ==========

// Simple authentication middleware
const authenticateToken = (req, res, next) => {
  const authHeader = req.headers['authorization'];
  const token = authHeader && authHeader.split(' ')[1];

  if (!token) {
    return res.status(401).json({ error: 'Access token required' });
  }

  jwt.verify(token, JWT_SECRET, (err, user) => {
    if (err) {
      return res.status(403).json({ error: 'Invalid or expired token' });
    }
    req.user = user;
    next();
  });
};

// Health check endpoint
app.get('/health', (req, res) => {
  res.json({ status: 'ok', message: 'Thai Massage API is running' });
});

// Get all translations for a specific language
app.get('/api/translations/:lang', async (req, res) => {
  try {
    const { lang } = req.params;
    const validLangs = ['th', 'en', 'zh', 'ko', 'ja'];
    
    if (!validLangs.includes(lang)) {
      return res.status(400).json({ error: 'Invalid language code' });
    }

    const result = await pool.query(
      'SELECT translation_key, translation_value FROM translations WHERE language_code = $1',
      [lang]
    );

    // Convert array to object for easier frontend usage
    const translations = {};
    result.rows.forEach(row => {
      translations[row.translation_key] = row.translation_value;
    });

    res.json({ language: lang, translations });
  } catch (error) {
    console.error('Error fetching translations:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Get all translations (for admin or bulk operations)
app.get('/api/translations', async (req, res) => {
  try {
    const result = await pool.query(
      'SELECT language_code, translation_key, translation_value FROM translations ORDER BY language_code, translation_key'
    );

    // Group by language
    const translations = {};
    result.rows.forEach(row => {
      if (!translations[row.language_code]) {
        translations[row.language_code] = {};
      }
      translations[row.language_code][row.translation_key] = row.translation_value;
    });

    res.json(translations);
  } catch (error) {
    console.error('Error fetching all translations:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Update translation (for admin - protected)
app.put('/api/translations/:lang/:key', authenticateToken, async (req, res) => {
  try {
    const { lang, key } = req.params;
    const { translation_value } = req.body;

    if (!translation_value) {
      return res.status(400).json({ error: 'translation_value is required' });
    }

    // Check if translation exists, if not create it
    const checkResult = await pool.query(
      'SELECT * FROM translations WHERE language_code = $1 AND translation_key = $2',
      [lang, key]
    );

    let result;
    if (checkResult.rows.length === 0) {
      // Create new translation
      result = await pool.query(
        `INSERT INTO translations (language_code, translation_key, translation_value)
         VALUES ($1, $2, $3)
         RETURNING *`,
        [lang, key, translation_value]
      );
    } else {
      // Update existing translation
      result = await pool.query(
        `UPDATE translations 
         SET translation_value = $1, updated_at = NOW() 
         WHERE language_code = $2 AND translation_key = $3 
         RETURNING *`,
        [translation_value, lang, key]
      );
    }

    res.json({
      success: true,
      translation: result.rows[0]
    });
  } catch (error) {
    console.error('Error updating translation:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// ========== BOOKING ENDPOINTS ==========

// Create a new booking
app.post('/api/bookings', async (req, res) => {
  try {
    const { full_name, phone_number, service_type, booking_date, booking_time, notes, duration, pax } = req.body;

    // Validation
    if (!full_name || !phone_number || !service_type || !booking_date || !booking_time) {
      return res.status(400).json({ 
        error: 'Missing required fields',
        message: 'Please fill in all required fields'
      });
    }

    // Validate date format and ensure it's not in the past
    const bookingDateTime = new Date(`${booking_date}T${booking_time}`);
    const now = new Date();
    
    if (bookingDateTime < now) {
      return res.status(400).json({ 
        error: 'Invalid date',
        message: 'Booking date and time cannot be in the past'
      });
    }

    // Validate business hours (10:00 - 22:30)
    if (booking_time < "10:00" || booking_time > "22:30") {
      return res.status(400).json({
        error: 'Outside business hours',
        message: 'Please select a time between 10:00 and 22:30'
      });
    }

    // Check for duplicate bookings (same phone, date, and time)
    const duplicateCheck = await pool.query(
      `SELECT id FROM bookings 
       WHERE phone_number = $1 AND booking_date = $2 AND booking_time = $3 AND status != 'cancelled'`,
      [phone_number, booking_date, booking_time]
    );

    if (duplicateCheck.rows.length > 0) {
      return res.status(409).json({ 
        error: 'Duplicate booking',
        message: 'You already have a booking at this date and time'
      });
    }

    // Insert booking
    const result = await pool.query(
      `INSERT INTO bookings (full_name, phone_number, service_type, booking_date, booking_time, notes, status, duration, pax)
       VALUES ($1, $2, $3, $4, $5, $6, 'pending', $7, $8)
       RETURNING *`,
      [full_name, phone_number, service_type, booking_date, booking_time, notes || null, duration || null, pax || null]
    );

    const booking = result.rows[0];

    // Telegram Notification
    const telegramToken = process.env.TELEGRAM_BOT_TOKEN;
    const telegramChatId = process.env.TELEGRAM_CHAT_ID;
    
    console.log('--- TELEGRAM DEBUG ---');
    console.log('Token exists?', !!telegramToken);
    console.log('ChatId exists?', !!telegramChatId);
    console.log('Token length:', telegramToken ? telegramToken.length : 0);
    console.log('ChatId:', telegramChatId);
    
    if (telegramToken && telegramChatId) {
      try {
        let formattedDate = booking.booking_date;
        if (booking.booking_date instanceof Date) {
            // Adjust timezone before splitting to ensure correct local date
            const d = new Date(booking.booking_date);
            d.setMinutes(d.getMinutes() - d.getTimezoneOffset());
            formattedDate = d.toISOString().split('T')[0];
        }
        const formattedTime = String(booking.booking_time).substring(0, 5);

        const message = `🔔 *New Booking!*

*Name:* ${booking.full_name}
*Phone:* ${booking.phone_number}
*Service:* ${booking.service_type}
*Duration:* ${booking.duration || '-'}
*Pax:* ${booking.pax || '-'}
*Date:* ${formattedDate}
*Time:* ${formattedTime}
*Notes:* ${booking.notes || '-'}`;

        const telegramUrl = `https://api.telegram.org/bot${telegramToken}/sendMessage`;
        const tgResponse = await fetch(telegramUrl, {
          method: 'POST',
          headers: {
            'Content-Type': 'application/json'
          },
          body: JSON.stringify({
            chat_id: telegramChatId,
            text: message,
            parse_mode: 'Markdown'
          })
        });
        const tgResult = await tgResponse.json();
        console.log('Telegram API Response:', tgResult);
      } catch (tgError) {
        console.error('Error sending Telegram notification:', tgError);
        // We don't fail the booking if Telegram fails
      }
    }

    res.status(201).json({
      success: true,
      message: 'Booking created successfully',
      booking: booking
    });
  } catch (error) {
    console.error('Error creating booking:', error);
    res.status(500).json({ 
      error: 'Internal server error',
      message: 'Failed to create booking. Please try again later.'
    });
  }
});

// Get all bookings (for admin - can add authentication later)
app.get('/api/bookings', async (req, res) => {
  try {
    const { status, date } = req.query;
    let query = 'SELECT * FROM bookings WHERE 1=1';
    const params = [];
    let paramCount = 0;

    if (status) {
      paramCount++;
      query += ` AND status = $${paramCount}`;
      params.push(status);
    }

    if (date) {
      paramCount++;
      query += ` AND booking_date = $${paramCount}`;
      params.push(date);
    }

    query += ' ORDER BY booking_date DESC, booking_time DESC';

    const result = await pool.query(query, params);
    res.json({ bookings: result.rows });
  } catch (error) {
    console.error('Error fetching bookings:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Get booking by ID
app.get('/api/bookings/:id', async (req, res) => {
  try {
    const { id } = req.params;
    const result = await pool.query('SELECT * FROM bookings WHERE id = $1', [id]);

    if (result.rows.length === 0) {
      return res.status(404).json({ error: 'Booking not found' });
    }

    res.json({ booking: result.rows[0] });
  } catch (error) {
    console.error('Error fetching booking:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Update booking status (for admin - old endpoint, kept for compatibility)
app.patch('/api/bookings/:id/status', async (req, res) => {
  try {
    const { id } = req.params;
    const { status } = req.body;

    const validStatuses = ['pending', 'confirmed', 'cancelled', 'completed'];
    if (!validStatuses.includes(status)) {
      return res.status(400).json({ error: 'Invalid status' });
    }

    const result = await pool.query(
      `UPDATE bookings 
       SET status = $1, updated_at = NOW() 
       WHERE id = $2 
       RETURNING *`,
      [status, id]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({ error: 'Booking not found' });
    }

    res.json({ booking: result.rows[0] });
  } catch (error) {
    console.error('Error updating booking status:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// ========== ADMIN AUTHENTICATION ENDPOINTS ==========

// Admin login
app.post('/api/admin/login', async (req, res) => {
  try {
    const { username, password } = req.body;

    if (!username || !password) {
      return res.status(400).json({ error: 'Username and password are required' });
    }

    // Get user from database
    const result = await pool.query(
      'SELECT * FROM admin_users WHERE username = $1',
      [username]
    );

    if (result.rows.length === 0) {
      return res.status(401).json({ error: 'Invalid credentials' });
    }

    const user = result.rows[0];

    // Verify password using bcrypt
    const validPassword = await bcrypt.compare(password, user.password_hash);
    if (!validPassword) {
      return res.status(401).json({ error: 'Invalid credentials' });
    }

    // Update last login
    await pool.query(
      'UPDATE admin_users SET last_login = NOW() WHERE id = $1',
      [user.id]
    );

    // Generate JWT token
    const token = jwt.sign(
      { id: user.id, username: user.username },
      JWT_SECRET,
      { expiresIn: '24h' }
    );

    res.json({
      success: true,
      token,
      user: {
        id: user.id,
        username: user.username
      }
    });
  } catch (error) {
    console.error('Error during login:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Verify token
app.get('/api/admin/verify', authenticateToken, (req, res) => {
  res.json({
    success: true,
    user: req.user
  });
});

// ========== ADMIN BOOKING MANAGEMENT ENDPOINTS ==========

// Get all bookings (protected)
app.get('/api/admin/bookings', authenticateToken, async (req, res) => {
  try {
    const { status, date, page = 1, limit = 50 } = req.query;
    let query = 'SELECT * FROM bookings WHERE 1=1';
    const params = [];
    let paramCount = 0;

    if (status) {
      paramCount++;
      query += ` AND status = $${paramCount}`;
      params.push(status);
    }

    if (date) {
      paramCount++;
      query += ` AND booking_date = $${paramCount}`;
      params.push(date);
    }

    query += ' ORDER BY booking_date DESC, booking_time DESC';

    // Add pagination
    const offset = (page - 1) * limit;
    paramCount++;
    query += ` LIMIT $${paramCount}`;
    params.push(limit);
    paramCount++;
    query += ` OFFSET $${paramCount}`;
    params.push(offset);

    const result = await pool.query(query, params);
    
    // Get total count
    let countQuery = 'SELECT COUNT(*) FROM bookings WHERE 1=1';
    const countParams = [];
    let countParamCount = 0;
    
    if (status) {
      countParamCount++;
      countQuery += ` AND status = $${countParamCount}`;
      countParams.push(status);
    }
    
    if (date) {
      countParamCount++;
      countQuery += ` AND booking_date = $${countParamCount}`;
      countParams.push(date);
    }
    
    const countResult = await pool.query(countQuery, countParams);
    const total = parseInt(countResult.rows[0].count);

    res.json({
      bookings: result.rows,
      pagination: {
        page: parseInt(page),
        limit: parseInt(limit),
        total,
        totalPages: Math.ceil(total / limit)
      }
    });
  } catch (error) {
    console.error('Error fetching bookings:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Update booking status (protected)
app.patch('/api/admin/bookings/:id/status', authenticateToken, async (req, res) => {
  try {
    const { id } = req.params;
    const { status } = req.body;

    const validStatuses = ['pending', 'confirmed', 'cancelled', 'completed'];
    if (!validStatuses.includes(status)) {
      return res.status(400).json({ error: 'Invalid status' });
    }

    const result = await pool.query(
      `UPDATE bookings 
       SET status = $1, updated_at = NOW() 
       WHERE id = $2 
       RETURNING *`,
      [status, id]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({ error: 'Booking not found' });
    }

    res.json({ 
      success: true,
      booking: result.rows[0] 
    });
  } catch (error) {
    console.error('Error updating booking status:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Delete booking (protected)
app.delete('/api/admin/bookings/:id', authenticateToken, async (req, res) => {
  try {
    const { id } = req.params;

    const result = await pool.query(
      'DELETE FROM bookings WHERE id = $1 RETURNING *',
      [id]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({ error: 'Booking not found' });
    }

    res.json({ 
      success: true,
      message: 'Booking deleted successfully'
    });
  } catch (error) {
    console.error('Error deleting booking:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// ========== QR CODE UPLOAD ENDPOINTS ==========

// Upload QR Code image (temporarily without auth for debugging)
app.post('/api/admin/qrcode/upload', upload.single('qrcode'), handleMulterError, async (req, res) => {
  try {
    console.log('📤 QR Code upload request received');
    console.log('📦 Request body:', req.body);
    console.log('📁 Request file:', req.file);
    console.log('📁 Request files:', req.files);
    
    if (!req.file) {
      console.error('❌ No file uploaded');
      console.error('❌ Multer error:', req.file);
      return res.status(400).json({ error: 'No file uploaded' });
    }
    
    console.log(`✅ File uploaded: ${req.file.filename} at ${req.file.path}`);
    console.log(`📊 File size: ${req.file.size} bytes`);
    console.log(`📊 File mimetype: ${req.file.mimetype}`);
    
    // Verify file exists on disk
    if (fs.existsSync(req.file.path)) {
      const stats = fs.statSync(req.file.path);
      console.log(`✅ File exists on disk: ${req.file.path} (${stats.size} bytes)`);
    } else {
      console.error(`❌ File does NOT exist on disk: ${req.file.path}`);
      return res.status(500).json({ error: 'File was not saved to disk' });
    }

    const { type } = req.body; // 'line' or 'wechat'
    
    if (!type || !['line', 'wechat'].includes(type)) {
      // Delete uploaded file if type is invalid
      fs.unlinkSync(req.file.path);
      return res.status(400).json({ error: 'Invalid QR code type. Must be "line" or "wechat"' });
    }

    const fileUrl = `/uploads/qrcodes/${req.file.filename}`;

    // Store QR code URL in database using translations table
    const key = `qr_code_${type}`;
    
    // Get current language (default to 'th' for contact info)
    const lang = req.body.language || 'th';

    // Check if exists, update or insert
    const checkResult = await pool.query(
      'SELECT * FROM translations WHERE language_code = $1 AND translation_key = $2',
      [lang, key]
    );

    if (checkResult.rows.length > 0) {
      // Delete old file if exists
      const oldValue = checkResult.rows[0].translation_value;
      if (oldValue && oldValue.startsWith('/uploads/')) {
        const oldPath = path.join(__dirname, oldValue);
        if (fs.existsSync(oldPath)) {
          try {
            fs.unlinkSync(oldPath);
          } catch (err) {
            console.error('Error deleting old file:', err);
          }
        }
      }

      // Update
      const updateResult = await pool.query(
        'UPDATE translations SET translation_value = $1, updated_at = NOW() WHERE language_code = $2 AND translation_key = $3 RETURNING *',
        [fileUrl, lang, key]
      );
      console.log(`✅ Updated QR code ${type} for language ${lang}:`, updateResult.rows[0]);
    } else {
      // Insert
      const insertResult = await pool.query(
        'INSERT INTO translations (language_code, translation_key, translation_value) VALUES ($1, $2, $3) RETURNING *',
        [lang, key, fileUrl]
      );
      console.log(`✅ Inserted QR code ${type} for language ${lang}:`, insertResult.rows[0]);
    }

    // Verify file still exists before responding
    if (!fs.existsSync(req.file.path)) {
      console.error(`❌ File was deleted before response: ${req.file.path}`);
      return res.status(500).json({ error: 'File was deleted before saving' });
    }
    
    const response = {
      success: true,
      url: fileUrl,
      message: 'QR code uploaded successfully',
      filePath: req.file.path,
      fileSize: req.file.size
    };
    
    console.log(`✅ QR Code upload successful:`, response);
    console.log(`✅ File saved at: ${req.file.path}`);
    res.json(response);
  } catch (error) {
    console.error('Error uploading QR code:', error);
    // Delete file if there's an error
    if (req.file && req.file.path) {
      fs.unlinkSync(req.file.path);
    }
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Get QR Code URLs
app.get('/api/qrcodes/:type', async (req, res) => {
  try {
    const { type } = req.params;
    const { lang = 'th' } = req.query;

    if (!['line', 'wechat'].includes(type)) {
      return res.status(400).json({ error: 'Invalid QR code type' });
    }

    const key = `qr_code_${type}`;
    const result = await pool.query(
      'SELECT translation_value FROM translations WHERE language_code = $1 AND translation_key = $2',
      [lang, key]
    );

    if (result.rows.length > 0 && result.rows[0].translation_value) {
      res.json({ url: result.rows[0].translation_value });
    } else {
      res.json({ url: null });
    }
  } catch (error) {
    console.error('Error fetching QR code:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Delete QR Code
app.delete('/api/admin/qrcodes/:type', authenticateToken, async (req, res) => {
  try {
    const { type } = req.params;
    const { lang = 'th' } = req.query;

    if (!['line', 'wechat'].includes(type)) {
      return res.status(400).json({ error: 'Invalid QR code type' });
    }

    const key = `qr_code_${type}`;
    const result = await pool.query(
      'SELECT translation_value FROM translations WHERE language_code = $1 AND translation_key = $2',
      [lang, key]
    );

    if (result.rows.length > 0 && result.rows[0].translation_value) {
      const filePath = result.rows[0].translation_value;
      const fullPath = path.join(__dirname, filePath);
      
      // Delete file
      if (fs.existsSync(fullPath)) {
        fs.unlinkSync(fullPath);
      }

      // Delete from database
      await pool.query(
        'DELETE FROM translations WHERE language_code = $1 AND translation_key = $2',
        [lang, key]
      );

      res.json({ success: true, message: 'QR code deleted successfully' });
    } else {
      res.status(404).json({ error: 'QR code not found' });
    }
  } catch (error) {
    console.error('Error deleting QR code:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// ========== MEDIA LIBRARY ENDPOINTS ==========

// Upload media file
app.post('/api/admin/media/upload', authenticateToken, mediaUpload.single('file'), handleMulterError, async (req, res) => {
  try {
    if (!req.file) {
      return res.status(400).json({ error: 'No file uploaded' });
    }

    const { category, description } = req.body;
    const fileUrl = `/uploads/media/${req.file.filename}`;
    const filePath = req.file.path;

    // Get file type from extension
    const ext = path.extname(req.file.originalname).toLowerCase();
    const fileType = ext.substring(1); // Remove the dot

    // Insert into database
    const result = await pool.query(
      `INSERT INTO media_files (filename, original_filename, file_path, file_url, file_type, mime_type, file_size, category, description, uploaded_by)
       VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10)
       RETURNING *`,
      [
        req.file.filename,
        req.file.originalname,
        filePath,
        fileUrl,
        fileType,
        req.file.mimetype,
        req.file.size,
        category || null,
        description || null,
        req.user.username || 'admin'
      ]
    );

    res.json({
      success: true,
      media: result.rows[0],
      message: 'File uploaded successfully'
    });
  } catch (error) {
    console.error('Error uploading media:', error);
    // Delete file if there's an error
    if (req.file && req.file.path) {
      try {
        fs.unlinkSync(req.file.path);
      } catch (unlinkErr) {
        console.error('Error deleting file:', unlinkErr);
      }
    }
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Get media categories (for filtering) - MUST be before :id routes
app.get('/api/admin/media/categories', authenticateToken, async (req, res) => {
  try {
    const result = await pool.query(
      'SELECT DISTINCT category FROM media_files WHERE category IS NOT NULL ORDER BY category'
    );
    res.json({ categories: result.rows.map(row => row.category) });
  } catch (error) {
    console.error('Error fetching categories:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Get all media files
app.get('/api/admin/media', authenticateToken, async (req, res) => {
  try {
    const { category, file_type, page = 1, limit = 50, search } = req.query;
    let query = 'SELECT * FROM media_files WHERE 1=1';
    const params = [];
    let paramCount = 0;

    if (category) {
      paramCount++;
      query += ` AND category = $${paramCount}`;
      params.push(category);
    }

    if (file_type) {
      paramCount++;
      query += ` AND file_type = $${paramCount}`;
      params.push(file_type);
    }

    if (search) {
      paramCount++;
      query += ` AND (original_filename ILIKE $${paramCount} OR description ILIKE $${paramCount})`;
      params.push(`%${search}%`);
    }

    query += ' ORDER BY created_at DESC';

    // Add pagination
    const offset = (page - 1) * limit;
    paramCount++;
    query += ` LIMIT $${paramCount}`;
    params.push(limit);
    paramCount++;
    query += ` OFFSET $${paramCount}`;
    params.push(offset);

    const result = await pool.query(query, params);

    // Get total count
    let countQuery = 'SELECT COUNT(*) FROM media_files WHERE 1=1';
    const countParams = [];
    let countParamCount = 0;

    if (category) {
      countParamCount++;
      countQuery += ` AND category = $${countParamCount}`;
      countParams.push(category);
    }

    if (file_type) {
      countParamCount++;
      countQuery += ` AND file_type = $${countParamCount}`;
      countParams.push(file_type);
    }

    if (search) {
      countParamCount++;
      countQuery += ` AND (original_filename ILIKE $${countParamCount} OR description ILIKE $${countParamCount})`;
      countParams.push(`%${search}%`);
    }

    const countResult = await pool.query(countQuery, countParams);
    const total = parseInt(countResult.rows[0].count);

    res.json({
      media: result.rows,
      pagination: {
        page: parseInt(page),
        limit: parseInt(limit),
        total,
        totalPages: Math.ceil(total / limit)
      }
    });
  } catch (error) {
    console.error('Error fetching media:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Get single media file
app.get('/api/admin/media/:id', authenticateToken, async (req, res) => {
  try {
    const { id } = req.params;
    const result = await pool.query('SELECT * FROM media_files WHERE id = $1', [id]);

    if (result.rows.length === 0) {
      return res.status(404).json({ error: 'Media file not found' });
    }

    res.json({ media: result.rows[0] });
  } catch (error) {
    console.error('Error fetching media:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Delete media file
app.delete('/api/admin/media/:id', authenticateToken, async (req, res) => {
  try {
    const { id } = req.params;

    // Get file info before deleting
    const result = await pool.query('SELECT * FROM media_files WHERE id = $1', [id]);

    if (result.rows.length === 0) {
      return res.status(404).json({ error: 'Media file not found' });
    }

    const media = result.rows[0];

    // Delete file from disk
    if (fs.existsSync(media.file_path)) {
      try {
        fs.unlinkSync(media.file_path);
        console.log(`✅ Deleted file: ${media.file_path}`);
      } catch (unlinkErr) {
        console.error('Error deleting file from disk:', unlinkErr);
        // Continue with database deletion even if file deletion fails
      }
    }

    // Delete from database
    await pool.query('DELETE FROM media_files WHERE id = $1', [id]);

    res.json({ success: true, message: 'Media file deleted successfully' });
  } catch (error) {
    console.error('Error deleting media:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Update media file metadata
app.put('/api/admin/media/:id', authenticateToken, async (req, res) => {
  try {
    const { id } = req.params;
    const { category, description, slot_name, original_filename } = req.body;

    // If slot_name is being set, first clear it from any other media
    if (slot_name) {
      await pool.query(
        'UPDATE media_files SET slot_name = NULL WHERE slot_name = $1 AND id != $2',
        [slot_name, id]
      );
    }

    const result = await pool.query(
      `UPDATE media_files 
       SET category = COALESCE($1, category), 
           description = COALESCE($2, description),
           slot_name = $3,
           original_filename = COALESCE($4, original_filename),
           updated_at = NOW()
       WHERE id = $5
       RETURNING *`,
      [category, description, slot_name || null, original_filename, id]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({ error: 'Media file not found' });
    }

    res.json({
      success: true,
      media: result.rows[0]
    });
  } catch (error) {
    console.error('Error updating media:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// ========== SITE SETTINGS API (Global settings for all languages) ==========

// Get all site settings (public - for frontend)
app.get('/api/settings', async (req, res) => {
  try {
    const result = await pool.query('SELECT setting_key, setting_value FROM site_settings ORDER BY setting_key');
    res.setHeader('Content-Type', 'application/json; charset=utf-8');
    res.json({ settings: result.rows });
  } catch (error) {
    console.error('Error fetching settings:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Get site setting by key (public)
app.get('/api/settings/:key', async (req, res) => {
  try {
    const { key } = req.params;
    const result = await pool.query(
      'SELECT setting_value FROM site_settings WHERE setting_key = $1',
      [key]
    );
    
    if (result.rows.length === 0) {
      return res.json({ value: null });
    }
    
    res.json({ key, value: result.rows[0].setting_value });
  } catch (error) {
    console.error('Error fetching setting:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Update site setting (admin only)
app.put('/api/admin/settings/:key', authenticateToken, async (req, res) => {
  try {
    const { key } = req.params;
    const { value } = req.body;
    
    const result = await pool.query(
      `INSERT INTO site_settings (setting_key, setting_value, updated_at) 
       VALUES ($1, $2, NOW()) 
       ON CONFLICT (setting_key) 
       DO UPDATE SET setting_value = $2, updated_at = NOW()
       RETURNING *`,
      [key, value]
    );
    
    res.json({ success: true, setting: result.rows[0] });
  } catch (error) {
    console.error('Error updating setting:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Get all site settings (admin)
app.get('/api/admin/settings', authenticateToken, async (req, res) => {
  try {
    const result = await pool.query('SELECT * FROM site_settings ORDER BY setting_key');
    res.json({ settings: result.rows });
  } catch (error) {
    console.error('Error fetching settings:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// ========== ABOUT CONTENT API ==========

// Get about content for all languages (admin)
app.get('/api/admin/about', authenticateToken, async (req, res) => {
  try {
    const result = await pool.query(
      'SELECT language_code, content FROM about_content ORDER BY language_code'
    );
    
    const content = {};
    result.rows.forEach(row => {
      // Ensure content is properly decoded
      content[`content_${row.language_code}`] = row.content || '';
    });
    
    res.setHeader('Content-Type', 'application/json; charset=utf-8');
    res.json(content);
  } catch (error) {
    console.error('Error fetching about content:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Save about content for all languages (admin)
app.post('/api/admin/about', authenticateToken, async (req, res) => {
  try {
    const { content_th, content_en, content_zh, content_ko, content_ja } = req.body;
    
    if (!content_th) {
      return res.status(400).json({ error: 'Thai content is required' });
    }
    
    const languages = [
      { code: 'th', content: content_th },
      { code: 'en', content: content_en || '' },
      { code: 'zh', content: content_zh || '' },
      { code: 'ko', content: content_ko || '' },
      { code: 'ja', content: content_ja || '' }
    ];
    
    // Set client encoding to UTF-8 for this connection
    await pool.query('SET client_encoding = \'UTF8\'');
    
    for (const lang of languages) {
      await pool.query(
        `INSERT INTO about_content (language_code, content, updated_at) 
         VALUES ($1, $2, NOW()) 
         ON CONFLICT (language_code) 
         DO UPDATE SET content = $2, updated_at = NOW()`,
        [lang.code, lang.content]
      );
    }
    
    res.setHeader('Content-Type', 'application/json; charset=utf-8');
    res.json({ success: true, message: 'About content saved successfully' });
  } catch (error) {
    console.error('Error saving about content:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Get about content for specific language (public)
app.get('/api/about/:lang', async (req, res) => {
  try {
    const { lang } = req.params;
    const validLangs = ['th', 'en', 'zh', 'ko', 'ja'];
    
    if (!validLangs.includes(lang)) {
      return res.status(400).json({ error: 'Invalid language code' });
    }
    
    const result = await pool.query(
      'SELECT content FROM about_content WHERE language_code = $1',
      [lang]
    );
    
    if (result.rows.length === 0) {
      res.setHeader('Content-Type', 'application/json; charset=utf-8');
      return res.json({ content: '' });
    }
    
    res.setHeader('Content-Type', 'application/json; charset=utf-8');
    res.json({ content: result.rows[0].content });
  } catch (error) {
    console.error('Error fetching about content:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Auto translate about content (admin)
app.post('/api/admin/about/translate', authenticateToken, async (req, res) => {
  try {
    const { text, target_lang } = req.body;
    
    console.log('📝 Translation request:', { target_lang, textLength: text?.length });
    
    if (!text || !target_lang) {
      console.log('❌ Missing text or target_lang');
      return res.status(400).json({ error: 'Text and target language are required' });
    }
    
    const validLangs = ['en', 'zh', 'ko', 'ja'];
    if (!validLangs.includes(target_lang)) {
      return res.status(400).json({ error: 'Invalid target language. Supported: en, zh, ko, ja' });
    }
    
    // Language mapping for translation
    const langMap = {
      'en': 'en',
      'zh': 'zh-CN',
      'ko': 'ko',
      'ja': 'ja'
    };
    
    // Helper function to translate a single chunk
    async function translateChunk(chunk, targetLang) {
      if (!chunk.trim()) return chunk;
      
      // Skip if chunk is just HTML tags
      if (/^<[^>]+>$/.test(chunk.trim())) return chunk;
      
      const translateUrl = `https://api.mymemory.translated.net/get?q=${encodeURIComponent(chunk)}&langpair=th|${targetLang}`;
      
      try {
        const translateResponse = await fetch(translateUrl);
        const translateData = await translateResponse.json();
        
        if (translateData.responseStatus === 200 && translateData.responseData) {
          let result = translateData.responseData.translatedText;
          // Fix HTML entities
          result = result.replace(/&lt;/g, '<').replace(/&gt;/g, '>');
          return result;
        } else if (translateData.responseStatus === 429) {
          // Rate limit exceeded
          console.log('⚠️ MyMemory API rate limit exceeded');
          throw new Error('RATE_LIMIT');
        }
        return chunk; // Return original if translation fails
      } catch (err) {
        console.error('Chunk translation error:', err);
        return chunk;
      }
    }
    
    console.log('🔄 Calling translation API for', target_lang);
    
    try {
      // Split text into lines and translate each line
      const lines = text.split('\n');
      const translatedLines = [];
      
      for (const line of lines) {
        // If line is too long, split by sentences
        if (line.length > 400) {
          const sentences = line.split(/(?<=[.!?:])\s+/);
          const translatedSentences = [];
          
          for (const sentence of sentences) {
            if (sentence.length > 400) {
              // If still too long, just take first 400 chars
              const translated = await translateChunk(sentence.substring(0, 400), langMap[target_lang]);
              translatedSentences.push(translated + (sentence.length > 400 ? '...' : ''));
            } else {
              const translated = await translateChunk(sentence, langMap[target_lang]);
              translatedSentences.push(translated);
            }
            // Add small delay to avoid rate limiting
            await new Promise(resolve => setTimeout(resolve, 100));
          }
          translatedLines.push(translatedSentences.join(' '));
        } else {
          const translated = await translateChunk(line, langMap[target_lang]);
          translatedLines.push(translated);
          // Add small delay to avoid rate limiting
          await new Promise(resolve => setTimeout(resolve, 100));
        }
      }
      
      const translatedText = translatedLines.join('\n');
      console.log('✅ Translation complete, total lines:', translatedLines.length);
      
      res.json({ 
        success: true, 
        translated_text: translatedText 
      });
    } catch (translateError) {
      console.error('Translation API error:', translateError);
      
      // Check if rate limit error
      if (translateError.message === 'RATE_LIMIT') {
        res.status(429).json({ 
          success: false, 
          translated_text: text,
          message: 'Translation quota exceeded. Please try again tomorrow or translate manually.' 
        });
        return;
      }
      
      // Fallback: return original text
      res.json({ 
        success: false, 
        translated_text: text,
        message: 'Translation service error. Please translate manually.' 
      });
    }
  } catch (error) {
    console.error('Error translating content:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// ========== PUBLIC IMAGE SLOTS API ==========

// Predefined image slots for the website
const IMAGE_SLOTS = [
  { name: 'hero_background', label: 'Hero Background', description: 'รูปพื้นหลังหน้าแรก', category: 'page' },
  { name: 'about_image', label: 'About Section', description: 'รูปส่วน About Us', category: 'page' },
  { name: 'about_gallery_1', label: 'Gallery Slot 1 (About)', description: 'รูป Gallery ที่ 1 ในส่วน About', category: 'gallery' },
  { name: 'about_gallery_2', label: 'Gallery Slot 2 (About)', description: 'รูป Gallery ที่ 2 ในส่วน About', category: 'gallery' },
  { name: 'about_gallery_3', label: 'Gallery Slot 3 (About)', description: 'รูป Gallery ที่ 3 ในส่วน About', category: 'gallery' },
  { name: 'about_gallery_4', label: 'Gallery Slot 4 (About)', description: 'รูป Gallery ที่ 4 ในส่วน About', category: 'gallery' },
  { name: 'about_gallery_5', label: 'Gallery Slot 5 (About)', description: 'รูป Gallery ที่ 5 ในส่วน About', category: 'gallery' },
  { name: 'service_1', label: 'Service 1', description: 'รูปบริการที่ 1', category: 'service' },
  { name: 'service_2', label: 'Service 2', description: 'รูปบริการที่ 2', category: 'service' },
  { name: 'service_3', label: 'Service 3', description: 'รูปบริการที่ 3', category: 'service' },
  { name: 'service_4', label: 'Service 4', description: 'รูปบริการที่ 4', category: 'service' },
  { name: 'service_5', label: 'Service 5', description: 'รูปบริการที่ 5', category: 'service' },
  { name: 'service_6', label: 'Service 6', description: 'รูปบริการที่ 6', category: 'service' },
  { name: 'service_7', label: 'Service 7', description: 'รูปบริการที่ 7', category: 'service' },
  { name: 'service_8', label: 'Service 8', description: 'รูปบริการที่ 8', category: 'service' },
  { name: 'logo', label: 'Logo', description: 'โลโก้เว็บไซต์', category: 'branding' },
  { name: 'favicon', label: 'Favicon', description: 'ไอคอนแท็บเบราว์เซอร์', category: 'branding' },
  { name: 'qr_line', label: 'LINE QR', description: 'QR Code LINE', category: 'qrcode' },
  { name: 'qr_wechat', label: 'WeChat QR', description: 'QR Code WeChat', category: 'qrcode' }
];

// Get all available slots (public)
app.get('/api/image-slots', async (req, res) => {
  try {
    // Get all slots with their assigned images
    const result = await pool.query(
      'SELECT slot_name, file_url, original_filename FROM media_files WHERE slot_name IS NOT NULL'
    );
    
    const assignedSlots = {};
    result.rows.forEach(row => {
      assignedSlots[row.slot_name] = {
        url: row.file_url,
        filename: row.original_filename
      };
    });

    // Merge with predefined slots
    const slots = IMAGE_SLOTS.map(slot => ({
      ...slot,
      assigned: assignedSlots[slot.name] || null
    }));

    res.json({ slots });
  } catch (error) {
    console.error('Error fetching image slots:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Get image by slot name (public - for frontend use)
app.get('/api/image/:slot', async (req, res) => {
  try {
    const { slot } = req.params;
    
    const result = await pool.query(
      'SELECT file_url FROM media_files WHERE slot_name = $1',
      [slot]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({ error: 'Image not found for this slot', slot });
    }

    res.json({ url: result.rows[0].file_url, slot });
  } catch (error) {
    console.error('Error fetching image by slot:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Get predefined slots list (for admin)
app.get('/api/admin/image-slots', authenticateToken, async (req, res) => {
  try {
    // Get all assigned images
    const result = await pool.query(
      'SELECT id, slot_name, file_url, original_filename FROM media_files WHERE slot_name IS NOT NULL'
    );
    
    const assignedSlots = {};
    result.rows.forEach(row => {
      assignedSlots[row.slot_name] = {
        media_id: row.id,
        url: row.file_url,
        filename: row.original_filename
      };
    });

    // Merge with predefined slots
    const slots = IMAGE_SLOTS.map(slot => ({
      ...slot,
      assigned: assignedSlots[slot.name] || null
    }));

    res.json({ slots, predefined: IMAGE_SLOTS });
  } catch (error) {
    console.error('Error fetching admin image slots:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Clear slot assignment
app.delete('/api/admin/image-slots/:slot', authenticateToken, async (req, res) => {
  try {
    const { slot } = req.params;
    
    await pool.query(
      'UPDATE media_files SET slot_name = NULL WHERE slot_name = $1',
      [slot]
    );

    res.json({ success: true, message: `Slot ${slot} cleared` });
  } catch (error) {
    console.error('Error clearing slot:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// ========== SERVICES API ==========

// Get all services (public)
app.get('/api/services', async (req, res) => {
  try {
    const { lang = 'th', active_only = 'true' } = req.query;
    
    let query = 'SELECT * FROM services';
    if (active_only === 'true') {
      query += ' WHERE is_active = true';
    }
    query += ' ORDER BY sort_order ASC, id ASC';
    
    const result = await pool.query(query);
    
    // Map to include localized content
    const services = result.rows.map(service => ({
      id: service.id,
      title: service[`title_${lang}`] || service.title_th,
      title_th: service.title_th,
      description: service[`description_${lang}`] || service.description_th,
      duration: service.duration,
      price: service.price,
      price_display: service.price_display,
      promotion_price: service.promotion_price,
      promotion_text: service.promotion_text,
      is_popular: service.is_popular,
      is_active: service.is_active,
      image_slot: service.image_slot,
      sort_order: service.sort_order
    }));
    
    res.json({ services });
  } catch (error) {
    console.error('Error fetching services:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Get single service (public)
app.get('/api/services/:id', async (req, res) => {
  try {
    const { id } = req.params;
    const result = await pool.query('SELECT * FROM services WHERE id = $1', [id]);
    
    if (result.rows.length === 0) {
      return res.status(404).json({ error: 'Service not found' });
    }
    
    res.json({ service: result.rows[0] });
  } catch (error) {
    console.error('Error fetching service:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Create service (admin)
app.post('/api/admin/services', authenticateToken, async (req, res) => {
  try {
    const {
      title_th, title_en, title_zh, title_ko, title_ja,
      description_th, description_en, description_zh, description_ko, description_ja,
      duration, price, price_display, promotion_price, promotion_text,
      is_popular, is_active, image_slot, sort_order
    } = req.body;
    
    const result = await pool.query(
      `INSERT INTO services (
        title_th, title_en, title_zh, title_ko, title_ja,
        description_th, description_en, description_zh, description_ko, description_ja,
        duration, price, price_display, promotion_price, promotion_text,
        is_popular, is_active, image_slot, sort_order
      ) VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12, $13, $14, $15, $16, $17, $18, $19)
      RETURNING *`,
      [
        title_th, title_en, title_zh, title_ko, title_ja,
        description_th, description_en, description_zh, description_ko, description_ja,
        duration, price, price_display, promotion_price, promotion_text,
        is_popular || false, is_active !== false, image_slot, sort_order || 0
      ]
    );
    
    res.status(201).json({ success: true, service: result.rows[0] });
  } catch (error) {
    console.error('Error creating service:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Update service (admin)
app.put('/api/admin/services/:id', authenticateToken, async (req, res) => {
  try {
    const { id } = req.params;
    const {
      title_th, title_en, title_zh, title_ko, title_ja,
      description_th, description_en, description_zh, description_ko, description_ja,
      duration, price, price_display, promotion_price, promotion_text,
      is_popular, is_active, image_slot, sort_order
    } = req.body;
    
    const result = await pool.query(
      `UPDATE services SET
        title_th = COALESCE($1, title_th),
        title_en = COALESCE($2, title_en),
        title_zh = COALESCE($3, title_zh),
        title_ko = COALESCE($4, title_ko),
        title_ja = COALESCE($5, title_ja),
        description_th = COALESCE($6, description_th),
        description_en = COALESCE($7, description_en),
        description_zh = COALESCE($8, description_zh),
        description_ko = COALESCE($9, description_ko),
        description_ja = COALESCE($10, description_ja),
        duration = COALESCE($11, duration),
        price = COALESCE($12, price),
        price_display = COALESCE($13, price_display),
        promotion_price = $14,
        promotion_text = $15,
        is_popular = COALESCE($16, is_popular),
        is_active = COALESCE($17, is_active),
        image_slot = COALESCE($18, image_slot),
        sort_order = COALESCE($19, sort_order),
        updated_at = NOW()
      WHERE id = $20
      RETURNING *`,
      [
        title_th, title_en, title_zh, title_ko, title_ja,
        description_th, description_en, description_zh, description_ko, description_ja,
        duration, price, price_display, promotion_price, promotion_text,
        is_popular, is_active, image_slot, sort_order, id
      ]
    );
    
    if (result.rows.length === 0) {
      return res.status(404).json({ error: 'Service not found' });
    }
    
    res.json({ success: true, service: result.rows[0] });
  } catch (error) {
    console.error('Error updating service:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Delete service (admin)
app.delete('/api/admin/services/:id', authenticateToken, async (req, res) => {
  try {
    const { id } = req.params;
    
    const result = await pool.query('DELETE FROM services WHERE id = $1 RETURNING id', [id]);
    
    if (result.rows.length === 0) {
      return res.status(404).json({ error: 'Service not found' });
    }
    
    res.json({ success: true, message: 'Service deleted' });
  } catch (error) {
    console.error('Error deleting service:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Reorder services (admin)
app.put('/api/admin/services/reorder', authenticateToken, async (req, res) => {
  try {
    const { orders } = req.body; // Array of { id, sort_order }
    
    for (const item of orders) {
      await pool.query(
        'UPDATE services SET sort_order = $1, updated_at = NOW() WHERE id = $2',
        [item.sort_order, item.id]
      );
    }
    
    res.json({ success: true, message: 'Services reordered' });
  } catch (error) {
    console.error('Error reordering services:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Start server
app.listen(PORT, '0.0.0.0', () => {
  console.log(`🚀 Server is running on port ${PORT}`);
});

