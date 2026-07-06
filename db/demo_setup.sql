/* =====================================================================
   Depo Takip Sistemi - Demo veritabani kurulum scripti
   ---------------------------------------------------------------------
   Bu script; uygulamanin Entity Framework modeli (Model1.edmx) ile
   uyumlu bir sema, uygulamanin kullandigi sakli yordamlar ve
   degerlendirme icin ornek (seed) veri olusturur.

   Kullanim (SQL Server LocalDB ornegi):
     sqlcmd -S "(localdb)\MSSQLLocalDB" -i db\demo_setup.sql

   Ardindan YeniTakip\connections.config dosyasini
   db\connections.localdb.config.example icerigine gore ayarlayin.

   NOT: Bu bir DEMO semasidir. Gercek uretim semasi degildir; sadece
   uygulamanin tek basina calistirilip gosterilebilmesi icindir.
   ===================================================================== */

IF DB_ID('STEmreDB') IS NULL
BEGIN
    CREATE DATABASE STEmreDB;
END
GO

USE STEmreDB;
GO

/* ---------- Mevcut nesneleri temizle (tekrar calistirilabilir olsun) ---------- */
IF OBJECT_ID('dbo.GetUrunMevcutListe', 'P') IS NOT NULL DROP PROCEDURE dbo.GetUrunMevcutListe;
IF OBJECT_ID('dbo.GetIslemRaporu', 'P')     IS NOT NULL DROP PROCEDURE dbo.GetIslemRaporu;
IF OBJECT_ID('dbo.KaplananAlanDepo', 'P')   IS NOT NULL DROP PROCEDURE dbo.KaplananAlanDepo;
GO

IF OBJECT_ID('dbo.UrunHareket', 'U') IS NOT NULL DROP TABLE dbo.UrunHareket;
IF OBJECT_ID('dbo.Urunler', 'U')     IS NOT NULL DROP TABLE dbo.Urunler;
IF OBJECT_ID('dbo.Raflar', 'U')      IS NOT NULL DROP TABLE dbo.Raflar;
IF OBJECT_ID('dbo.Kullanici', 'U')   IS NOT NULL DROP TABLE dbo.Kullanici;
IF OBJECT_ID('dbo.Tedarikci', 'U')   IS NOT NULL DROP TABLE dbo.Tedarikci;
IF OBJECT_ID('dbo.HareketTur', 'U')  IS NOT NULL DROP TABLE dbo.HareketTur;
IF OBJECT_ID('dbo.Depolar', 'U')     IS NOT NULL DROP TABLE dbo.Depolar;
GO

/* ---------- Tablolar (Model1.edmx SSDL ile ayni sutunlar) ---------- */
CREATE TABLE dbo.Depolar (
    DepoID   INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    DepoAdi  NVARCHAR(50) NULL,
    DepoAlan INT NULL
);

CREATE TABLE dbo.HareketTur (
    HareketTurID  INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    HareketTurAdi NVARCHAR(50) NULL
);

CREATE TABLE dbo.Kullanici (
    KullaniciID  INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    KullaniciAdi NVARCHAR(50) NULL,
    YakaNumarasi INT NULL,
    Component    NVARCHAR(50) NULL
);

CREATE TABLE dbo.Tedarikci (
    TedarikciID  INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    TedarikciAdi NVARCHAR(250) NULL
);

CREATE TABLE dbo.Raflar (
    RafID         INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    KapladigiAlan INT NULL,
    DepoID        INT NULL REFERENCES dbo.Depolar(DepoID)
);

CREATE TABLE dbo.Urunler (
    UrunID       INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    DepoID       INT NULL REFERENCES dbo.Depolar(DepoID),
    RafID        INT NULL REFERENCES dbo.Raflar(RafID),
    UrunKodu     NVARCHAR(50) NULL,
    UrunAdi      NVARCHAR(70) NULL,
    UrunBoyutu   INT NULL,
    UrunAgirligi NVARCHAR(50) NULL,
    UrunAdeti    INT NULL
);

CREATE TABLE dbo.UrunHareket (
    UrunHareketID INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    HareketTurID  INT NULL REFERENCES dbo.HareketTur(HareketTurID),
    DepoID        INT NULL REFERENCES dbo.Depolar(DepoID),
    UrunID        INT NULL REFERENCES dbo.Urunler(UrunID),
    UrunAdeti     INT NULL,
    TedarikciID   INT NULL REFERENCES dbo.Tedarikci(TedarikciID),
    KullaniciID   INT NULL REFERENCES dbo.Kullanici(KullaniciID),
    Tarih         DATETIME NULL
);
GO

/* ---------- Ornek veri (seed) ---------- */
SET IDENTITY_INSERT dbo.Depolar ON;
INSERT INTO dbo.Depolar (DepoID, DepoAdi, DepoAlan) VALUES
    (1, N'Merkez Depo', 1000),
    (2, N'Yedek Depo', 500);
SET IDENTITY_INSERT dbo.Depolar OFF;

SET IDENTITY_INSERT dbo.HareketTur ON;
INSERT INTO dbo.HareketTur (HareketTurID, HareketTurAdi) VALUES
    (35, N'Giriş'),
    (36, N'Çıkış');
SET IDENTITY_INSERT dbo.HareketTur OFF;

SET IDENTITY_INSERT dbo.Kullanici ON;
INSERT INTO dbo.Kullanici (KullaniciID, KullaniciAdi, YakaNumarasi, Component) VALUES
    (1, N'Ahmet Yilmaz', 101, NULL),
    (2, N'Ayse Demir', 102, NULL);
