// Simple JWT implementation (for development only)
// TODO: Replace with proper jsonwebtoken library for production
const jwt = {
  sign: (payload, secret, options) => {
    // Simple base64 encoding (NOT SECURE - for development only)
    const header = Buffer.from(JSON.stringify({ alg: 'HS256', typ: 'JWT' })).toString('base64');
    const payloadEncoded = Buffer.from(JSON.stringify(payload)).toString('base64');
    const signature = Buffer.from(secret).toString('base64');
    return `${header}.${payloadEncoded}.${signature}`;
  },
  verify: (token, secret, callback) => {
    try {
      const parts = token.split('.');
      if (parts.length !== 3) {
        return callback(new Error('Invalid token'));
      }
      const payload = JSON.parse(Buffer.from(parts[1], 'base64').toString());
      callback(null, payload);
    } catch (error) {
      callback(error);
    }
  }
};

const JWT_SECRET = process.env.JWT_SECRET || 'thaimassage_secret_key_change_in_production';

// Authentication middleware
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

module.exports = {
  jwt,
  JWT_SECRET,
  authenticateToken
};
