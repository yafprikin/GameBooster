// GameBooster.NodeAPI/server.js

const express = require('express'); // Sunucu kurmak için gerekli paket
const cors = require('cors');       // Web sitesinin buraya erişmesi için izin paketi
const app = express();
const port = 3001; // Bizim .NET projesi 5xxx portunda, bu 3001'de çalışsın karışmasın.

// CORS İzni (Burası çok önemli, yoksa tarayıcı engeller)
app.use(cors());

// MOCK DATA (Sahte Veri Tabanımız)
// sanki veritabanından geliyormuş gibi şu listeyi döneceğiz:
const trendingHardware = [
    { id: 1, name: "Nvidia RTX 5090 (Söylenti)", searchCount: 2540, status: "🔥 Çok Popüler" },
    { id: 2, name: "AMD Ryzen 7 7800X3D", searchCount: 1800, status: "👑 Oyun Kralı" },
    { id: 3, name: "Intel Core i5-13400F", searchCount: 1200, status: "➖ Fiyat/Perf." },
    { id: 4, name: "Nvidia RTX 4060", searchCount: 950, status: "↘️ Düşüşte" }
];

// Endpoint (Adresimiz)
// Tarayıcıdan 'http://localhost:3001/api/trends' adresine gidilince bu çalışır.
app.get('/api/trends', (req, res) => {
    res.json(trendingHardware); // Listeyi JSON formatında gönder
});

// Sunucuyu Başlat
app.listen(port, () => {
    console.log(`🚀 Node.js Trend Servisi çalışıyor: http://localhost:${port}`);
});