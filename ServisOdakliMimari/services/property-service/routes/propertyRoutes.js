const express = require('express');
const router = express.Router();
const Property = require('../models/Property');
const sequelize = require('../config/database');
const { Op } = require('sequelize');
const axios = require('axios');

// Get all properties
router.get('/', async (req, res, next) => {
    try {
        const { 
            status, 
            city_id, 
            district_id, 
            category_id, 
            min_price, 
            max_price,
            page = 1, 
            limit = 20 
        } = req.query;

        const where = {};
        
        if (status) where.status = status;
        if (city_id) where.city_id = city_id;
        if (district_id) where.district_id = district_id;
        if (category_id) where.category_id = category_id;
        
        if (min_price || max_price) {
            where.price = {};
            if (min_price) where.price[Op.gte] = min_price;
            if (max_price) where.price[Op.lte] = max_price;
        }

        const offset = (page - 1) * limit;

        const { count, rows } = await Property.findAndCountAll({
            where,
            limit: parseInt(limit),
            offset: parseInt(offset),
            order: [['created_at', 'DESC']]
        });

        res.json({
            total: count,
            page: parseInt(page),
            limit: parseInt(limit),
            totalPages: Math.ceil(count / limit),
            data: rows
        });
    } catch (error) {
        next(error);
    }
});

// Get property by ID
router.get('/:id', async (req, res, next) => {
    try {
        const { id } = req.params;
        const property = await Property.findByPk(id);

        if (!property) {
            return res.status(404).json({ error: 'Property not found' });
        }

        // Increment view count
        await property.increment('view_count');

        res.json(property);
    } catch (error) {
        next(error);
    }
});

// Create property
router.post('/', async (req, res, next) => {
    try {
        const property = await Property.create(req.body);
        res.status(201).json(property);
    } catch (error) {
        next(error);
    }
});

// Update property
router.put('/:id', async (req, res, next) => {
    try {
        const { id } = req.params;
        const property = await Property.findByPk(id);

        if (!property) {
            return res.status(404).json({ error: 'Property not found' });
        }

        await property.update(req.body);
        res.json(property);
    } catch (error) {
        next(error);
    }
});

// Delete property
router.delete('/:id', async (req, res, next) => {
    try {
        const { id } = req.params;
        const property = await Property.findByPk(id);

        if (!property) {
            return res.status(404).json({ error: 'Property not found' });
        }

        await property.destroy();
        res.json({ message: 'Property deleted successfully' });
    } catch (error) {
        next(error);
    }
});

// Search properties
router.get('/search', async (req, res, next) => {
    try {
        const { q } = req.query;
        
        const properties = await Property.findAll({
            where: {
                [Op.or]: [
                    { title: { [Op.iLike]: `%${q}%` } },
                    { description: { [Op.iLike]: `%${q}%` } },
                    { address: { [Op.iLike]: `%${q}%` } }
                ]
            },
            limit: 20
        });

        res.json(properties);
    } catch (error) {
        next(error);
    }
});

// Get statistics using views
router.get('/statistics/summary', async (req, res, next) => {
    try {
        // Use database views for statistics
        const [cityStats] = await sequelize.query('SELECT * FROM vw_property_statistics_by_city LIMIT 10');
        const [categoryStats] = await sequelize.query('SELECT * FROM vw_property_statistics_by_category');
        const [popularProperties] = await sequelize.query('SELECT * FROM vw_most_popular_properties LIMIT 10');

        res.json({
            cityStats,
            categoryStats,
            popularProperties
        });
    } catch (error) {
        next(error);
    }
});

// Get weather for property location (External API)
router.get('/:id/weather', async (req, res, next) => {
    try {
        const { id } = req.params;
        const property = await Property.findByPk(id);

        if (!property) {
            return res.status(404).json({ error: 'Property not found' });
        }

        // Get city name from database
        const [cityResult] = await sequelize.query(
            'SELECT city_name FROM cities WHERE city_id = :city_id',
            {
                replacements: { city_id: property.city_id },
                type: sequelize.QueryTypes.SELECT
            }
        );

        if (!cityResult) {
            return res.status(404).json({ error: 'City not found' });
        }

        // Call OpenWeatherMap API
        const weatherApiKey = process.env.WEATHER_API_KEY;
        if (!weatherApiKey) {
            return res.json({ 
                message: 'Weather API key not configured',
                city: cityResult.city_name 
            });
        }

        const weatherUrl = `${process.env.WEATHER_API_URL}?q=${cityResult.city_name},TR&appid=${weatherApiKey}&units=metric&lang=tr`;
        const weatherResponse = await axios.get(weatherUrl);

        res.json({
            property_id: property.property_id,
            city: cityResult.city_name,
            weather: weatherResponse.data
        });
    } catch (error) {
        if (error.response && error.response.status === 401) {
            return res.json({ error: 'Invalid weather API key' });
        }
        next(error);
    }
});

module.exports = router;
