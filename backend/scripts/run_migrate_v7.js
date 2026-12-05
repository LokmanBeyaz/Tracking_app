const { connectDB } = require('../src/config/db');
const fs = require('fs');
const path = require('path');

async function runMigration() {
    let pool;
    try {
        console.log("🚀 V7 Migration (Nihai İyileştirmeler) başlatılıyor...");
        pool = await connectDB();
        
        const sqlPath = path.join(__dirname, '../database/migrations/migrate_v7_final.sql');
        const sqlQuery = fs.readFileSync(sqlPath, 'utf8');

        console.log("📝 SQL Komutları çalıştırılıyor...");
        const result = await pool.request().query(sqlQuery);
        
        console.log("✅ Başarıyla tamamlandı. Güncellenen siteler:");
        console.table(result.recordset);

    } catch (err) {
        console.error("❌ Hata:", err.message);
    } finally {
        if (pool) await pool.close();
        process.exit(0);
    }
}

runMigration();
