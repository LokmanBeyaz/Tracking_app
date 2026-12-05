const sql = require('mssql');
const env = require('./env');
const logger = require('../utils/logger');

let poolPromise = null;

function buildDbConfig() {
    if (!env.db.server) {
        throw new Error('DB_SERVER is not defined. Check your .env file.');
    }

    return {
        user: env.db.user,
        password: env.db.password,
        server: env.db.server,
        database: env.db.database,
        options: {
            encrypt: env.db.encrypt,
            trustServerCertificate: env.db.trustServerCertificate,
        },
        pool: {
            max: 10,
            min: 0,
            idleTimeoutMillis: 30000,
        },
    };
}

async function connectDB() {
    if (!poolPromise) {
        const config = buildDbConfig();
        poolPromise = sql.connect(config)
            .then((pool) => {
                logger.info('Database connection established.');
                return pool;
            })
            .catch((err) => {
                poolPromise = null;
                logger.error('Database connection failed', { error: err.message });
                throw err;
            });
    }
    return poolPromise;
}

async function closeDB() {
    if (poolPromise) {
        const pool = await poolPromise;
        await pool.close();
        poolPromise = null;
        logger.info('Database connection closed.');
    }
}

module.exports = { sql, connectDB, closeDB };
