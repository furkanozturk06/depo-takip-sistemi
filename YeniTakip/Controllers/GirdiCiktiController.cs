using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.Mvc;
using YeniTakip.HelpDesk;
using YeniTakip.Models;

namespace YeniTakip.Controllers
{
    public class GirdiCiktiController : Controller
    {
        // GET: GirdiCikti/UrunEklemeCikarma
        // Ürün giriş/çıkış formunu açar ve açılır listeleri (dropdown) doldurur.
        public ActionResult UrunEklemeCikarma()
        {
            DropdownlariDoldur(new STEmreDBEntities3());
            return View(new UrunDetaylar());
        }

        // POST: GirdiCikti/UrunEklemeCikarma
        // Seçilen hareket türüne göre ürün girişi veya çıkışı yapar.
        [HttpPost]
        public ActionResult UrunEklemeCikarma(UrunDetaylar ud)
        {
            STEmreDBEntities3 db = new STEmreDBEntities3();
            Helper helper = new Helper();

            string sonucMesaji;

            if (ud.HareketTurID == null)
            {
                sonucMesaji = "Lütfen hareket türü seçiniz.";
            }
            else
            {
                // Hareket türü adına göre karar veriyoruz; böylece kayıt ID'leri
                // değişse bile giriş/çıkış ayrımı bozulmaz.
                HareketTur hareket = db.HareketTur.FirstOrDefault(x => x.HareketTurID == ud.HareketTurID);
                string ad = (hareket?.HareketTurAdi ?? string.Empty).ToLower();

                if (ad.Contains("çık") || ad.Contains("cik") || ad.Contains("çıkış") || ad.Contains("cikis"))
                {
                    sonucMesaji = helper.CikisKontrol(ud);
                }
                else
                {
                    sonucMesaji = helper.GirisKontrol(ud);
                }
            }

            ViewBag.durum3 = sonucMesaji;
            DropdownlariDoldur(db);
            return View(ud);
        }

        // POST: GirdiCikti/UrunGetir
        // Ürün kodundan ürün detaylarını JSON olarak döndürür (view'daki AJAX çağrısı ile eşleşir).
        [HttpPost]
        public JsonResult UrunGetir(string UrunKod)
        {
            STEmreDBEntities3 db = new STEmreDBEntities3();
            Urunler urun = db.Urunler.FirstOrDefault(x => x.UrunKodu == UrunKod);

            if (urun == null)
            {
                return Json(new { UrunID = 0 });
            }

            return Json(new
            {
                UrunID = urun.UrunID,
                UrunAdi = urun.UrunAdi,
                UrunKodu = urun.UrunKodu,
                UrunBoyutu = urun.UrunBoyutu,
                UrunAdeti = urun.UrunAdeti
            });
        }

        // POST: GirdiCikti/RaporGetir
        // Ürün koduna göre son işlem hareketlerini JSON olarak döndürür.
        [HttpPost]
        public JsonResult RaporGetir(string UrunKod)
        {
            STEmreDBEntities3 db = new STEmreDBEntities3();
            Urunler urun = db.Urunler.FirstOrDefault(x => x.UrunKodu == UrunKod);

            if (urun == null)
            {
                return Json(new { UrunID = 0 });
            }

            var hareketler = db.UrunHareket
                .Where(x => x.UrunID == urun.UrunID)
                .OrderByDescending(x => x.Tarih)
                .Select(x => new
                {
                    UrunAdi = urun.UrunAdi,
                    UrunAdeti = x.UrunAdeti,
                    DepoAdi = x.Depolar.DepoAdi,
                    HareketTurAdi = x.HareketTur.HareketTurAdi,
                    Tarih = x.Tarih
                })
                .ToList();

            return Json(new { UrunID = urun.UrunID, Hareketler = hareketler });
        }

        // Formdaki açılır listeleri (Hareket Türü, Kullanıcı, Tedarikçi, Depo) ViewBag ile doldurur.
        private void DropdownlariDoldur(STEmreDBEntities3 db)
        {
            ViewBag.hareketbilgileri = db.HareketTur.ToList();
            ViewBag.kullanicibilgileri = db.Kullanici.ToList();
            ViewBag.tedarikcibilgileri = db.Tedarikci.ToList();
            ViewBag.depoidleri = db.Depolar.ToList();
        }
    }
}
