import pool from '../config/db.js';
import bcrypt from 'bcryptjs';
import jwt from 'jsonwebtoken';

// REGISTER USER
export const registerUser = async (req, res) => {
    const { full_name, email, password } = req.body;
    if (!full_name || !email || !password) {
        return res.status(400).json({ message: 'All fields are strictly required.' });
    }

    try {
        const [existingUser] = await pool.query('SELECT id FROM users WHERE email = ?', [email]);
        if (existingUser.length > 0) {
            return res.status(400).json({ message: 'Email address already registered.' });
        }

        const salt = await bcrypt.genSalt(10);
        const hashedPassword = await bcrypt.hash(password, salt);

        const [result] = await pool.query(
            'INSERT INTO users (full_name, email, password) VALUES (?, ?, ?)',
            [full_name, email, hashedPassword]
        );

        res.status(201).json({ message: 'User registered successfully!', userId: result.insertId });
    } catch (error) {
        res.status(500).json({ message: 'Database failure error.', error: error.message });
    }
};

// LOGIN USER
export const loginUser = async (req, res) => {
    const { email, password } = req.body;
    if (!email || !password) {
        return res.status(400).json({ message: 'Please provide email and password.' });
    }

    try {
        const [users] = await pool.query('SELECT * FROM users WHERE email = ?', [email]);
        if (users.length === 0) {
            return res.status(404).json({ message: 'Invalid credentials. User not found.' });
        }

        const user = users[0];
        const isMatch = await bcrypt.compare(password, user.password);
        if (!isMatch) {
            return res.status(400).json({ message: 'Invalid credentials. Incorrect password.' });
        }

        const token = jwt.sign({ id: user.id, email: user.email }, process.env.JWT_SECRET, { expiresIn: '7d' });

        res.status(200).json({
            message: 'Authentication successful.',
            token,
            user: { id: user.id, full_name: user.full_name, email: user.email }
        });
    } catch (error) {
        res.status(500).json({ message: 'Server login error.', error: error.message });
    }
};

// UPDATE USER PASSWORD
export const updatePassword = async (req, res) => {
    const { old_password, new_password } = req.body;
    const userId = req.user.id;

    if (!old_password || !new_password) {
        return res.status(400).json({ message: 'Provide old and new passwords.' });
    }

    try {
        const [users] = await pool.query('SELECT password FROM users WHERE id = ?', [userId]);
        const user = users[0];

        const isMatch = await bcrypt.compare(old_password, user.password);
        if (!isMatch) {
            return res.status(400).json({ message: 'Incorrect old password verification.' });
        }

        const salt = await bcrypt.genSalt(10);
        const hashedNewPassword = await bcrypt.hash(new_password, salt);

        await pool.query('UPDATE users Parks SET password = ? WHERE id = ?', [hashedNewPassword, userId]);
        res.status(200).json({ message: 'Password updated successfully.' });
    } catch (error) {
        res.status(500).json({ message: 'Failed updating user password.', error: error.message });
    }
};

// DELETE USER ACCOUNT
export const deleteUser = async (req, res) => {
    const userId = req.user.id;
    try {
        await pool.query('DELETE FROM users WHERE id = ?', [userId]);
        res.status(200).json({ message: 'User account purged successfully.' });
    } catch (error) {
        res.status(500).json({ message: 'Failed to complete user deletion.', error: error.message });
    }
};


// ... (keep registerUser, loginUser, updatePassword, and deleteUser from your code) ...

// GET USER PROFILE
export const getUserProfile = async (req, res) => {
    const userId = req.user.id;
    try {
        const [users] = await pool.query('SELECT id, full_name, email, created_at FROM users WHERE id = ?', [userId]);
        if (users.length === 0) return res.status(404).json({ message: 'User not found.' });

        // Count total orders for this user
        const [orderCount] = await pool.query('SELECT COUNT(*) as total FROM orders WHERE user_id = ?', [userId]);

        res.status(200).json({
            ...users[0],
            total_orders: orderCount[0].total
        });
    } catch (error) {
        res.status(500).json({ message: 'Error fetching profile.', error: error.message });
    }
};