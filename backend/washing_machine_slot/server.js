const express = require('express');
const cors = require('cors');
const db = require('./database');
require('dotenv').config();

const app = express();
const PORT = process.env.PORT || 3000;

app.use(cors());
app.use(express.json());

// Get slots by floor and machine type
app.get('/api/slots', async (req, res) => {
  const { floor, machineType } = req.query;
  try {
    let query = 'SELECT * FROM slots';
    let params = [];
    
    if (floor && machineType) {
      query += ' WHERE floor = ? AND machine_type = ?';
      params = [floor, machineType];
    }
    
    query += ' ORDER BY date, time';
    const [rows] = await db.execute(query, params);
    res.json(rows);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Book a slot
app.post('/api/slots/book', async (req, res) => {
  const { date, time, floor, machineType, userName, phone } = req.body;
  try {
    // Check if user already has a booking on this date
    const [existing] = await db.execute(
      'SELECT * FROM slots WHERE date = ? AND user_name = ? AND is_booked = TRUE',
      [date, userName]
    );

    if (existing.length > 0) {
      return res.status(400).json({ error: 'You already have a booking on this date' });
    }

    const [result] = await db.execute(
      'UPDATE slots SET is_booked = TRUE, user_name = ?, phone = ? WHERE date = ? AND time = ? AND floor = ? AND machine_type = ? AND is_booked = FALSE',
      [userName, phone, date, time, floor, machineType]
    );

    if (result.affectedRows === 0) {
      return res.status(400).json({ error: 'Slot is already booked or does not exist' });
    }

    res.json({ message: 'Slot booked successfully' });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Cancel booking
app.delete('/api/slots/cancel', async (req, res) => {
  const { date, time, floor, machineType } = req.body;
  try {
    await db.execute(
      'UPDATE slots SET is_booked = FALSE, user_name = NULL, phone = NULL WHERE date = ? AND time = ? AND floor = ? AND machine_type = ?',
      [date, time, floor, machineType]
    );
    res.json({ message: 'Booking cancelled successfully' });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.listen(PORT, () => {
  console.log(`Server running on port ${PORT}`);
});