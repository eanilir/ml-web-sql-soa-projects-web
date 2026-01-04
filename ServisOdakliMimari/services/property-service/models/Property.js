const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const Property = sequelize.define('Property', {
    property_id: {
        type: DataTypes.INTEGER,
        primaryKey: true,
        autoIncrement: true
    },
    title: {
        type: DataTypes.STRING(200),
        allowNull: false
    },
    description: {
        type: DataTypes.TEXT,
        allowNull: true
    },
    category_id: {
        type: DataTypes.INTEGER,
        allowNull: false
    },
    city_id: {
        type: DataTypes.INTEGER,
        allowNull: false
    },
    district_id: {
        type: DataTypes.INTEGER,
        allowNull: false
    },
    address: {
        type: DataTypes.TEXT,
        allowNull: true
    },
    price: {
        type: DataTypes.DECIMAL(15, 2),
        allowNull: false
    },
    area_sqm: {
        type: DataTypes.DECIMAL(10, 2),
        allowNull: true
    },
    room_count: {
        type: DataTypes.INTEGER,
        allowNull: true
    },
    bathroom_count: {
        type: DataTypes.INTEGER,
        allowNull: true
    },
    floor_number: {
        type: DataTypes.INTEGER,
        allowNull: true
    },
    building_age: {
        type: DataTypes.INTEGER,
        allowNull: true
    },
    has_parking: {
        type: DataTypes.BOOLEAN,
        defaultValue: false
    },
    has_elevator: {
        type: DataTypes.BOOLEAN,
        defaultValue: false
    },
    status: {
        type: DataTypes.STRING(20),
        defaultValue: 'Active'
    },
    owner_id: {
        type: DataTypes.INTEGER,
        allowNull: false
    },
    view_count: {
        type: DataTypes.INTEGER,
        defaultValue: 0
    },
    created_at: {
        type: DataTypes.DATE,
        defaultValue: DataTypes.NOW
    },
    updated_at: {
        type: DataTypes.DATE,
        defaultValue: DataTypes.NOW
    }
}, {
    tableName: 'properties',
    timestamps: false
});

module.exports = Property;
