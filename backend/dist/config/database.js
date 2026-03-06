"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.closePool = exports.connectDatabase = exports.testConnection = exports.pool = void 0;
const pg_1 = require("pg");
const dbConfig = {
    host: process.env.DB_HOST || 'localhost',
    port: parseInt(process.env.DB_PORT || '5432'),
    database: process.env.DB_NAME || 'gorant',
    user: process.env.DB_USER || 'gorant_app',
    password: process.env.DB_PASSWORD || 'password',
    max: parseInt(process.env.DB_MAX_CONNECTIONS || '20'),
    idleTimeoutMillis: 30000,
    connectionTimeoutMillis: 2000,
};
exports.pool = new pg_1.Pool(dbConfig);
// Event handlers for connection monitoring
exports.pool.on('connect', (client) => {
    console.log('New client connected to the database');
});
exports.pool.on('error', (err, client) => {
    console.error('Unexpected error on idle client', err);
    process.exit(-1);
});
// Test database connection
const testConnection = async () => {
    try {
        const client = await exports.pool.connect();
        console.log('Database connected successfully');
        client.release();
        return true;
    }
    catch (err) {
        console.error('Database connection failed:', err);
        return false;
    }
};
exports.testConnection = testConnection;
// Connect to database (with retry logic)
const connectDatabase = async (retries = 5) => {
    for (let i = 0; i < retries; i++) {
        try {
            const isConnected = await (0, exports.testConnection)();
            if (isConnected) {
                return;
            }
        }
        catch (error) {
            console.error(`Database connection attempt ${i + 1} failed:`, error);
            if (i < retries - 1) {
                console.log(`Retrying in ${2 ** i} seconds...`);
                await new Promise(resolve => setTimeout(resolve, 1000 * (2 ** i)));
            }
        }
    }
    throw new Error('Failed to connect to database after multiple attempts');
};
exports.connectDatabase = connectDatabase;
// Graceful shutdown
const closePool = async () => {
    await exports.pool.end();
    console.log('Database pool has ended');
};
exports.closePool = closePool;
//# sourceMappingURL=database.js.map