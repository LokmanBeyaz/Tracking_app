const express = require('express');
const cors = require('cors');
const bodyParser = require('body-parser');
const { connectDB } = require('./src/config/db');
require('dotenv').config();

const authRoutes = require('./src/routes/authRoutes');
const productRoutes = require('./src/routes/productRoutes');
const notificationRoutes = require('./src/routes/notificationRoutes');

// checkPrices fonksiyonunu da import ettik
const { startCronJob, checkPrices } = require('./src/jobs/priceCheckJob');

const app = express();

app.use(cors());
app.use(bodyParser.json());

connectDB();
startCronJob();

app.use('/api/auth', authRoutes);
app.use('/api/products', productRoutes);
app.use('/api/notifications', notificationRoutes);

// !!! TEST İÇİN MANUEL TETİKLEME ROTASI !!!
// Tarayıcıdan http://localhost:3000/test-cron adresine gidince job çalışacak.
app.get('/test-cron', async (req, res) => {
    console.log("🛠 Manuel Cron Tetiklendi...");
    checkPrices(); // Arka planda başlat
    res.send("Fiyat kontrolü manuel olarak başlatıldı. Terminali izle!");
});

app.get('/', (req, res) => {
    res.send('Backend Sunucusu Çalışıyor! 🚀');
});

const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
    console.log(`📡 Sunucu http://localhost:${PORT} adresinde çalışıyor...`);
});