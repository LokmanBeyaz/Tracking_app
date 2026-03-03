const { sql, connectDB } = require('./src/config/db');
require('dotenv').config();

async function run() {
    try {
        const pool = await connectDB();
        const r = await pool.request().query("SELECT TOP 1 UserID FROM Users");
        if (r.recordset.length === 0) {
            console.log("No users found.");
            process.exit();
        }
        const uid = r.recordset[0].UserID;
        const res = await pool.request()
            .input('UserID', sql.Int, uid)
            .query(`
                SELECT 
                    n.*, 
                    p.ProductURL, 
                    p.ProductName, 
                    p.ImageURL, 
                    p.CurrentPrice, 
                    p.ImageURLs,
                    ut.TargetPrice 
                FROM Notifications n
                LEFT JOIN Products p ON n.ProductID = p.ProductID
                LEFT JOIN UserTrackedItems ut ON p.ProductID = ut.ProductID AND n.UserID = ut.UserID
                WHERE n.UserID = @UserID
                ORDER BY n.CreatedAt DESC
            `);
        console.log("SUCCESS");
    } catch (e) {
        console.error("SQL_ERROR:", e.message);
    }
    process.exit();
}
run();
