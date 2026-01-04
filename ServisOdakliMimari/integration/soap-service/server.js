const express = require('express');
const bodyParser = require('body-parser');
const soap = require('soap');
const fs = require('fs');
const path = require('path');
const axios = require('axios');
require('dotenv').config();

const app = express();
const PORT = process.env.PORT || 8001;
const PROPERTY_SERVICE_URL = process.env.PROPERTY_SERVICE_URL || 'http://localhost:3001';

app.use(bodyParser.raw({ type: () => true, limit: '5mb' }));
app.use(bodyParser.urlencoded({ extended: false }));

// WSDL dosyasını oku
const wsdlPath = path.join(__dirname, 'property.wsdl');
const wsdlContent = fs.readFileSync(wsdlPath, 'utf8');

// SOAP Service Implementation
const propertyService = {
    PropertyService: {
        PropertyPort: {
            // Get Property by ID
            GetProperty: async function(args, callback) {
                try {
                    console.log('SOAP GetProperty called with:', args);
                    const propertyId = args.property_id;
                    
                    const response = await axios.get(`${PROPERTY_SERVICE_URL}/properties/${propertyId}`);
                    const property = response.data;
                    
                    callback(null, { property });
                } catch (error) {
                    console.error('SOAP GetProperty error:', error.message);
                    callback({
                        Fault: {
                            faultcode: 'Server',
                            faultstring: error.response?.data?.error || error.message
                        }
                    });
                }
            },

            // Create Property
            CreateProperty: async function(args, callback) {
                try {
                    console.log('SOAP CreateProperty called with:', args);
                    
                    const propertyData = {
                        title: args.title,
                        description: args.description,
                        category_id: args.category_id,
                        city_id: args.city_id,
                        district_id: args.district_id,
                        address: args.address,
                        price: args.price,
                        area_sqm: args.area_sqm,
                        room_count: args.room_count,
                        owner_id: args.owner_id,
                        status: 'Active'
                    };
                    
                    const response = await axios.post(`${PROPERTY_SERVICE_URL}/properties`, propertyData);
                    const property = response.data;
                    
                    callback(null, { property });
                } catch (error) {
                    console.error('SOAP CreateProperty error:', error.message);
                    callback({
                        Fault: {
                            faultcode: 'Server',
                            faultstring: error.response?.data?.error || error.message
                        }
                    });
                }
            },

            // Update Property
            UpdateProperty: async function(args, callback) {
                try {
                    console.log('SOAP UpdateProperty called with:', args);
                    const propertyId = args.property_id;
                    
                    const updateData = {};
                    if (args.title) updateData.title = args.title;
                    if (args.description) updateData.description = args.description;
                    if (args.price) updateData.price = args.price;
                    if (args.status) updateData.status = args.status;
                    
                    const response = await axios.put(`${PROPERTY_SERVICE_URL}/properties/${propertyId}`, updateData);
                    const property = response.data;
                    
                    callback(null, { property });
                } catch (error) {
                    console.error('SOAP UpdateProperty error:', error.message);
                    callback({
                        Fault: {
                            faultcode: 'Server',
                            faultstring: error.response?.data?.error || error.message
                        }
                    });
                }
            },

            // Get All Properties
            GetAllProperties: async function(args, callback) {
                try {
                    console.log('SOAP GetAllProperties called');
                    
                    const response = await axios.get(`${PROPERTY_SERVICE_URL}/properties`, {
                        params: { limit: 50 }
                    });
                    
                    const properties = response.data.data || [];
                    
                    callback(null, { properties });
                } catch (error) {
                    console.error('SOAP GetAllProperties error:', error.message);
                    callback({
                        Fault: {
                            faultcode: 'Server',
                            faultstring: error.response?.data?.error || error.message
                        }
                    });
                }
            }
        }
    }
};

// Health check
app.get('/health', (req, res) => {
    res.json({ 
        status: 'OK', 
        service: 'SOAP Service',
        timestamp: new Date().toISOString()
    });
});

// Root endpoint
app.get('/', (req, res) => {
    res.send(`
        <html>
            <head><title>SOAP Property Service</title></head>
            <body>
                <h1>🧼 SOAP Property Service</h1>
                <p>Service is running!</p>
                <p><strong>WSDL Location:</strong> <a href="/soap/property?wsdl">http://localhost:${PORT}/soap/property?wsdl</a></p>
                <h2>Available Operations:</h2>
                <ul>
                    <li>GetProperty - Get property by ID</li>
                    <li>CreateProperty - Create new property</li>
                    <li>UpdateProperty - Update existing property</li>
                    <li>GetAllProperties - Get all properties</li>
                </ul>
                <h2>Test with SOAP Client:</h2>
                <pre>
const soap = require('soap');
const url = 'http://localhost:${PORT}/soap/property?wsdl';

soap.createClient(url, (err, client) => {
    if (err) console.error(err);
    
    // Get property by ID
    client.GetProperty({ property_id: 1 }, (err, result) => {
        console.log(result);
    });
});
                </pre>
            </body>
        </html>
    `);
});

// Start SOAP service
app.listen(PORT, () => {
    console.log(`🧼 SOAP Service running on port ${PORT}`);
    console.log(`📍 WSDL available at: http://localhost:${PORT}/soap/property?wsdl`);
    
    // Create SOAP server
    soap.listen(app, '/soap/property', propertyService, wsdlContent, () => {
        console.log('✅ SOAP server initialized successfully');
    });
});

module.exports = app;
