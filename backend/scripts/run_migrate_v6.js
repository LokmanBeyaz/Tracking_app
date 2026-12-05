const { connectDB } = require('../src/config/db');
const fs = require('fs');
const path = require('path');

async function runMigration() {
    let pool;
    try {
        console.log("🚀 V6 Migration (Hata Düzeltmeleri) başlatılıyor...");
        pool = await connectDB();
        
        const sqlPath = path.join(__dirname, '../database/migrations/migrate_v6_fixes.sql');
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
