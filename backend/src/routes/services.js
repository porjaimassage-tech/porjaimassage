const express = require('express');
const router = express.Router();
const pool = require('../config/database');
const { authenticateToken } = require('../middleware/auth');

// Get all services (public)
router.get('/', async (req, res) => {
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
router.get('/:id', async (req, res) => {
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
router.post('/', authenticateToken, async (req, res) => {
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
router.put('/:id', authenticateToken, async (req, res) => {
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
router.delete('/:id', authenticateToken, async (req, res) => {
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

module.exports = router;
