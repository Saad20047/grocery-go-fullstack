import express from 'express';
import cors from 'cors';
import dotenv from 'dotenv';
import userRoutes from './routes/userRoutes.js';
import productRoutes from './routes/productRoutes.js';
import orderRoutes from './routes/orderRoutes.js';
import pool from './config/db.js'; // Added database import

dotenv.config();

const app = express();

// MIDDLEWARES
app.use(cors());
app.use(express.json());

// API LOGGER MIDDLEWARE
// This logs the HTTP method and exact endpoint for every incoming request
app.use((req, res, next) => {
    console.log(`[${new Date().toLocaleTimeString()}] 🌐 ${req.method} ${req.originalUrl}`);
    next();
});

// API MOUNT POINT LINKING
app.use('/api/users', userRoutes);
app.use('/api/products', productRoutes);
app.use('/api/orders', orderRoutes);

// BASE PROBE ROUTE
app.get('/', (req, res) => {
    res.status(200).send('Grocery Go REST Framework Online.');
});

const PORT = process.env.PORT || 5000;

// TEST DATABASE CONNECTION AND START SERVER
pool.getConnection()
    .then((connection) => {
        console.log('✅ MySQL Database Connected Successfully!');
        connection.release(); // Release connection back to the pool
        
        // Only start listening for requests if the database is confirmed connected
        app.listen(PORT, () => {
            console.log(`🚀 Server executing securely on production port ${PORT}`);
            console.log('----------------------------------------------------');
            console.log('Waiting for API calls...');
        });
    })
    .catch((error) => {
        console.error('❌ MySQL Database Connection Failed:', error.message);
        process.exit(1); // Stop the server from running if DB is offline
    });