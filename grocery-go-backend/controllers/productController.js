import pool from '../config/db.js';

export const getAllProducts = async (req, res) => {
    try {
        const [products] = await pool.query(`
            SELECT p.*, u.full_name as seller_name 
            FROM products p 
            LEFT JOIN users u ON p.seller_id = u.id
            ORDER BY p.created_at DESC
        `);
        res.status(200).json(products);
    } catch (error) {
        res.status(500).json({ message: 'Error pulling items from stock.', error: error.message });
    }
};

export const createProduct = async (req, res) => {
    const { name, price, img, cat } = req.body;
    const seller_id = req.user.id; // From JWT Auth Token
    try {
        const [result] = await pool.query(
            'INSERT INTO products (name, price, img, cat, seller_id) VALUES (?, ?, ?, ?, ?)',
            [name, price, img, cat, seller_id]
        );
        res.status(201).json({ message: 'Product appended successfully.', productId: result.insertId });
    } catch (error) {
        res.status(500).json({ message: 'Failed constructing product.', error: error.message });
    }
};

export const updateProduct = async (req, res) => {
    const { id } = req.params;
    const { name, price, img, cat } = req.body;
    const seller_id = req.user.id; 
    try {
        const [result] = await pool.query(
            'UPDATE products SET name = ?, price = ?, img = ?, cat = ? WHERE id = ? AND seller_id = ?',
            [name, price, img, cat, id, seller_id]
        );
        if (result.affectedRows === 0) {
            return res.status(403).json({ message: 'Unauthorized or product not found.' });
        }
        res.status(200).json({ message: 'Product updated successfully.' });
    } catch (error) {
        res.status(500).json({ message: 'Error altering listing details.', error: error.message });
    }
};

export const deleteProduct = async (req, res) => {
    const { id } = req.params;
    const seller_id = req.user.id;
    try {
        const [result] = await pool.query('DELETE FROM products WHERE id = ? AND seller_id = ?', [id, seller_id]);
        if (result.affectedRows === 0) {
            return res.status(403).json({ message: 'Unauthorized or product not found.' });
        }
        res.status(200).json({ message: 'Product dropped from inventory.' });
    } catch (error) {
        res.status(500).json({ message: 'Error eliminating listing context.', error: error.message });
    }
};