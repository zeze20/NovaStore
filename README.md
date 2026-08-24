# NovaStore E-Ticaret Veri Yönetim Sistemi
**Veri Tabanı Mimarisi, T-SQL Kod Kütüphanesi ve Teknik Rapor Paketi**

Bu paket, NovaStore E-Ticaret Veri Yönetim Sistemi projesinin tüm gereksinimlerini karşılayan eksiksiz kaynak kodlarını, ilişkisel varlık modelini ve teknik dokümantasyonunu içermektedir.

---

### Paket İçeriği

1. **`EmreIlksoz_NovaStore_Proje.sql`**:
   - BÖLÜM 1: Veri Tabanı ve Tablo Tasarımı (DDL - PK, FK, Constraints, Defaults, Check).
   - BÖLÜM 2: Transaksiyonel Dummy Data Girişi (DML - INSERT, TRY...CATCH).
   - BÖLÜM 3: Kurumsal Raporlama ve DQL Analizleri (Görev 1-6).
   - BÖLÜM 4: `WITH SCHEMABINDING` View (`vw_SiparisOzet`) ve `BACKUP DATABASE` komutu.
   - BÖLÜM 5: Foreign Key İndeksleme Stratejisi.

2. **`EmreIlksoz_NovaStore_Proje.docx`**:
   - Markdown tarzı kod kutuları ile zenginleştirilmiş kurumsal proje raporu.
   - Her DQL sorgusunun analiz açıklamaları ve sonuç ızgara tabloları.
   - ER Diyagramı ve normalizasyon (3NF) açıklamaları.

3. **`EmreIlksoz_NovaStore_Proje.png`**:
   - Categories, Products, Customers, Orders ve OrderDetails tablolarının ilişkisel (PK-FK) bütünlüğünü gösteren yüksek çözünürlüklü ER Diyagramı.

---

### Kurulum ve Çalıştırma Talimatı

1. SQL Server Management Studio (SSMS) uygulamasını açınız.
2. `EmreIlksoz_NovaStore_Proje.sql` dosyasını SSMS ortamına aktarınız.
3. `F5` (Execute) tuşuna basarak scripti tek seferde çalıştırınız.
4. Yedekleme komutunun çalışabilmesi için `C:\Yedek` klasörünün mevcut olduğundan emin olunuz.
