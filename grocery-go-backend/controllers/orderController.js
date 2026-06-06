import pool from '../config/db.js';

export const placeOrder = async (req, res) => {
    const userId = req.user.id;
    const { cartItems, total_amount } = req.body; 

    if (!cartItems || cartItems.length === 0) {
        return res.status(400).json({ message: 'Transaction payload empty.' });
    }

    const connection = await pool.getConnection();
    try {
        await connection.beginTransaction();

        const [orderResult] = await connection.query(
            'INSERT INTO orders (user_id, total_amount) VALUES (?, ?)',
            [userId, total_amount]
        );
        const orderId = orderResult.insertId;

        for (let item of cartItems) {
            await connection.query(
                'INSERT INTO order_items (order_id, product_id, quantity, price) VALUES (?, ?, ?, ?)',
                [orderId, item.id, item.qty, item.price]
            );
        }

        await connection.commit();
        res.status(201).json({ message: 'Order finalized securely.', orderId });
    } catch (error) {
        await connection.rollback();
        res.status(500).json({ message: 'Failed transactional checkout.', error: error.message });
    } finally {
        connection.release();
    }
};

// GET MY ORDERS
export const getMyOrders = async (req, res) => {
    const userId = req.user.id;
    try {
        const [orders] = await pool.query('SELECT * FROM orders WHERE user_id = ? ORDER BY order_date DESC', [userId]);
        res.status(200).json(orders);
    } catch (error) {
        res.status(500).json({ message: 'Failed fetching orders.', error: error.message });
    }
};