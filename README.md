# Depo Takip Sistemi

Depo ve stok takibi için geliştirilmiş ASP.NET MVC 5 tabanlı bir web uygulamasıdır. Uygulama; depolardaki ürünlerin sorgulanmasını, depo ve raf doluluk durumlarının izlenmesini ve tarih aralığına göre işlem raporlarının alınmasını sağlar. Veri erişimi Entity Framework 6 (database-first) üzerinden yürütülür ve iş mantığının önemli bir bölümü SQL Server saklı yordamları ile gerçekleştirilir.

## Özellikler

- **Ürün Sorgulama:** Ürün kodu ile veya seçilen depoya göre mevcut ürünlerin listelenmesi. Sonuçlar `GetUrunMevcutListe` saklı yordamı üzerinden getirilir ve tablo halinde görüntülenir.
- **Depo ve Raf Doluluk Kontrolü:** Her depo için toplam alan, kaplanan alan ve kalan alan bilgisinin; ayrıca raf bazında doluluk detaylarının hesaplanarak sunulması.
- **Tarih Aralıklı İşlem Raporu:** Depo, ürün kodu ve başlangıç/bitiş tarihi kriterlerine göre ürün hareketlerinin raporlanması. Rapor verisi `GetIslemRaporu` saklı yordamı ile üretilir.
- **Ürün Giriş/Çıkış Modülü:** Depoya ürün girişi ve depodan ürün çıkışı yapılabilir. Seçilen hareket türüne göre giriş veya çıkış kaydı `UrunHareket` tablosuna yazılır ve `Urunler.UrunAdeti` stok değeri buna göre güncellenir. Ürün kodu ile ürün detayları ve son işlem hareketleri ekrana getirilebilir.

## Teknolojiler

- ASP.NET MVC 5 (.NET Framework 4.6.1)
- Entity Framework 6 (database-first, EDMX modeli)
- SQL Server (saklı yordamlar üzerinden veri erişimi)
- Bootstrap, jQuery, DataTables (arayüz ve tablo bileşenleri)
- Chart.js, Font Awesome (görselleştirme ve ikonlar)

## Kurulum ve Çalıştırma

Gereksinimler:

- Visual Studio (2017 veya üzeri önerilir)
- .NET Framework 4.6.1
- SQL Server (yerel veya erişilebilir bir örnek) ya da hızlı deneme için SQL Server LocalDB

Adımlar:

1. Depoyu klonlayın veya bilgisayarınıza indirin.
2. `YeniTakip.sln` çözüm dosyasını Visual Studio ile açın.
3. NuGet paketlerini geri yükleyin (Visual Studio genellikle otomatik yapar; gerekirse "Restore NuGet Packages" komutunu çalıştırın).
4. Uygulamanın çalışması için bir SQL Server veritabanı ve ilgili saklı yordamlar (örneğin `GetUrunMevcutListe`, `KaplananAlanDepo`, `GetIslemRaporu`) gereklidir. Veritabanı şemasının Entity Framework modeli (`Model1.edmx`) ile uyumlu olması gerekir.
5. Aşağıdaki "Yapılandırma" bölümüne göre veritabanı bağlantı dizesini kendi ortamınıza uygun şekilde ayarlayın.
6. Projeyi Visual Studio üzerinden çalıştırın (F5 veya IIS Express).

### Demo Veritabanı ile Hızlı Kurulum

Ayrı bir SQL Server örneği olmadan uygulamayı tek başına çalıştırıp denemek için `db/` klasöründeki demo veritabanı kullanılabilir. `db/demo_setup.sql` betiği, gerekli veritabanını, tabloları, saklı yordamları ve örnek veriyi SQL Server LocalDB üzerinde oluşturur (tekrar çalıştırılabilir). Ayrıntılı adımlar için `db/README.md` dosyasına bakınız.

## Yapılandırma

Veritabanı bağlantı bilgileri `Web.config` içinde tutulur. Gerçek parola, `.gitignore` ile sürüm kontrolünün dışında bırakılan ayrı bir dosyada saklanır; bu nedenle depoda paylaşılmaz. Uygulamayı çalıştırmadan önce kendi SQL Server bağlantı dizenizi (sunucu adı, veritabanı adı, kullanıcı ve parola) girmeniz gerekir. SQL Server LocalDB ile demo veritabanı kullanılıyorsa `db/connections.localdb.config.example` içindeki örnek bağlantı dizesi kopyalanabilir (entegre kimlik doğrulaması kullanıldığı için parola gerekmez).

## Proje Yapısı

```
YeniTakip.sln                 Visual Studio çözüm dosyası
YeniTakip/
  Controllers/                MVC denetleyicileri
    UrunSorgulamaController.cs   Ürün sorgulama
    DepoKontrolController.cs     Depo/raf doluluk kontrolü
    IslemRaporuController.cs     İşlem raporu
    GirdiCiktiController.cs      Ürün giriş/çıkış
    HomeController.cs            Ana sayfa
  Models/                     Görünüm/iş modelleri (DepoDetaylari, RafDetaylari, Islemler, UrunDetaylar)
  Views/                      Razor görünümleri (denetleyici bazında) ve paylaşılan düzen
  HelpDesk/
    Helper.cs                 Alan/doluluk hesaplamaları ve giriş/çıkış yardımcı mantığı
  App_Start/
    RouteConfig.cs            Rota yapılandırması
  Model1.edmx                 Entity Framework veri modeli (database-first)
  Model1.Context.cs           EF DbContext ve saklı yordam eşlemeleri
  Web.config                  Uygulama ve veritabanı bağlantı yapılandırması
  css/, scss/, js/, vendor/   Arayüz varlıkları (Bootstrap, jQuery, DataTables vb.)
```

## Bilinen Sınırlamalar

- **Kimlik doğrulama bulunmamaktadır.** Uygulamada oturum açma veya yetkilendirme mekanizması yoktur; tüm sayfalara doğrudan erişilebilir.
