const express = require('express');
const cors = require('cors');
require('dotenv').config();

const app = express();
const PORT = process.env.PORT || 3001;

// Middleware
app.use(cors());
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// Import database
const sequelize = require('./config/database');
const propertyRoutes = require('./routes/propertyRoutes');

// Routes
app.get('/health', (req, res) => {
    res.json({ 
        status: 'OK', 
        service: 'Property Service',
        timestamp: new Date().toISOString()
    });
});

app.use('/properties', propertyRoutes);

// Error handler
app.use((err, req, res, next) => {
    console.error('Error:', err);
    res.status(err.status || 500).json({
        error: err.message || 'Internal Server Error'
    });
});

// Start server
app.listen(PORT, async () => {
    console.log(`🏠 Property Service running on port ${PORT}`);
    console.log(`📍 Environment: ${process.env.NODE_ENV}`);
    
    // Sync database (in development only)
    if (process.env.NODE_ENV === 'development') {
        try {
            await sequelize.sync({ alter: false });
            console.log('✅ Database synced');
        } catch (error) {
            console.error('❌ Database sync failed:', error);
        }
    }
});

module.exports = app;
