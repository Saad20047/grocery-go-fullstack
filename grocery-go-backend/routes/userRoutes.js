import express from 'express';
import { registerUser, loginUser, updatePassword, deleteUser, getUserProfile } from '../controllers/userController.js';
import { verifyToken } from '../middleware/auth.js';

const router = express.Router();

router.post('/signup', registerUser);
router.post('/login', loginUser);
router.put('/change-password', verifyToken, updatePassword);
router.delete('/purge-profile', verifyToken, deleteUser);
router.get('/profile', verifyToken, getUserProfile); // New Route

export default router;