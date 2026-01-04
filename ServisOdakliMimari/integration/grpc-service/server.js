const grpc = require('@grpc/grpc-js');
const protoLoader = require('@grpc/proto-loader');
const path = require('path');
require('dotenv').config();

const pool = require('./config/database');

const PORT = process.env.PORT || 50051;

// Load proto file
const PROTO_PATH = path.join(__dirname, 'proto', 'property.proto');
const packageDefinition = protoLoader.loadSync(PROTO_PATH, {
    keepCase: true,
    longs: String,
    enums: String,
    defaults: true,
    oneofs: true
});

const protoDescriptor = grpc.loadPackageDefinition(packageDefinition);
const propertyProto = protoDescriptor.property;

// ========================================
// PROPERTY SERVICE IMPLEMENTATION
// ========================================

const propertyService = {
    // Get Property by ID
    GetProperty: async (call, callback) => {
        try {
            const { property_id } = call.request;
            console.log(`gRPC GetProperty called for ID: ${property_id}`);

            const [result] = await pool.execute(
                'SELECT * FROM properties WHERE property_id = ?',
                [property_id]
            );

            if (result.length === 0) {
                return callback({
                    code: grpc.status.NOT_FOUND,
                    message: 'Property not found'
                });
            }

            const property = result[0];
            
            // Increment view count
            await pool.execute(
                'UPDATE properties SET view_count = view_count + 1 WHERE property_id = ?',
                [property_id]
            );

            callback(null, {
                property_id: property.property_id,
                title: property.title,
                description: property.description || '',
                category_id: property.category_id,
                city_id: property.city_id,
                district_id: property.district_id,
                address: property.address || '',
                price: parseFloat(property.price),
                area_sqm: property.area_sqm ? parseFloat(property.area_sqm) : 0,
                room_count: property.room_count || 0,
                bathroom_count: property.bathroom_count || 0,
                floor_number: property.floor_number || 0,
                building_age: property.building_age || 0,
                has_parking: property.has_parking || false,
                has_elevator: property.has_elevator || false,
                status: property.status,
                owner_id: property.owner_id,
                view_count: property.view_count + 1,
                created_at: property.created_at.toISOString(),
                updated_at: property.updated_at.toISOString()
            });
        } catch (error) {
            console.error('gRPC GetProperty error:', error);
            callback({
                code: grpc.status.INTERNAL,
                message: error.message
            });
        }
    },

    // List Properties
    ListProperties: async (call, callback) => {
        try {
            const { page = 1, limit = 20, status, city_id } = call.request;
            console.log('gRPC ListProperties called');

            let query = 'SELECT * FROM properties WHERE 1=1';
            const params = [];

            if (status) {
                query += ' AND status = ?';
                params.push(status);
            }

            if (city_id) {
                query += ' AND city_id = ?';
                params.push(city_id);
            }

            query += ' ORDER BY created_at DESC LIMIT ? OFFSET ?';
            params.push(limit, (page - 1) * limit);

            const [result] = await pool.execute(query, params);
            
            // Get total count
            const [countResult] = await pool.execute('SELECT COUNT(*) as count FROM properties WHERE 1=1');
            const total = parseInt(countResult[0].count);

            const properties = result.map(property => ({
                property_id: property.property_id,
                title: property.title,
                description: property.description || '',
                category_id: property.category_id,
                city_id: property.city_id,
                district_id: property.district_id,
                address: property.address || '',
                price: parseFloat(property.price),
                area_sqm: property.area_sqm ? parseFloat(property.area_sqm) : 0,
                room_count: property.room_count || 0,
                bathroom_count: property.bathroom_count || 0,
                floor_number: property.floor_number || 0,
                building_age: property.building_age || 0,
                has_parking: property.has_parking || false,
                has_elevator: property.has_elevator || false,
                status: property.status,
                owner_id: property.owner_id,
                view_count: property.view_count || 0,
                created_at: property.created_at.toISOString(),
                updated_at: property.updated_at.toISOString()
            }));

            callback(null, { properties, total });
        } catch (error) {
            console.error('gRPC ListProperties error:', error);
            callback({
                code: grpc.status.INTERNAL,
                message: error.message
            });
        }
    },

    // Create Property
    CreateProperty: async (call, callback) => {
        try {
            const propertyData = call.request;
            console.log('gRPC CreateProperty called');

            const [insertResult] = await pool.execute(
                `INSERT INTO properties (title, description, category_id, city_id, district_id, 
                 address, price, area_sqm, room_count, bathroom_count, owner_id, status)
                 VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 'Active')`,
                [
                    propertyData.title,
                    propertyData.description,
                    propertyData.category_id,
                    propertyData.city_id,
                    propertyData.district_id,
                    propertyData.address,
                    propertyData.price,
                    propertyData.area_sqm,
                    propertyData.room_count,
                    propertyData.bathroom_count,
                    propertyData.owner_id
                ]
            );

            const propertyId = insertResult.insertId;
            const [result] = await pool.execute(
                'SELECT * FROM properties WHERE property_id = ?',
                [propertyId]
            );

            const property = result[0];

            callback(null, {
                property_id: property.property_id,
                title: property.title,
                description: property.description || '',
                category_id: property.category_id,
                city_id: property.city_id,
                district_id: property.district_id,
                address: property.address || '',
                price: parseFloat(property.price),
                area_sqm: property.area_sqm ? parseFloat(property.area_sqm) : 0,
                room_count: property.room_count || 0,
                bathroom_count: property.bathroom_count || 0,
                floor_number: property.floor_number || 0,
                building_age: property.building_age || 0,
                has_parking: property.has_parking || false,
                has_elevator: property.has_elevator || false,
                status: property.status,
                owner_id: property.owner_id,
                view_count: property.view_count || 0,
                created_at: property.created_at.toISOString(),
                updated_at: property.updated_at.toISOString()
            });
        } catch (error) {
            console.error('gRPC CreateProperty error:', error);
            callback({
                code: grpc.status.INTERNAL,
                message: error.message
            });
        }
    },

    // Update Property
    UpdateProperty: async (call, callback) => {
        try {
            const { property_id, title, description, price, status } = call.request;
            console.log(`gRPC UpdateProperty called for ID: ${property_id}`);

            const updateFields = [];
            const params = [];

            if (title) {
                updateFields.push('title = ?');
                params.push(title);
            }
            if (description) {
                updateFields.push('description = ?');
                params.push(description);
            }
            if (price) {
                updateFields.push('price = ?');
                params.push(price);
            }
            if (status) {
                updateFields.push('status = ?');
                params.push(status);
            }

            if (updateFields.length === 0) {
                return callback({
                    code: grpc.status.INVALID_ARGUMENT,
                    message: 'No fields to update'
                });
            }

            updateFields.push('updated_at = CURRENT_TIMESTAMP');
            params.push(property_id);

            const [updateResult] = await pool.execute(
                `UPDATE properties SET ${updateFields.join(', ')} WHERE property_id = ?`,
                params
            );

            if (updateResult.affectedRows === 0) {
                return callback({
                    code: grpc.status.NOT_FOUND,
                    message: 'Property not found'
                });
            }

            const [result] = await pool.execute(
                'SELECT * FROM properties WHERE property_id = ?',
                [property_id]
            );

            const property = result[0];

            callback(null, {
                property_id: property.property_id,
                title: property.title,
                description: property.description || '',
                category_id: property.category_id,
                city_id: property.city_id,
                district_id: property.district_id,
                address: property.address || '',
                price: parseFloat(property.price),
                area_sqm: property.area_sqm ? parseFloat(property.area_sqm) : 0,
                room_count: property.room_count || 0,
                bathroom_count: property.bathroom_count || 0,
                floor_number: property.floor_number || 0,
                building_age: property.building_age || 0,
                has_parking: property.has_parking || false,
                has_elevator: property.has_elevator || false,
                status: property.status,
                owner_id: property.owner_id,
                view_count: property.view_count || 0,
                created_at: property.created_at.toISOString(),
                updated_at: property.updated_at.toISOString()
            });
        } catch (error) {
            console.error('gRPC UpdateProperty error:', error);
            callback({
                code: grpc.status.INTERNAL,
                message: error.message
            });
        }
    },

    // Delete Property
    DeleteProperty: async (call, callback) => {
        try {
            const { property_id } = call.request;
            console.log(`gRPC DeleteProperty called for ID: ${property_id}`);

            const [result] = await pool.execute(
                'DELETE FROM properties WHERE property_id = ?',
                [property_id]
            );

            if (result.affectedRows === 0) {
                return callback({
                    code: grpc.status.NOT_FOUND,
                    message: 'Property not found'
                });
            }

            callback(null, {
                success: true,
                message: 'Property deleted successfully'
            });
        } catch (error) {
            console.error('gRPC DeleteProperty error:', error);
            callback({
                code: grpc.status.INTERNAL,
                message: error.message
            });
        }
    },

    // Search Properties
    SearchProperties: async (call, callback) => {
        try {
            const { query, limit = 20 } = call.request;
            console.log(`gRPC SearchProperties called with query: ${query}`);

            const searchTerm = `%${query}%`;
            const [result] = await pool.execute(
                `SELECT * FROM properties 
                 WHERE LOWER(title) LIKE LOWER(?) OR LOWER(description) LIKE LOWER(?) OR LOWER(address) LIKE LOWER(?)
                 ORDER BY created_at DESC
                 LIMIT ?`,
                [searchTerm, searchTerm, searchTerm, limit]
            );

            const properties = result.map(property => ({
                property_id: property.property_id,
                title: property.title,
                description: property.description || '',
                category_id: property.category_id,
                city_id: property.city_id,
                district_id: property.district_id,
                address: property.address || '',
                price: parseFloat(property.price),
                area_sqm: property.area_sqm ? parseFloat(property.area_sqm) : 0,
                room_count: property.room_count || 0,
                bathroom_count: property.bathroom_count || 0,
                floor_number: property.floor_number || 0,
                building_age: property.building_age || 0,
                has_parking: property.has_parking || false,
                has_elevator: property.has_elevator || false,
                status: property.status,
                owner_id: property.owner_id,
                view_count: property.view_count || 0,
                created_at: property.created_at.toISOString(),
                updated_at: property.updated_at.toISOString()
            }));

            callback(null, { properties, total: properties.length });
        } catch (error) {
            console.error('gRPC SearchProperties error:', error);
            callback({
                code: grpc.status.INTERNAL,
                message: error.message
            });
        }
    }
};

