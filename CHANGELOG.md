# Changelog

## [1.0.3] - 2026-12-27
- Apple `ITMS-90129` uyarısı düzeltildi: iOS `CFBundleDisplayName` ve `CFBundleName` değerleri `Simple PyCalculator` olarak güncellendi.

## [1.0.2] - 2026-12-27
- Özel 1024×1024 iOS uygulama ikonu (`assets/icon/app_icon.png`) oluşturuldu ve Codemagic iOS derlemesine otomatik gömülmesi eklendi.
- `ITSAppUsesNonExemptEncryption = false` eklendi (TestFlight ihracat uyumluluğu adımı otomatik geçilir).
- App Store Connect için gizlilik politikası (`PRIVACY_POLICY.md`) eklendi.

## [1.0.1] - 2026-12-27
- Flutter 3.47+ `flutter analyze` uyumluluğu düzeltildi (`deprecated_member_use` ve gereksiz import temizliği).

## [1.0.0] - 2026-12-27
- Apple iPhone (iOS 18) tasarımlı 4 işlem hesap makinesi oluşturuldu.
- 5×4 yuvarlak tuş takımı: Backspace, `AC`, `%`, `÷`, `7–9`, `×`, `4–6`, `−`, `1–3`, `+`, `+/−`, `0`, `.`, `=`.
- Sol üstteki geçmiş (saat) ve sağ üstteki bilimsel mod butonları olmadan sade dikey mod tasarımı.
- İşlem önceliği (PEMDAS), binlik virgül ayırıcı, ardışık `=` tekrarı ve sıfıra bölme koruması eklendi.
- Birim ve widget testleri (`test/`) ile Codemagic iOS derleme/TestFlight yapılandırması (`codemagic.yaml`) eklendi.
