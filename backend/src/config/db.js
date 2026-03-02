const sql = require('mssql');
require('dotenv').config();

if (!process.env.DB_SERVER) {
    console.error("❌ DB_SERVER tanımlı değil! .env dosyanı kontrol et.");
    process.exit(1);
}

const config = {
    user: process.env.DB_USER,
    password: process.env.DB_PASSWORD,
    server: process.env.DB_SERVER,
    database: process.env.DB_NAME,
    options: {
        encrypt: false, 
        trustServerCertificate: true
    },
    pool: {
        max: 10,
        min: 0,
        idleTimeoutMillis: 30000
    }
};

const connectDB = async () => {
    try {
        const pool = await sql.connect(config);
        console.log("✅ Veritabanı Bağlantısı Başarılı!");
        return pool;
    } catch (err) {
        console.error("❌ Veritabanı Bağlantı Hatası:", err.message);
        process.exit(1);
    }
};

module.exports = { sql, connectDB };