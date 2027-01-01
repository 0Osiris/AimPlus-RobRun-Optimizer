# Ticket sistemi kurulumu (ücretsiz)
1. cloudflare.com adresinde ücretsiz hesap açın. Ücretli plan seçmeyin.
2. Storage & Databases > D1 > Create database: `aimplus`. Console sekmesinde `server/schema.sql` içindeki iki satırı sırayla çalıştırın.
3. Workers & Pages > Create > Worker (Hello World): ad `aimplus-ticket`, Deploy. Edit code: her şeyi silip `server/worker.js` içeriğini yapıştırın, Deploy.
4. Worker > Bindings (veya Settings > Bindings) > Add > D1 database: değişken adı `DB`, veritabanı `aimplus`.
5. Worker > Settings > Variables and Secrets:
   - Secret `ADMIN_PASSWORD`: en az 20 karakter, rastgele (şifre yöneticisiyle üretin).
   - Text `ALLOWED_ORIGIN`: site adresinizin kökü, örn. `https://kullaniciadi.github.io` (sonunda / ve depo adı YOK).
   Deploy.
6. `js/config.js` içinde `API_URL` alanına Worker adresini yazın (sonunda / olmadan). Siteyi GitHub'a yeniden yükleyin.
7. Deneme: `pages/ticket.html` üzerinden talep açın. `siteadresi/pages/admin.html` adresinden şifreyle girip cevaplayın, sonra müşteri sayfasını yenileyin.

Notlar: Yeni talep için otomatik bildirim yok; paneli düzenli kontrol edin. Menü adları Cloudflare'de değişebilir.
Sınır: aynı IP'den günde 3, toplam 200 talep. 180 gün işlem görmeyen talepler, yeni bir talep açıldığında silinir.

## Owner/Admin ve Güncellemeler
1. D1 Console: `CREATE TABLE updates(id INTEGER PRIMARY KEY AUTOINCREMENT, title TEXT, body TEXT, title_en TEXT, body_en TEXT, created INTEGER);`
2. Worker kodunu `server/worker.js` ile yeniden yapıştırıp Deploy edin.
3. Secret `OWNER_PASSWORD` ekleyin (yalnız siz). `ADMIN_PASSWORD` yönetici içindir; ikisi farklı olmalı.
