<div align="center">
  <img src="android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png" width="128" alt="Yedi Bilge uygulama simgesi">
  <h1>Yedi Bilge</h1>
  <p><b>Türkçe</b> · <a href="README.en.md">English</a></p>
</div>

İstediğin her konuyu seviye seviye, oynayarak öğrenmeni sağlayan Android ve Linux uygulaması.
Konuyu sen seçersin, içeriği bir yapay zekâ **kalıba** göre üretir, Yedi Bilge de onu oyuna çevirir.

<p align="center">
  <img src="fastlane/metadata/android/en-US/images/phoneScreenshots/1.png" width="180" alt="Öğren yolu ve Tarçın">
  <img src="fastlane/metadata/android/en-US/images/phoneScreenshots/2.png" width="180" alt="Kurs oluşturma ekranı">
  <img src="fastlane/metadata/android/en-US/images/phoneScreenshots/4.png" width="180" alt="Profil ekranı ve Puhu">
</p>

## Özellikler

<img align="right" width="89" src="docs/images/puhu.png" alt="Puhu kitap okuyor">

- Her konuda, kendi seviyene göre kurs.
- Kursu istediğin yapay zekâ sohbetine kalıpla yazdırırsın ya da kendi API anahtarınla uygulamada doğrudan üretirsin.
- Çoktan seçmeli, doğru-yanlış, boşluk doldurma, eşleştirme, sıralama gibi 10 soru türü, bilgi ve ezber kartları; formül, grafik ve sesli okuma desteği.
- Android'de sesli okuma telefonun ses motorunu kullanır; Google'ın ses motoru olmayan telefonlarda doğal ses için F-Droid'den SherpaTTS gibi özgür bir ses motoru kurulabilir.
- Seviyeler, XP, seri, rozetler ve bildiğin üniteleri sınavla atlama.
- Aralıklı tekrar: zamanı gelen sorular ve yanlışların günlük tekrarda yeniden karşına çıkar.
- Dersler internetsiz çalışır; hesap, reklam ve takip yok.
- Türkçe ve İngilizce arayüz, açık ve koyu tema.
- Kursları tek dosya ya da paket olarak paylaşma.

<br clear="right">

## Kurs oluşturma

<img align="right" width="130" src="docs/images/sekiz.png" alt="Sekiz deney tüpüne bakıyor">

1. Konuyu ve seviyeni yaz.
2. Kalıbı kopyalayıp istediğin yapay zekâ sohbetine yapıştır ya da API anahtarınla doğrudan üret.
3. Çıktıyı Yedi Bilge'ye yapıştır.

<br clear="right">

## Ekip

Yedi Bilge'de yedi kişilik bir maskot ekibi var. İlk açılışta yol arkadaşını seçersin, üniteleri sırayla onlar sunar.

| <img src="docs/images/puhu.png" height="90" alt="Puhu"><br>Puhu | <img src="docs/images/tarcin.png" height="90" alt="Tarçın"><br>Tarçın | <img src="docs/images/zifir.png" height="90" alt="Zifir"><br>Zifir | <img src="docs/images/tosbi.png" height="90" alt="Tosbi"><br>Tosbi | <img src="docs/images/pasa.png" height="90" alt="Paşa"><br>Paşa | <img src="docs/images/sekiz.png" height="90" alt="Sekiz"><br>Sekiz | <img src="docs/images/dalga.png" height="90" alt="Dalga"><br>Dalga |
| :-: | :-: | :-: | :-: | :-: | :-: | :-: |

## Adı nereden geliyor?

Uygulamanın yedi maskotu, ona adını veren yedi bilgedir. Ad, Osmanlıca bir tamlama gibi okununca *yed-i bilge*, yani "bilgenin eli" anlamına da gelir: bilgi, bilgenin elinden öğrenilir.

## Kurs paylaşma

<img align="right" width="105" src="docs/images/tarcin.png" alt="Tarçın dürbünle bakıyor">

Kurs tek bir `.bilge.json` dosyası olarak paylaşılır. Alan kişi dosyaya dokununca Yedi Bilge açılıp eklemeyi sorar. Dışarıdan gelen içerik hiçbir zaman kod olarak çalıştırılmaz.

<br clear="right">

## Kaynaktan derleme

Uygulamayı derlemek ve çalıştırmak için Flutter gereklidir.

```sh
flutter pub get
flutter run
flutter build apk --release
flutter build linux --release
```

Linux'ta sesli okuma: AppImage içinde Piper motoru gelir; sesli okuma uygulama içinden (Profil › Doğal sesler) indirilen Piper doğal sesleriyle yapılır, sesi indirilmemiş dillerde dinleme adımları atlanabilir. Üçüncü taraf lisansları AppImage içinde `usr/share/doc/bilge/` altındadır.

Linux için tek dosya AppImage üretmek için (`cmake` ve `appimagetool` gerekir):

```sh
./linux/packaging/build-appimage.sh
```

## Lisans

© 2026 Murat Boy

Yedi Bilge özgür yazılımdır: GNU Genel Kamu Lisansı'nın 3. sürümü ya da istersen daha sonraki bir sürümü (GPL-3.0-or-later) koşullarıyla kullanabilir, değiştirebilir ve dağıtabilirsin. Hiçbir garanti verilmez; ayrıntılar [LICENSE](LICENSE) dosyasında.

Nunito yazı tipleri SIL Open Font License 1.1 ile dağıtılır: [assets/fonts/OFL.txt](assets/fonts/OFL.txt).

## Geliştirme notu

Yedi Bilge, yapay zekâ kodlama araçlarının yardımıyla geliştirildi. Kodun, testlerin, belgelerin ve paketleme betiklerinin büyük bölümü bu araçlarla yazıldı; tasarım kararları, inceleme ve cihaz testleri bana ait.