SET IDENTITY_INSERT dbo.Kullanici OFF;

SET IDENTITY_INSERT dbo.Tedarikci ON;
INSERT INTO dbo.Tedarikci (TedarikciID, TedarikciAdi) VALUES
    (1, N'ABC Tedarik Ltd.'),
    (2, N'XYZ Lojistik A.S.');
SET IDENTITY_INSERT dbo.Tedarikci OFF;

SET IDENTITY_INSERT dbo.Raflar ON;
INSERT INTO dbo.Raflar (RafID, KapladigiAlan, DepoID) VALUES
    (1, 400, 1),
    (2, 400, 1),
    (3, 300, 2);
SET IDENTITY_INSERT dbo.Raflar OFF;

SET IDENTITY_INSERT dbo.Urunler ON;
INSERT INTO dbo.Urunler (UrunID, DepoID, RafID, UrunKodu, UrunAdi, UrunBoyutu, UrunAgirligi, UrunAdeti) VALUES
    (1, 1, 1, N'URN-001', N'Vida M8',   1, N'0.05 kg', 100),
    (2, 1, 2, N'URN-002', N'Somun M8',  1, N'0.03 kg', 80),
    (3, 2, 3, N'URN-003', N'Rondela',   1, N'0.01 kg', 200);
SET IDENTITY_INSERT dbo.Urunler OFF;

INSERT INTO dbo.UrunHareket (HareketTurID, DepoID, UrunID, UrunAdeti, TedarikciID, KullaniciID, Tarih) VALUES
    (35, 1, 1, 100, 1, 1, '2026-01-10'),
    (35, 1, 2, 80,  2, 1, '2026-01-12'),
    (36, 1, 1, 20,  NULL, 2, '2026-02-01'),
    (35, 2, 3, 200, 1, 2, '2026-02-05');
GO

/* =====================================================================
   Sakli yordamlar (uygulama Model1.Context.cs uzerinden bunlari cagirir)
   ===================================================================== */

/* Bir depoda o an kapli olan toplam alani dondurur.
   Sonuc sutunlari KaplananAlanDepo_Result ile birebir ayni olmalidir:
   DepoID, DepoAdi, KaplananAlan (Helper.KapladigiAlan[0].KaplananAlan okunur). */
CREATE PROCEDURE dbo.KaplananAlanDepo
    @DepoId INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        d.DepoID,
        d.DepoAdi,
        ISNULL(SUM(u.UrunBoyutu * u.UrunAdeti), 0) AS KaplananAlan
    FROM dbo.Depolar d
    LEFT JOIN dbo.Urunler u ON u.DepoID = d.DepoID
    WHERE d.DepoID = @DepoId
    GROUP BY d.DepoID, d.DepoAdi;
END
GO

/* Urun kodu ve/veya depoya gore mevcut (kalan) urun listesi.
   Sonuc sutunlari: DepoID, DepoAdi, UrunID, UrunAdi, UrunKodu, Kalan
   (GetUrunMevcutListe_Result ile birebir ayni). */
CREATE PROCEDURE dbo.GetUrunMevcutListe
    @UrunKod NVARCHAR(50) = NULL,
    @DepoId  INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        d.DepoID,
        d.DepoAdi,
        u.UrunID,
        u.UrunAdi,
        u.UrunKodu,
        u.UrunAdeti AS Kalan
    FROM dbo.Urunler u
    INNER JOIN dbo.Depolar d ON d.DepoID = u.DepoID
    WHERE (@UrunKod IS NULL OR u.UrunKodu = @UrunKod)
      AND (@DepoId  IS NULL OR u.DepoID  = @DepoId);
END
GO

/* Tarih araligi / depo / urun koduna gore islem (hareket) raporu.
   Sonuc sutunlari GetIslemRaporu_Result ile birebir ayni. */
CREATE PROCEDURE dbo.GetIslemRaporu
    @DepoId            INT = NULL,
    @UrunKod           NVARCHAR(50) = NULL,
    @IslemBaslangicTrh DATETIME = NULL,
    @IslemBitisTrh     DATETIME = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        u.UrunID,
        u.UrunAdi,
        u.UrunKodu,
        h.UrunAdeti,
        d.DepoID,
        d.DepoAdi,
        h.TedarikciID,
        t.TedarikciAdi,
        h.KullaniciID,
        k.KullaniciAdi,
        k.YakaNumarasi,
        h.Tarih,
        ht.HareketTurAdi,
        ht.HareketTurID
    FROM dbo.UrunHareket h
    INNER JOIN dbo.Urunler u   ON u.UrunID = h.UrunID
    INNER JOIN dbo.Depolar d   ON d.DepoID = h.DepoID
    INNER JOIN dbo.HareketTur ht ON ht.HareketTurID = h.HareketTurID
    LEFT  JOIN dbo.Tedarikci t ON t.TedarikciID = h.TedarikciID
    LEFT  JOIN dbo.Kullanici k ON k.KullaniciID = h.KullaniciID
    WHERE u.UrunKodu = @UrunKod
      AND (@DepoId IS NULL OR h.DepoID = @DepoId)
      AND (@IslemBaslangicTrh IS NULL OR h.Tarih >= @IslemBaslangicTrh)
      AND (@IslemBitisTrh     IS NULL OR h.Tarih <= @IslemBitisTrh)
    ORDER BY h.Tarih DESC;
END
GO

PRINT 'Demo veritabani STEmreDB olusturuldu ve ornek verilerle dolduruldu.';
GO
