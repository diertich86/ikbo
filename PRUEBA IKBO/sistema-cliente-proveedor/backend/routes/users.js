const express = require('express');
const pool = require('../config/database');
const { authorizeRole } = require('../middleware/auth');
const router = express.Router();

// Obtener perfil del usuario actual
router.get('/profile', async (req, res) => {
  try {
    const userResult = await pool.query(
      `SELECT id, email, role, first_name, last_name, company_name, phone, address, created_at
       FROM users WHERE id = $1`,
      [req.user.id]
    );

    res.json({ user: userResult.rows[0] });
  } catch (error) {
    console.error('Error obteniendo perfil:', error);
    res.status(500).json({ error: 'Error interno del servidor' });
  }
});

// Actualizar perfil
router.put('/profile', async (req, res) => {
  try {
    const { firstName, lastName, companyName, phone, address } = req.body;

    const updatedUser = await pool.query(
      `UPDATE users 
       SET first_name = $1, last_name = $2, company_name = $3, phone = $4, address = $5
       WHERE id = $6
       RETURNING id, email, role, first_name, last_name, company_name, phone, address`,
      [firstName, lastName, companyName, phone, address, req.user.id]
    );

    res.json({
      message: 'Perfil actualizado exitosamente',
      user: updatedUser.rows[0]
    });
  } catch (error) {
    console.error('Error actualizando perfil:', error);
    res.status(500).json({ error: 'Error interno del servidor' });
  }
});

module.exports = router;