// ========================================
// USER SERVICE IMPLEMENTATION (Placeholder)
// ========================================

const userService = {
    GetUser: async (call, callback) => {
        callback({
            code: grpc.status.UNIMPLEMENTED,
            message: 'Not implemented yet'
        });
    },
    CreateUser: async (call, callback) => {
        callback({
            code: grpc.status.UNIMPLEMENTED,
            message: 'Not implemented yet'
        });
    },
    AuthenticateUser: async (call, callback) => {
        callback({
            code: grpc.status.UNIMPLEMENTED,
            message: 'Not implemented yet'
        });
    }
};

// ========================================
// APPOINTMENT SERVICE IMPLEMENTATION (Placeholder)
// ========================================

const appointmentService = {
    GetAppointment: async (call, callback) => {
        callback({
            code: grpc.status.UNIMPLEMENTED,
            message: 'Not implemented yet'
        });
    },
    CreateAppointment: async (call, callback) => {
        callback({
            code: grpc.status.UNIMPLEMENTED,
            message: 'Not implemented yet'
        });
    },
    UpdateAppointmentStatus: async (call, callback) => {
        callback({
            code: grpc.status.UNIMPLEMENTED,
            message: 'Not implemented yet'
        });
    },
    ListUserAppointments: async (call, callback) => {
        callback({
            code: grpc.status.UNIMPLEMENTED,
            message: 'Not implemented yet'
        });
    }
};

// ========================================
// START gRPC SERVER
// ========================================

function main() {
    const server = new grpc.Server();

    // Add services
    server.addService(propertyProto.PropertyService.service, propertyService);
    server.addService(propertyProto.UserService.service, userService);
    server.addService(propertyProto.AppointmentService.service, appointmentService);

    // Bind server
    server.bindAsync(
        `0.0.0.0:${PORT}`,
        grpc.ServerCredentials.createInsecure(),
        (err, port) => {
            if (err) {
                console.error('❌ Failed to start gRPC server:', err);
                return;
            }
            console.log(`🚀 gRPC Server running on port ${port}`);
            console.log('📍 Services: PropertyService, UserService, AppointmentService');
            server.start();
        }
    );
}

main();
