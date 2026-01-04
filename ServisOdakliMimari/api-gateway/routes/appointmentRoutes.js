const express = require('express');
const router = express.Router();
const axios = require('axios');

const APPOINTMENT_SERVICE_URL = process.env.APPOINTMENT_SERVICE_URL;

// Get all appointments
router.get('/', async (req, res, next) => {
    try {
        const response = await axios.get(`${APPOINTMENT_SERVICE_URL}/appointments`, {
            params: req.query
        });
        res.json(response.data);
    } catch (error) {
        next(error);
    }
});

// Get appointment by ID
router.get('/:id', async (req, res, next) => {
    try {
        const { id } = req.params;
        const response = await axios.get(`${APPOINTMENT_SERVICE_URL}/appointments/${id}`);
        res.json(response.data);
    } catch (error) {
        if (error.response && error.response.status === 404) {
            res.status(404).json({ error: 'Appointment not found' });
        } else {
            next(error);
        }
    }
});

// Create appointment
router.post('/', async (req, res, next) => {
    try {
        const response = await axios.post(`${APPOINTMENT_SERVICE_URL}/appointments`, req.body);
        res.status(201).json(response.data);
    } catch (error) {
        next(error);
    }
});

// Update appointment
router.put('/:id', async (req, res, next) => {
    try {
        const { id } = req.params;
        const response = await axios.put(`${APPOINTMENT_SERVICE_URL}/appointments/${id}`, req.body);
        res.json(response.data);
    } catch (error) {
        next(error);
    }
});

// Update appointment status
router.patch('/:id/status', async (req, res, next) => {
    try {
        const { id } = req.params;
        const response = await axios.patch(`${APPOINTMENT_SERVICE_URL}/appointments/${id}/status`, req.body);
        res.json(response.data);
    } catch (error) {
        next(error);
    }
});

// Delete appointment
router.delete('/:id', async (req, res, next) => {
    try {
        const { id } = req.params;
        await axios.delete(`${APPOINTMENT_SERVICE_URL}/appointments/${id}`);
        res.json({ message: 'Appointment deleted successfully' });
    } catch (error) {
        next(error);
    }
});

// Get user appointments
router.get('/user/:userId', async (req, res, next) => {
    try {
        const { userId } = req.params;
        const response = await axios.get(`${APPOINTMENT_SERVICE_URL}/appointments/user/${userId}`);
        res.json(response.data);
    } catch (error) {
        next(error);
    }
});

// Get property appointments
router.get('/property/:propertyId', async (req, res, next) => {
    try {
        const { propertyId } = req.params;
        const response = await axios.get(`${APPOINTMENT_SERVICE_URL}/appointments/property/${propertyId}`);
        res.json(response.data);
    } catch (error) {
        next(error);
    }
});

module.exports = router;
