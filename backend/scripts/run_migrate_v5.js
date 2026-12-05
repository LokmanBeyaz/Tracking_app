const { connectDB } = require('../src/config/db');
const fs = require('fs');
const path = require('path');

async function runMigration() {
    let pool;
    try {
        console.log("🚀 V5 Migration (Yeni Siteler) başlatılıyor...");
        pool = await connectDB();
        
        const sqlPath = path.join(__dirname, '../database/migrations/migrate_v5_new_sites.sql');
        const sqlQuery = fs.readFileSync(sqlPath, 'utf8');

        console.log("📝 SQL Komutları çalıştırılıyor...");
        const result = await pool.request().query(sqlQuery);
        
        console.log("✅ Başarıyla tamamlandı. Güncel site listesi:");
        console.table(result.recordset);

    } catch (err) {
        console.error("❌ Hata:", err.message);
    } finally {
        if (pool) await pool.close();
        process.exit(0);
    }
}

runMigration();
