const express = require('express');
const router = express.Router();
const axios = require('axios');
const { cacheMiddleware, setCacheData } = require('../middleware/cacheMiddleware');

const PROPERTY_SERVICE_URL = process.env.PROPERTY_SERVICE_URL;

// Get all properties
router.get('/', cacheMiddleware('properties_all', 300), async (req, res, next) => {
    try {
        const response = await axios.get(`${PROPERTY_SERVICE_URL}/properties`, {
            params: req.query
        });
        
        // Set cache
        await setCacheData('properties_all', response.data, 300);
        
        res.json(response.data);
    } catch (error) {
        next(error);
    }
});

// Get property by ID
router.get('/:id', cacheMiddleware('property', 300), async (req, res, next) => {
    try {
        const { id } = req.params;
        const response = await axios.get(`${PROPERTY_SERVICE_URL}/properties/${id}`);
        
        // Set cache
        await setCacheData(`property_${id}`, response.data, 300);
        
        res.json(response.data);
    } catch (error) {
        if (error.response && error.response.status === 404) {
            res.status(404).json({ error: 'Property not found' });
        } else {
            next(error);
        }
    }
});

// Search properties
router.get('/search', async (req, res, next) => {
    try {
        const response = await axios.get(`${PROPERTY_SERVICE_URL}/properties/search`, {
            params: req.query
        });
        res.json(response.data);
    } catch (error) {
        next(error);
    }
});

// Create property
router.post('/', async (req, res, next) => {
    try {
        const response = await axios.post(`${PROPERTY_SERVICE_URL}/properties`, req.body);
        res.status(201).json(response.data);
    } catch (error) {
        next(error);
    }
});

// Update property
router.put('/:id', async (req, res, next) => {
    try {
        const { id } = req.params;
        const response = await axios.put(`${PROPERTY_SERVICE_URL}/properties/${id}`, req.body);
        res.json(response.data);
    } catch (error) {
        next(error);
    }
});

// Delete property
router.delete('/:id', async (req, res, next) => {
    try {
        const { id } = req.params;
        await axios.delete(`${PROPERTY_SERVICE_URL}/properties/${id}`);
        res.json({ message: 'Property deleted successfully' });
    } catch (error) {
        next(error);
    }
});

// Get property statistics
router.get('/statistics/summary', async (req, res, next) => {
    try {
        const response = await axios.get(`${PROPERTY_SERVICE_URL}/properties/statistics/summary`);
        res.json(response.data);
    } catch (error) {
        next(error);
    }
});

module.exports = router;
