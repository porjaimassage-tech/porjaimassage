const express = require('express');
const router = express.Router();
const pool = require('../config/database');
const { authenticateToken } = require('../middleware/auth');

// Create a new booking (public)
router.post('/', async (req, res) => {
  try {
    const { full_name, phone_number, service_type, booking_date, booking_time, notes } = req.body;

    // Validation
    if (!full_name || !phone_number || !service_type || !booking_date || !booking_time) {
      return res.status(400).json({
        error: 'Missing required fields',
        message: 'Please fill in all required fields'
      });
    }

    // Validate date - ensure it's not in the past
    const bookingDateTime = new Date(`${booking_date}T${booking_time}`);
    const now = new Date();

    if (bookingDateTime < now) {
      return res.status(400).json({
        error: 'Invalid date',
        message: 'Booking date and time cannot be in the past'
      });
    }

    // Check for duplicate bookings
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
      `INSERT INTO bookings (full_name, phone_number, service_type, booking_date, booking_time, notes, status)
       VALUES ($1, $2, $3, $4, $5, $6, 'pending')
       RETURNING *`,
      [full_name, phone_number, service_type, booking_date, booking_time, notes || null]
    );

    res.status(201).json({
      success: true,
      message: 'Booking created successfully',
      booking: result.rows[0]
    });
  } catch (error) {
    console.error('Error creating booking:', error);
    res.status(500).json({
      error: 'Internal server error',
      message: 'Failed to create booking. Please try again later.'
    });
  }
});

// Get all bookings (public - can filter by status/date)
router.get('/', async (req, res) => {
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
router.get('/:id', async (req, res) => {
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

// Update booking status (old endpoint for compatibility)
router.patch('/:id/status', async (req, res) => {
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

module.exports = router;
