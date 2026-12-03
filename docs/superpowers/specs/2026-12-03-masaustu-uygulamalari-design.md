# Yapışkan Not ve Alışkanlık Takibi: Windows ve Linux uygulamaları

Tarih: 2026-12-03 · Durum: onaylandı (klasör adları İngilizce, test ortamı yok)

## Amaç ve neden

Plasma widget'ları yalnızca KDE Plasma 6'da çalışıyor. Windows ya da başka bir Linux masaüstü kullanan biri de aynı iki aracı GitHub'dan indirip kurabilsin; Obsidian'la uğraşmadan, kendi başına çalışsınlar.

Bu araçları normal programlardan ayıran şey, **pencere gibi değil masaüstüne yapışık bir parça gibi davranmaları**:

- görev çubuğunda ve Alt+Tab'da görünmezler,
- diğer pencerelerin altında, masaüstünün hemen üstünde dururlar,
- "masaüstünü göster" (Win+D, köşe düğmesi, Super+D) kullanıldığında gizlenmez, yerlerinde kalırlar,
- düzenleme kipi olmadan anında taşınır ve köşeden elle boyutlandırılırlar.

## Hedefler

1. **Yapışkan Not** uygulaması: Windows 10/11 ve Linux (x86_64).
2. **Alışkanlık Takibi** uygulaması: Windows 10/11 ve Linux (x86_64).
3. GNOME (Ubuntu'nun varsayılanı) için her uygulamaya bir **yardımcı GNOME eklentisi**: uygulamanın pencerelerini masaüstüne sabitler.
4. Kurulum dosyaları GitHub Releases'tan indirilir; GitHub Actions ile otomatik üretilir.
5. Arayüz Türkçe ve İngilizce; sistem diline göre seçilir (widget'lardaki metinlerin aynısı).
6. Obsidian isteğe bağlı: notlar ve alışkanlıklar `.md` dosyası olarak durur; klasör olarak bir Obsidian kasası seçilirse onunla birlikte çalışır (widget'lardaki davranışın aynısı).

## Hedef olmayanlar

- macOS, iOS, Android, ARM işlemciler.
- Kod imzalama (Windows ilk açılışta SmartScreen uyarısı gösterecek; README'de "Ek bilgi → Yine de çalıştır" anlatılır).
- Otomatik güncelleme, bulut eşitleme, makineler arası eşitleme.
- Not içinde Markdown önizleme / zengin metin (widget gibi düz metin düzenlenir).
- Birden fazla alışkanlık tablosu (uygulamada tek tablo).
- extensions.gnome.org'a yükleme (ilk sürümde eklenti zip olarak elle kurulur; sonradan yapılabilir).
- Plasma widget'larının kodunu değiştirmek. Widget'lar yalnızca yeni klasör düzenine taşınır.

## Kaçınılacaklar (çalışsa bile başarısızlık sayılır)

- Notun görev çubuğunda görünmesi ya da "masaüstünü göster"de kaybolması (Windows ve GNOME'da).
- Uygulamanın Obsidian olmadan çalışmaması.
- Depoya kişisel not/veri girmesi; commit'lerde Claude'un yazar/ortak yazar olarak görünmesi.
- Kurulumun terminal gerektirmesi (Windows'ta ve AppImage'da çift tıkla çalışmalı; GNOME eklentisi bunun tek istisnası).

## Seçilen yaklaşımlar

### GNOME'da masaüstüne sabitleme

Değerlendirilenler:

- **Uygulama + küçük yardımcı eklenti** (seçildi). Ubuntu'nun masaüstü simgeleri (DING) de böyle çalışıyor. Tek uygulama kodu her yerde çalışır; GNOME'a özel kısım küçük kalır.
- **Doğrudan GNOME eklentisi olarak widget'lar.** Masaüstüne en sıkı oturan yol, ama Plasma ve Windows'un yanında üçüncü bir kod demek ve GNOME her sürümde eklenti altyapısını değiştiriyor. Reddedildi.

Kullanıcı seçti: eklentinin bir kez kurulup oturumun yeniden açılması kabul.

### Uygulamanın yapım aracı (benim kararım)

- **Python + PySide6 (Qt 6, QML arayüz)** (seçildi). Widget'ların arayüzü zaten QML ve dosya mantığı zaten Python (`ht.py`, `not.py`), yani büyük kısmı taşınabilir. Qt, Windows'ta ve Linux'ta (X11 ve Wayland) çerçevesiz pencereyi işletim sisteminin kendi taşıma/boyutlandırmasıyla (`startSystemMove` / `startSystemResize`) anında hareket ettirebilir. Bedeli: uygulama başına yaklaşık 60–90 MB indirme.
- **Tauri (Rust + web arayüzü).** İndirme çok daha küçük (~10 MB), ama arayüz ve dosya mantığı baştan yazılır. Masaüstüne sabitleme işi yine aynı.
- **Electron.** Uygulama başına ~150 MB, arayüz baştan yazılır, bir kazancı yok. Reddedildi.

## Depo düzeni

Kullanıcı istedi: not uygulaması ve widget'ı bir klasörde, alışkanlık uygulaması ve widget'ı ayrı bir klasörde; klasör adları İngilizce.

```
sticky-notes/
  README.md
  plasma-widget/       ← şimdiki yapiskan-not/package (kod değişmez)
  app/                 ← PySide6 uygulaması + paketleme dosyaları
  gnome-extension/     ← yardımcı GNOME eklentisi
habit-tracker/
  README.md
  plasma-widget/       ← şimdiki aliskanlik-takibi/package (kod değişmez)
  app/
  gnome-extension/
.github/workflows/     ← sürüm derleme ve masaüstü testleri
install.sh             ← Plasma widget'larını kurar (yolları güncellenir)
README.md, README.tr.md, LICENSE
```

Widget kimlikleri (`org.karadag.yapiskan`, `org.karadag.aliskanlik`) değişmez; kurulu widget'lar etkilenmez.

Her klasör kendi içinde bağımsızdır: iki uygulama ortak kod paylaşmaz. Masaüstüne sabitleme modülü (~200 satır) iki uygulamada kopya olarak durur. Benim kararım; amaç, birinin yalnızca bir klasörü alıp kullanabilmesi.

Depo adı şimdilik `plasma-widgetlari` olarak kalır (artık tam uymuyor). İstenirse sonradan yeniden adlandırılır; GitHub eski bağlantıyı yönlendirir.

## Masaüstüne sabitleme: işletim sistemine göre

| Ortam | Nasıl | Beklenen davranış |
|---|---|---|
| Windows 10/11 | Çerçevesiz Qt "Tool" penceresi (görev çubuğunda yok). Win32 ile pencerenin sahibi masaüstü (Progman) yapılır ve en alta itilir; öne gelmeye çalışırsa yeniden en alta alınır. Rainmeter'ın "masaüstünde" kipiyle aynı yöntem. | Win+D, Win+M ve sağ alttaki "masaüstünü göster" düğmesi notları gizlemez. |
| GNOME (Wayland ve X11) | Yardımcı eklenti uygulamayı **kendisi başlatır** (Wayland'da pencereyi pencere listesinden gizleyebilmek için bu şart). Sonra pencereleri en altta tutar, tüm çalışma alanlarına sabitler, Alt+Tab'dan ve genel bakıştan gizler, Super+D ile küçültülürse geri açar. | Masaüstü simgeleri gibi davranır. |
| GNOME, eklenti kurulu değil | Uygulama normal başlar, Qt'nin "her zaman altta" ipucunu kullanır. | Çalışır ama pencere gibi davranır; ilk açılışta eklentiyi kurmayı öneren bir uyarı gösterir. |
| Diğer Linux masaüstleri (XFCE, Cinnamon, MATE; X11) | Qt "altta kal" + "görev çubuğunda gösterme" + "tüm çalışma alanlarında" ipuçları. | Elden gelenin en iyisi; davranış pencere yöneticisine göre değişir. |
| KDE Plasma | Uygulama çalışır, ama README Plasma kullanıcılarını widget'lara yönlendirir. | — |

Hedef GNOME sürümleri: 46 (Ubuntu 24.04) ve sonrası. Eklentinin kullandığı GNOME iç arayüzleri sürümden sürüme değişiyor; her desteklenen sürümde denenmeli.

## Yapışkan Not uygulaması

Widget'taki her şey aynen; farkları aşağıda.

- **Her not ayrı bir masaüstü parçası.** Üzerine gelince üst şeritte düğmeler: yeni not, çoğalt, renk (7 renk), ayarlar, sil (iki tıkla onay).
- **Taşıma ve boyutlandırma:** Üst şeritten (veya metin dışındaki boş kenardan) sürükleyince anında taşınır; sağ alt köşedeki tutamaçtan ve kenarlardan elle boyutlandırılır. Konum ve boyut hatırlanır.
- **Yazı boyutu:** Ctrl+tekerlek, Ctrl + / Ctrl −.
- **Depolama:** Her not bir `.md` dosyası; dosya adı ilk satırdan gelir. Kurallar `not.py`'deki gibi: Markdown işaretleri atılır, en fazla 50 karakter, çakışırsa " (2)" eklenir, boşsa "Not YYYY-AA-GG SS-DD-ss". Kaydetme 600 ms gecikmeli ve atomiktir, dosya izinleri korunur. Dışarıdan (Obsidian'dan) yapılan değişiklik 2 saniye içinde nota gelir.
- **Not klasörü:** Varsayılan olarak uygulamanın veri klasörü:
  - Windows: `%APPDATA%\karadag\sticky-notes\notes`
  - Linux: `~/.local/share/karadag-sticky-notes/notes`

  Ayarlardan başka bir klasör seçilebilir (ör. Obsidian kasasındaki `Notlar`). Klasör değişince açık notlar yeni klasöre yeni dosyalar olarak yazılır, eski dosyalara dokunulmaz.
- **Hangi dosyalar not olarak açılır:** Klasördeki her `.md` değil, yalnızca uygulamanın açtığı notlar. Not ↔ dosya bağlantısı, renk, konum, boyut ve yazı boyutu bir durum dosyasında (`durum.json`, ayar klasöründe) tutulur. Böylece klasör olarak bir Obsidian kasası seçilince masaüstü yüzlerce notla dolmaz.
- **Silme:** Not silinince dosyası çöpe gider: kasanın `.trash`'ine, yoksa sistemin çöp kutusuna (Windows'ta Geri Dönüşüm Kutusu).
- **Son not silinirse** yerine boş bir not açılır. Uygulamayı yönetecek başka bir pencere olmadığı için masaüstü hiç boş kalmaz.
- **Bağlı dosya dışarıdan silinir veya adı değişirse:** Not metnini korur ve bir sonraki düzenlemede dosyayı yeniden oluşturur (widget'taki bilinen sınırlamanın aynısı).
- **Tek kopya çalışır.** Uygulama zaten açıkken menüden yeniden başlatılırsa yeni bir not açılır.
- **Sistem tepsisi simgesi** (varsa): Yeni not, Ayarlar, Oturum açılınca başlat, Çıkış. Tepsisi olmayan masaüstlerinde (düz GNOME) bunların hepsine notun ayarlar düğmesinden de ulaşılır.
- **Oturum açılınca başlatma:** Varsayılan açık. Windows'ta kurulum programı ekler; Linux'ta uygulama `~/.config/autostart` girdisini kendisi yazar. GNOME'da eklenti etkinse bunu eklenti yapar ve uygulama kendi girdisini kullanmaz.

## Alışkanlık Takibi uygulaması

Widget'taki tablo aynen; farkları aşağıda.

- **Tek bir tablo, tek bir masaüstü parçası.** Taşınır ve boyutlandırılır, konum ve boyut hatırlanır.
- **Tablo:** Satırlar alışkanlıklar, sütunlar günler. Hücreye tıklayınca işaretlenir; bugün vurgulanır. Üstte ‹ / Bu hafta / › gezintisi var.
- **Düzenleme kalemi:** Gün ekleme/çıkarma; alışkanlık ekleme, yeniden adlandırma ve silme (iki tıkla onay).
- **Ayarlar:**
  - alışkanlık klasörü (varsayılan: uygulama veri klasörü),
  - Obsidian tablosu (isteğe bağlı `.md`/`.canvas`; tarih aralığı ona yansıtılır),
  - renk,
  - gün sayısı,
  - oturum açılınca başlat.
- **Dosya biçimi ve davranış:** Habit Tracker 21 biçimi ve `ht.py`'deki mantık (list, toggle, add, rename, delete, mirror) aynen modül olarak kullanılır. Dışarıdaki değişiklikler 5 saniye içinde görünür.
- **Sistem tepsisi, tek kopya ve başlangıç:** Not uygulamasındaki gibi.

## Dağıtım

- **Sürüm etiketi:** Her uygulamanın kendi etiketi var: `sticky-notes-v1.0.0`, `habit-tracker-v1.0.0`. Etiket gönderilince GitHub Actions derler ve sürüm sayfasına şunları koyar:
  - `StickyNotes-1.0.0-Setup.exe`: Inno Setup ile yapılır. Yönetici izni istemez, kullanıcıya kurar; Başlat menüsü kısayolu ve kaldırıcı ekler; "oturum açılınca başlat" seçeneği varsayılan olarak işaretlidir.
  - `StickyNotes-1.0.0-x86_64.AppImage`: Çift tıkla çalışır. Eski dağıtımlarda da çalışması için Ubuntu 22.04'te derlenir.
  - `sticky-notes@karadagabdi.github.io.zip`: GNOME eklentisi.
  - Alışkanlık Takibi için aynı üçlü.
- **Paketleme:** Uygulama PyInstaller ile paketlenir. Python 3.12 ve PySide6 6.8 veya sonrası.
- **Simgeler:** Basit, kendi çizdiğimiz SVG'ler: sarı not kâğıdı ve yeşil ızgara.
- **Sürüm yayınlama:** Dışarıya açık bir işlem. Her sürüm etiketi kullanıcı onay verdikten sonra gönderilir.
- **README'ler:** Kök ve her klasördeki README'ler iki dilde güncellenir. İçerikleri:
  - indirme bağlantıları,
  - Windows SmartScreen adımı,
  - AppImage'a çalıştırma izni verme,
  - GNOME eklentisini kurma (`gnome-extensions install …zip`, oturumu kapatıp açma, Uzantılar uygulamasından açma).

## Doğrulama

- **Bu makinede (Debian, Plasma Wayland):**
  - Uygulamanın dosya mantığı için otomatik testler (not dosyası adlandırma, kaydetme, çöp, alışkanlık işlemleri).
  - Uygulama Wayland ve X11 (XWayland) kipinde açılıp ekran görüntüsüyle denenir.
  - AppImage burada derlenip çalıştırılır.
- **GitHub Actions'ta:** Windows kurulum dosyası ve AppImage derlenir; derleme sonrası uygulamanın açılıp kapanabildiği kontrol edilir.
- **Kullanıcının test ortamı yok.** Bu yüzden masaüstü davranışı GitHub Actions'ın gerçek makinelerinde otomatik testlerle denenir (benim kararım):
  - **Windows (windows-latest):** Uygulama başlatılır, bir not açılır, sonra şunlar denetlenir:
    - pencerenin görev çubuğu penceresi olmadığı (WS_EX_TOOLWINDOW, sahibi masaüstü),
    - Win+D ve "tümünü küçült" gönderildikten sonra hâlâ görünür ve küçültülmemiş olduğu,
    - başka bir pencerenin altında kaldığı (z-sırası).

    Kanıt olarak ekran görüntüsü alınır.
  - **GNOME (ubuntu-24.04, GNOME 46):** `gnome-shell --headless` ile eklenti etkin bir oturum açılır. Eklentinin yalnızca test kipinde açılan bir D-Bus yöntemi pencere durumunu (en altta, yapışık, pencere listesinde yok, küçültülmemiş) bildirir. Super+D'ye denk gelen küçültme denendikten sonra yeniden kontrol edilir; ekran görüntüsü alınır.
  - **Daha yeni GNOME sürümleri** CI'da ayrıca denenemezse README'de "denenen sürümler" açıkça yazılır.
- **"Beta" etiketi:** Sürümler, gerçek kullanıcılardan geri bildirim gelene kadar GitHub'da "beta" (pre-release) olarak işaretlenir.

## Yapımcıya bırakılanlar

- Kod içi modül ayrımı, dosya adları, durum dosyasının tam şeması.
- GNOME eklentisinin her GNOME sürümündeki iç arayüz farklarını nasıl karşılayacağı.
- Windows'ta en altta tutmanın Win32 ayrıntıları; Windows 11 24H2'deki masaüstü yapısı değişikliğinin karşılanması.
- Testlerin ayrıntısı, CI dosyalarının yapısı.
