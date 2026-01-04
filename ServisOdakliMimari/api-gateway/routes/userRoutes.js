const express = require('express');
const router = express.Router();
const axios = require('axios');

const USER_SERVICE_URL = process.env.USER_SERVICE_URL;

// Get all users
router.get('/', async (req, res, next) => {
    try {
        const response = await axios.get(`${USER_SERVICE_URL}/users`);
        res.json(response.data);
    } catch (error) {
        next(error);
    }
});

// Get user by ID
router.get('/:id', async (req, res, next) => {
    try {
        const { id } = req.params;
        const response = await axios.get(`${USER_SERVICE_URL}/users/${id}`);
        res.json(response.data);
    } catch (error) {
        if (error.response && error.response.status === 404) {
            res.status(404).json({ error: 'User not found' });
        } else {
            next(error);
        }
    }
});

// Register user
router.post('/register', async (req, res, next) => {
    try {
        const response = await axios.post(`${USER_SERVICE_URL}/users/register`, req.body);
        res.status(201).json(response.data);
    } catch (error) {
        next(error);
    }
});

// Login user
router.post('/login', async (req, res, next) => {
    try {
        const response = await axios.post(`${USER_SERVICE_URL}/users/login`, req.body);
        res.json(response.data);
    } catch (error) {
        if (error.response && error.response.status === 401) {
            res.status(401).json({ error: 'Invalid credentials' });
        } else {
            next(error);
        }
    }
});

// Update user
router.put('/:id', async (req, res, next) => {
    try {
        const { id } = req.params;
        const response = await axios.put(`${USER_SERVICE_URL}/users/${id}`, req.body);
        res.json(response.data);
    } catch (error) {
        next(error);
    }
});

// Delete user
router.delete('/:id', async (req, res, next) => {
    try {
        const { id } = req.params;
        await axios.delete(`${USER_SERVICE_URL}/users/${id}`);
        res.json({ message: 'User deleted successfully' });
    } catch (error) {
        next(error);
    }
});

// Get user favorites
router.get('/:id/favorites', async (req, res, next) => {
    try {
        const { id } = req.params;
        const response = await axios.get(`${USER_SERVICE_URL}/users/${id}/favorites`);
        res.json(response.data);
    } catch (error) {
        next(error);
    }
});

// Add favorite
router.post('/:id/favorites', async (req, res, next) => {
    try {
        const { id } = req.params;
        const response = await axios.post(`${USER_SERVICE_URL}/users/${id}/favorites`, req.body);
        res.status(201).json(response.data);
    } catch (error) {
        next(error);
    }
});

module.exports = router;
