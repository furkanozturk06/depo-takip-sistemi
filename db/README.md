# Demo Veritabanı (SQL Server LocalDB)

Bu klasör, uygulamayı bir SQL Server örneği olmadan **tek başına çalıştırıp
gösterebilmek** için gerekli demo veritabanını oluşturur. Şema, uygulamanın
Entity Framework modeli (`YeniTakip/Model1.edmx`) ile uyumludur ve uygulamanın
kullandığı tüm saklı yordamları (`GetUrunMevcutListe`, `KaplananAlanDepo`,
`GetIslemRaporu`) içerir.

## İçerik

- `demo_setup.sql` — `STEmreDB` veritabanını, tabloları, saklı yordamları ve
  örnek (seed) veriyi oluşturur. Tekrar çalıştırılabilir (idempotent).
- `connections.localdb.config.example` — LocalDB için örnek bağlantı dizesi.

## Kurulum

1. SQL Server LocalDB kurulu olmalıdır (Visual Studio ile birlikte gelir).
   Örneği başlatın:

   ```
   sqllocaldb start MSSQLLocalDB
   ```

2. Demo şemasını ve verisini oluşturun:

   ```
   sqlcmd -S "(localdb)\MSSQLLocalDB" -i db\demo_setup.sql
   ```

3. `db\connections.localdb.config.example` içeriğini `YeniTakip\connections.config`
   olarak kopyalayın (LocalDB entegre kimlik doğrulaması kullandığı için parola
   gerekmez).

4. Uygulamayı Visual Studio / IIS Express üzerinden çalıştırın.

## Örnek Veri

| Tablo       | Örnek kayıtlar |
|-------------|----------------|
| Depolar     | Merkez Depo (alan 1000), Yedek Depo (alan 500) |
| HareketTur  | 35 = Giriş, 36 = Çıkış |
| Kullanici   | Ahmet Yilmaz, Ayse Demir |
| Tedarikci   | ABC Tedarik Ltd., XYZ Lojistik A.S. |
| Urunler     | URN-001 (Vida M8), URN-002 (Somun M8), URN-003 (Rondela) |

Örnek ürün kodu olarak `URN-001` kullanarak Ürün Sorgulama, İşlem Raporu ve
Ürün Giriş/Çıkış ekranlarını deneyebilirsiniz.

## Doğrulama

Bu demo şeması ile Ürün Giriş/Çıkış modülü uçtan uca çalıştırılarak
doğrulanmıştır: giriş/çıkış hareketleri `UrunHareket` tablosuna yazılmakta ve
`Urunler.UrunAdeti` stok değeri buna göre güncellenmektedir. Saklı yordamların
döndürdüğü sütunlar, generated `*_Result` sınıfları ile birebir eşleşir
(özellikle `KaplananAlanDepo` -> `DepoID, DepoAdi, KaplananAlan`).
