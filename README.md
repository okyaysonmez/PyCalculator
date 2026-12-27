# PyCalculator (iPhone Calculator — Flutter + Codemagic)

Apple iPhone (iOS 18) görünümünde, sade **4 işlem** hesap makinesi.

## Özellikler
- **Apple iPhone (iOS 18) Tasarımı:** Saf siyah OLED arka plan, üstte gri işlem satırı (`38,670÷50,000`), altta büyük beyaz sonuç (`0.7734`) ve 5×4 yuvarlak tuş takımı.
- **Sade Arayüz:** Sol üstteki geçmiş (saat) ikonu, sağ üstteki hesap makinesi/bilimsel mod ikonu ve yatay bilimsel görünüm **yoktur** (dikey moda kilitlidir).
- **Tam 4 İşlem & Tuş Özellikleri:**
  - Toplama (`+`), Çıkarma (`−`), Çarpma (`×`), Bölme (`÷`) ve işlem önceliği (PEMDAS)
  - Geri Silme (Backspace), Tümünü Temizle (`AC`), Yüzde (`%`), İşaret Değiştirme (`+/−`), Ondalık (`.`) ve Eşittir (`=`)
  - Ardışık `=` ile son işlemi tekrarlama, binlik virgül ayırıcı (`38,670`), sıfıra bölme hata koruması (`Error`)
  - iPhone dokunsal titreşim geri bildirimi (`HapticFeedback`) ve dokunma animasyonları

## Proje Yapısı
- `lib/main.dart` — Uygulama giriş noktası ve dikey mod kilidi
- `lib/engine/calculator_engine.dart` — Hesaplama motoru (4 işlem, `%`, `+/−`, backspace, `AC`)
- `lib/ui/calculator_screen.dart` — iPhone ekran ve 5×4 tuş takımı düzeni
- `lib/ui/calculator_button.dart` — Yuvarlak iOS butonları ve özel `+/−` ikonu
- `lib/theme/ios_calculator_theme.dart` — iOS 18 renk paleti
- `test/` — Birim ve arayüz testleri
- `VERSION` & `lib/version.dart` & `CHANGELOG.md` — Uygulama sürüm bilgisi (`1.0.0`)
- `scripts/configure_ios.sh` — Codemagic üzerinde iOS proje yapısını ve `Info.plist` ayarlarını otomatik hazırlar
- `codemagic.yaml` — Codemagic CI/CD iOS derleme ve TestFlight yayın yapılandırması

## Codemagic ile iPhone İçin Derleme
1. Bu projeyi GitHub'daki `PyCalculator` reponuza gönderin (`git push`).
2. [Codemagic](https://codemagic.io) hesabınıza giriş yapın ve **Add application → GitHub → `PyCalculator`** reposunu seçin.
3. Proje türü olarak **Flutter App (via `codemagic.yaml`)** seçeneğini kullanın.
4. İki hazır workflow'dan birini çalıştırın:
   - **`ios-unsigned-build`**: Apple Developer hesabı bağlamadan hemen çalışır; analiz, test ve imzasız `.ipa` çıktısı üretir.
   - **`ios-appstore-release`**: Codemagic → *Teams → Integrations → App Store Connect* bölümüne Apple Developer API anahtarınızı `codemagic` adıyla ekledikten sonra gerçek iPhone için imzalı `.ipa` derleyip **TestFlight**'a yükler.
