const express = require('express');
const router = express.Router();
const pool = require('../config/database');
const { authenticateToken } = require('../middleware/auth');

// Get all translations for a specific language
router.get('/:lang', async (req, res) => {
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
router.get('/', async (req, res) => {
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
router.put('/:lang/:key', authenticateToken, async (req, res) => {
  try {
    const { lang, key } = req.params;
    const { translation_value } = req.body;

    if (!translation_value) {
      return res.status(400).json({ error: 'translation_value is required' });
    }

    // Check if translation exists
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

module.exports = router;
