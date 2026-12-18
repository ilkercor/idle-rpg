# Geliştirme ve üretim standartları

**14 Aralık 2026 · IdleRPG v0.22.0.** K11 ile Godot 4.8 Stable, GDScript ve Compatibility seçildi. Çalıştırma yönergeleri [README](README.md) içinde.

## Motor karşılaştırması · 12 Aralık 2026

Çiftlikte değişen tarhlar, karakter ve iki kontrol modu var. Godot’un yerleşik AStarGrid2D sınıfı ve sahne yapısı bu ihtiyaçlara uyuyor. Aşağıdaki tablo kararın dayanağıdır.

| Konu | Godot 4 | Solar2D |
| --- | --- | --- |
| İlk çiftlik | [TileMapLayer](https://docs.godotengine.org/en/stable/tutorials/2d/using_tilemaps.html) ile araziyi katmanlara ayırıp editörde görebiliriz. [AStarGrid2D](https://docs.godotengine.org/en/stable/classes/class_astargrid2d.html) engelleri tanımlanan ızgarada rota hesaplar. | Lua ile hücre verisini ve harita çizimini kurup yol bulma için kendi çözümümüzü veya bir kütüphane kullanabiliriz. |
| AI ile geliştirme | [GDScript tipleri](https://docs.godotengine.org/en/stable/tutorials/scripting/gdscript/static_typing.html) bazı hataları erken yakalar. [Komut satırı](https://docs.godotengine.org/en/stable/tutorials/editor/command_line_tutorial.html) üzerinden pencere açmadan oyun kurallarını sınayabiliriz. | [Lua ve Simulator](https://solar2d.com/) ile kodu değiştirip sonucu hızla görebiliriz. |
| Android paketi | [Android SDK ve Java ayarları](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html) gerekir. | [Simulator ile standart Android derlemesinde](https://docs.coronalabs.com/guide/distribution/androidBuild/index.html) ayrıca Android SDK kurmak gerekmez. |
| Gelir modeli | [Resmî Google Play Billing eklentisi](https://docs.godotengine.org/en/stable/tutorials/platform/android/android_in_app_purchases.html) ve ödüllü reklamlar için [Poing Studios AdMob eklentisi](https://github.com/poingstudios/godot-admob-plugin) adaydır. | [Google Play Billing](https://docs.coronalabs.com/plugin/google-iap-billing/index.html) ve [AdMob](https://docs.coronalabs.com/plugin/admob/index.html) eklentileri mevcut. |

## Çiftlik · Ekim, envanter ve görevler

- **Sahne** — game/farm.tscn ile game/farm.gd karakteri, kamera sınırlarını ve etkileşimleri yönetir. Yatay 1280 × 720 referans görünüm geniş ekranlara uyarlanır. Henüz ekran başına ayrı bir mobil arayüz ölçeği seçilmedi.
- **Harita** — game/paths.gd içinde 16 piksel hücrelerle AStarGrid2D kullanılır. Tarhların ve kuyunun çevresi iki kontrol modunda aynı kurallarla kapalıdır. Ev, han ve kuyu ilk denemede sabit bir zeminin parçası. Düzenlenebilir araziye geçişte bunları ayrı sahnelere ayır.
- **Kontrol** — game/hud.gd dokunma, fare ve sanal çubuğu yönetir. Yürüyüş sırasında mod değişince hedef iptal edilir. Ekim ancak erişim mesafesinde yapılır.
- **Tarım** — game/beds.gd dört tarhta Sunroot ve Berrybean için farklı büyüme evreleri çizer. game/progress.gd yeni oyunda sırasıyla 6 ve 3 tohum verir. Hasat sonrası ilk etkileşim toprağı hazırlar. Tohum yalnızca ekim sırasında harcanır. Boş yuva ve hasat ürünü ekime izin vermez. İki türün de temel süresi 30 saniyedir. Tarla seviyesi her tarhta çoklu ürün olasılığını ve adet sınırını belirler. Büyüme yerel zaman damgasından hesaplanır. Çapalama ve sulama etkisi hasatta sıfırlanır.
- **Envanter** — counts tüm stoğu, slots dokuz kısayolu tutar. game/management.gd ortak arama ve aktarım ekranını çizer. ITEM_TAGS eşya sınıfını, ACCEPTS petin kabul ettiği sınıfları tanımlar. Son tohum harcandığında yuva boşalır. Yuva değişiminde seçim taşınan eşyayı izler. game/item_art.gd içindeki 16 × 16 piksel simgeler doğrudan GDScript ile üretildi. game/hand.gd aynı simgeleri karakterde gösterir. Normal yürüyüşte arkaya dönük karakterin elindeki eşya gizlenir. Eylem sırasında araç her yönde görünür.
- **Eylemler** — game/hand.gd içinde `play_action` eldeki görüntüyü geçici olarak değiştirir. Çapa sapından döner, sulama kabı eğilir ve damla bırakır. Ekimde paket, hasatta ürün gösterilir. Yeni eylem önceki gösterimi devralır. Bitince son seçili yuvaya dönülür. Eylem envanteri değiştirmez. Kılıç için aynı gösterim yolu hazırdır. Savaş henüz uygulanmadı.
- **Görevler** — Quests her açılışta etkin görevi seçer. Menü oyun açıldığında kapalıdır. First Helper ve Gear Up, First Steps ödendiğinde birlikte açılır. Pippo’nun ilk ekimi pippo_planted olarak kaydedilir. TARGETS eşikleri kayıt yüklenirken ve seviye değişirken kontrol edilir. Ödül ve son yükseltme aynı kayda yazılır. First Steps dört bağımsız hedefi gösterir. İki ekim, Berrybean seçimi ve her iki türün hasadı ayrı ayrı izlenir. Aynı türü iki kere toplamak son görevi bitirmez. Panel ve çubuk üzerindeki dokunuşlar dünyaya hareket komutu göndermez.
- **Ekonomi** — [game/economy.gd](game/economy.gd) etkin tutarları ve güç artışlarını tanımlar. [Ekonomi belgesi](04-Han-ve-Ekonomi.md) gelir ve gider kaynaklarını açıklar. Görev grubuna verilen sabit kimlik aynı zamanda ödeme anahtarıdır. Görevlerin sırasını değiştirmek ödeme anahtarını değiştirmez. Yeni gruplar eski grubun koşullarını genişletmemelidir.
- **Ekipman** — Oyuncu bir ekipmanın tek örneğine sahiptir. Gear yükseltilebilen altı eşyayı gösterir. Çapa ve sulama kabı sabit araçlardır ve Gear dışında kalır. Kask, göğüslük, eldiven ve bot sürekli kuşanılır. Savunma, kalkan ve dört zırh parçasının katkılarından hesaplanır. Onaydan sonra bakiye ve seviye birlikte yazılır. Kayıt başarısızsa yükseltme geri alınır.
- **Yuva** — game/progress.gd içindeki nest_action açma, günlük beslenme ve eğitim işlemlerini stok ve Gold ile birlikte kaydeder. fed_day son beslenme gününü tutar. Sıfır henüz beslenmediği anlamına gelir. worker atamayı, awake_worker o gün çalışan peti bulur. Çanta ve konum uyurken korunur. game/companion.gd karakterleri, görev efektlerini ve uyku animasyonunu çizer.
- **Kayıt** Geliştirme aşamasında yalnızca güncel kayıt biçimini destekle. Önce user://farm-v12.json, sonra aynı dosyanın .backup yedeği okunur. Sürüm ve veri doğrulaması yüklemeden önce yapılır. Yayına kadar eski test kayıtlarına özel dönüşüm veya iade kodu ekleme.
- **Görseller** — İlk sabah konseptinden AI ile türetilen game/art/meadow.png arka planda oyuncuyu ve tarhları içermez. game/art/ranger.png şeffaf 4 × 4 atlasında aşağı, sol, sağ ve yukarı yürüyüş için dörder kare bulunur. Kare sınırları farm.gd içinde belirlenir.

- **Zaman** — Gün uzunluğu 720 saniye. Uyku kayıt sırasında başarısız olursa saat, tarh ve yuva zamanları geri alınır.

Ev çizimi game/art/cabin.png dosyasında tutulur. Çizim değişirse cabin.gd içindeki yatak ve paspas alanlarını, cabin.gdshader içindeki pencere ve ışık konumlarını birlikte güncelle.

### Test kaydı

14 Aralık 2026 · v0.22.0. Godot 4.8 headless ile 16 grupta 1.078 kontrol geçti. `game/tests/inn.gd` içindeki 117 kontrol, salonda yürümeyi, masa ve tezgâh engellerini, iki giriş yöntemini, onay ve kayıt hatalarını, seviye sınırlarını, çevrimdışı ödemeleri ve dokuz seviyedeki müşteri akışını kapsar. `game/inn.gd` ödemeyi zaman damgası ve tamamlanmış servis oranıyla hesaplar. `game/inn_traffic.gd` yalnızca görsel trafiği yönetir. Han çalışanları çiftlik peti listesine eklenmez.

14 Aralık 2026 · Mendingpaw. Godot 4.8 ile 15 test grubunda 961 kontrol geçti. `game/tests/medic.gd` içindeki 43 kontrol ilk dönüşü, rapordan Support Pets ekranına geçişi, görev ödüllerini, geri yüklemeyi ve kayıt hatalarını kapsar. Revir süreleri `game/care.gd` içinde kalan tedavi miktarından hesaplanır. Besleme ve yükseltme sonrasında geçen süre korunur, bekleyenlerin yatak sırası yeniden hesaplanır. Mendingpaw shard bakiyesinin sıfır olması ödülün harcandığını gösterir. Kayıtta bu anahtarı silme.

14 Aralık 2026 · v0.21.0. Godot headless ile 908 kontrol geçti. Revirde tekli ve toplu tedavi, ücret onayı, hasta listesinin değişmesi ve kayıt hatasında geri alma sınandı. 29 tabela kontrolü iki ekran genişliğinde konumu, dokunmayı ve uzun çevirilere uyumu doğrular. Sahanın 50 kontrolü bir ila dokuz petin paylaşımını, tribünü, dönüşümlü ve eşli çalışmayı kapsar. Antrenman sahası için minderler, hareketli seçim, görev ve sefer durumları sınandı. Eski yumurta alanında serbest yürüyüş ve dışarıdaki yuva etkileşiminin kaldırılması sınandı. Yeni merkez girişine ve taşınan antrenman sahasına erişim de doğrulandı. Merkezin 66 kontrolü arasında beşli kuluçka, sıra, Toastuft hız bonusu, iki seferden altı yaralı, çevrimdışı ilerleme, kayıt hatası ve üretim sırasında sefer kısıtı var. Kapıya yürüyüş, bağımsız oda kaydı, koridorda hareket, paspastan çıkış ve joystick ile revir erişimi de sınanır.

14 Aralık 2026 · v0.20.0. Godot headless ile 730 kontrol geçti. Collection için 59 kontrol, altı yeteneği, çevrimdışı ödülleri, takım değişimini, kilit açmayı, önceki kayıtları ve kayıt hatasında geri almayı kapsar. Grafik penceresinde ve mobil cihazda görsel kontrol bekliyor.

14 Aralık 2026 · v0.19.0. Godot headless ile 648 kontrol geçti. Zindana ait 48 kontrol arasında dokunmatik giriş, sefer, iyileşme, 383. katta yenilgi ve tekrar, çevrimdışı ilerleme, kayıt hatasında geri alma ve tek seferlik ödeme var.

14 Aralık 2026 · v0.18.0. 593 kontrol geçti. Pet görevi, paralel ekipman görevi, önceki ekim, ödülün tek sefer ödenmesi ve kayıt hatası kontrol edildi.

14 Aralık 2026 · v0.17.0. Tek pet ekranı, otomatik çalışma, duraklatma, mama alım onayı ve başarısız kayıtta geri alma dahil 572 kontrol geçti.

14 Aralık 2026 · v0.16.0. Godot 4.8 ile 560 kontrol geçti. Tarla yükseltme onayı, maliyet, kayıt, verim sınırları, elle hasat ve Figgy kontrol edildi.

14 Aralık 2026 · Pazar sol sınıra taşındı. Karakter ve elindeki alet petlerin önünde çizilir. İki ticaret rotası ve çizim sırası dahil 539 kontrol geçti.

13 Aralık 2026 · v0.15.0. Godot 4.8 penceresiz çalışmada 536 kontrol geçti. Pazar için 39 kontrol arasında satış sınırı, bütçe, kayıt hatası, uyku, teslimat ve ekimden satışa tam döngü var.

13 Aralık 2026 · v0.14.1. Pet seviyesi yalnızca Gold ile alınan yükseltmelere bağlı. Figgy’nin ek ürün hesabı seviyeyi değiştirmez.

13 Aralık 2026 · v0.14.0. Godot 4.8 ile 494 kontrol geçti. Kuluçka sırasında görev değişimi, gün doğumu, kayıt yükleme ve başarısız kayıt sonrası geri alma test edildi.

13 Aralık 2026 · v0.13.1. Güncel kayıt ve yedek kurtarma dahil 476 kontrol geçti. Önceki test sürümlerinin dönüşüm kontrolleri kaldırıldı. Uyku çizimleri beş tür için incelendi.

13 Aralık 2026 · v0.13.0. Godot 4.8 penceresiz çalışmada 509 kontrol geçti. v11 ve önceki kayıtların petleri ilk geçiş gününde tok sayılır. Eski stoktaki satın alınmış yumurtalar geçmiş fiyat ve harcama sınırıyla iade edilir. Kullanılmamış ücretsiz yumurtalar kaldırılır. Tekrarsız kuluçkalar tamamlanabilir. Eski aynı tür petler, adlar, XP ve çantalar korunur.

13 Aralık 2026 · v0.12.0. Godot 4.8 penceresiz çalışmada 482 kontrol geçti. Figgy ve Miso ürünleri kendi çantalarında tutar. Miso’nun yol üzerindeki konumu kayda dahil edilir. Teslim alma ve bırakma sırasında kayıt başarısızsa stok değişimi geri alınır. v10 geçişinde bir ücretsiz Miso yumurtası eklenir.

13 Aralık 2026 · v0.11.0. Godot 4.8 penceresiz çalışmada 462 kontrol geçti. v9 geçişinde Toastuft’un görevi kaldırılır ve tohumları stoğa döner. Ad ve XP korunur. Pippo ve Figgy yumurtaları bir kez verilir. Otomatik hasat, ekim ve sulama tek kayıtta işlenir. Püskürtme ve toplama animasyonları kayıt yüklenirken tekrarlanmaz.

13 Aralık 2026 · v0.10.0. Godot 4.8 penceresiz çalışmada 437 kontrol geçti. v8 kayıtları boş pet çantalarıyla, görev atanmadan ve seviye 1 ile açılır. Fiziksel mobil cihazda görsel kontrol bekliyor.

13 Aralık 2026 · v0.9.0. Godot 4.8 penceresiz çalışmada 416 kontrol geçti. 25 yeni kontrol saat, aydınlatma, iki kontrol modunda ev, uyku ve kayıt davranışlarını kapsar. Cihazda görsel kontrol bekliyor.

13 Aralık 2026 · v0.8.1. Godot 4.8 penceresiz çalışmada 391 kontrol geçti. 11 yeni kontrol iki hareket modunda dost seçimini, rotanın iptalini, geçici kalpleri, besin tüketimini, yetişkinde tekrar besleme korumasını ve kaydı kapsar. Kalplerin görsel yerleşimi fiziksel cihazda incelenmedi.

13 Aralık 2026 · v0.8. Godot 4.8 penceresiz testlerinde 380 kontrol geçti. 33 yuva kontrolü iki erişim modunu, mağaza bağlantısını, yavru seçimini, ilk öğünü, adlandırmayı, zaman geçişini, yinelenen işlemleri, bonusları, kayıt hatasını ve v6 geçişini kapsar. Süre testlerinde saat değerleri simüle edilir. Fiziksel mobil cihazda klavye, animasyon ve dokunma denemesi bekliyor.

12 Aralık 2026 · v0.7.1. Farm Shop miktarları ürün bazında tutulur. All adedi değiştirir, tek başına işlem yapmaz. Düğmedeki toplam ve satın alma aynı adedi kullanır. Başarılı işlem kendi satırını sıfırlar. Bütçe düşerse karşılanamayan alış adetleri sınırlandırılır. Godot 4.8 penceresiz testlerinde 65 mağaza kontrolü dahil 347 kontrol geçti. Görsel cihaz incelemesi bekliyor.

12 Aralık 2026 · v0.7. Godot 4.8 penceresiz çalışmada 317 kontrol geçti. 16 görev kontrolü menü geçişlerini, önceden yapılan yükseltmeleri, tek seferlik ödülü ve yazma hatasında geri almayı kapsar.

12 Aralık 2026 · v0.6.1. Farm Shop açılışta Farm sekmesinde 1 adetle başlar. Sekme değişimi bekleyen onayı temizler. Tüm stok satışı yalnızca seçilen ürüne uygulanır ve ardından adet sıfırlanarak 1 olur. 35 mağaza kontrolü dahil 301 penceresiz kontrol geçti. Gerçek cihazda görsel kontrol bekliyor.

12 Aralık 2026 · v0.6. Shop işlemi stok ve bakiyeyi birlikte kaydeder. Yazma başarısızsa ikisi de geri alınır. Önceki sürümlerde bulunmayan yumurta stokları sıfırla başlar. Penceresiz testte 286 kontrol geçti. Fiziksel cihaz incelemesi bekliyor.

12 Aralık 2026 · v0.5.1, macOS, Godot 4.8. 266 penceresiz kontrol geçti. Önceki v5 kayıtlarında kalkan ücretsiz seviye 1 gelir. Seviye, savunma ve harcama yeniden yükleme sonrasında doğrulandı.

12 Aralık 2026 · v0.5, macOS ve Godot 4.8. Penceresiz çalışmada 55 çiftlik, 83 envanter ve 116 ekonomi kontrolü geçti. İki kontrol modunda eldeki araç, işlem sırasında seçim, Gear satırlarının sınırları, çapa iadesi, ayrı zırh seviyeleri ve savunma toplamı doğrulandı. Animasyonlar fiziksel cihazda görsel olarak sınanmadı.

12 Aralık 2026 · v0.4, macOS ve Godot 4.8. Penceresiz çalışmada 49 çiftlik, 83 envanter ve 66 ekonomi kontrolü geçti. İki kontrol modunda çapalama, tohum tüketimi, bir kez sulama, kesirli süre, geçmiş süre avantajları, seviye yükseltme ve dolu v3 envanterinden geçiş sınandı. Fiziksel Android cihazında görsel kontrol bekliyor.

12 Aralık 2026 · v0.3, macOS ve Godot 4.8. Penceresiz denemede 46 çiftlik, 81 envanter ve 46 ekonomi kontrolü geçti. Yeni kontrollerde v2 geçişi, kapalı görevlere ödeme, tekrar açılış, tek seferlik ödül, ücret onayı, yetersiz bakiye, kayıt hatasında geri alma, aynı ekipmanı tekrar yükseltme, tarım süreleri ve geçmiş işlem tutarları sınandı. Yeni arayüzün cihazda görsel incelemesi bekliyor.

12 Aralık 2026, Apple M4, macOS 26.4.1, Godot 4.8.stable.official.6b1d9928d. v0.2 için penceresiz iki testte toplam 127 doğrulama geçti. İlk 46 kontrolde 1280 × 720 ve 1600 × 720 görünüm, simüle dokunma, dört tarha erişim, hareket iptali, çift ekim, hasat, yeniden yükleme ve yedekten okuma sınandı. Diğer 81 kontrol yuvaları, fareyle sürüklemeyi, klavyeyi, eşzamanlı çubuk ve yuva dokunuşunu, yürürken tohum değiştirmeyi, stok tükenmesini, kapalı panelde ilerlemeyi ve v1 geçişini kapsar. Her iki test kendi geçici kaydını kullanır. Penceresiz oturumda sistem sertifika deposunu okuma uyarısı gözlendi. Bu denemede ağ işlemi yok.

Godot editörü projeyi içe aktardı. Grafik motoru Mac’te başlatıldı. Son oyun görüntüsü, gerçek Android dokunuşları ve performans henüz doğrulanmadı. Ödeme ve reklam eklentileri kurulmadı.

İçe aktarma ve testi proje kökünden tekrarlamak için

```sh
/Applications/Godot.app/Contents/MacOS/Godot --headless --path game --import
/Applications/Godot.app/Contents/MacOS/Godot --headless --path game --script res://tests/smoke.gd
/Applications/Godot.app/Contents/MacOS/Godot --headless --path game --script res://tests/inventory.gd
/Applications/Godot.app/Contents/MacOS/Godot --headless --path game --script res://tests/economy.gd
/Applications/Godot.app/Contents/MacOS/Godot --headless --path game --script res://tests/shop.gd
/Applications/Godot.app/Contents/MacOS/Godot --headless --path game --script res://tests/nest.gd
/Applications/Godot.app/Contents/MacOS/Godot --headless --path game --script res://tests/pet.gd
/Applications/Godot.app/Contents/MacOS/Godot --headless --path game --script res://tests/yard.gd
/Applications/Godot.app/Contents/MacOS/Godot --headless --path game --script res://tests/signs.gd
/Applications/Godot.app/Contents/MacOS/Godot --headless --path game --script res://tests/home.gd
/Applications/Godot.app/Contents/MacOS/Godot --headless --path game --script res://tests/quests.gd
```

## Tasarım kayıtları

- Her görüşmede kesinleşen kararları [karar günlüğüne](01-Kararlar.md) tarih ve gerekçeyle ekle. Değişen kararın önceki kaydını koru ve güncel karara işaret et.
- Konuya ait ayrıntıyı tek belgede tut. Diğer belgeler oraya bağlansın. Çelişki varsa son onaylı kararı esas al.
- Denge sayıları ve örnek adlar deneme değeridir. Test sonucu yazarken cihazı, koşulu, ölçümü ve tarihi kaydet. Tahmini ölçüm gibi aktarma.
- Rakip gözlemlerinde doğrudan kaynak bağlantısı ve inceleme tarihi bulunsun. Yayıncı açıklaması, oyuncu yorumu ve kendi değerlendirmemiz ayrı yazılsın.
- Tasarım tartışmaları Türkçe, oyuncunun gördüğü metinler ABD İngilizcesi. Her yeni oyuncu terimine tek İngilizce karşılık seç.

## Godot ve GDScript ile çalışma biçimi

- Oyun kuralları, ekranlar ve cihaz hizmetlerini ayır. Hasat, besleme ve sefer hesapları ekrana girmeden sınanabilsin. Ekranın yeniden açılması kazancı tekrar vermesin.
- Yaratıklar, ürünler, tarifler ve karşılaşmalar sabit kimlikler kullansın. Denge değerlerini içerik tanımlarında, çevrilebilir metinleri ayrı bir dil kaynağında tut. Görünen ad değiştiğinde eski kayıt çalışsın.
- GDScript dosya ve değişkenlerinde tutarlı İngilizce adlar ve açık tipler kullan. Değişkenleri mümkün olduğunca yerel tut. Ekran kapanınca ona ait zamanlayıcıları ve olay dinleyicilerini kaldır.
- Her oyun kaydı sürüm taşısın. Güncel kaydı yeniden açma ve yedekten kurtarma sınansın. Ödül ve kaynak tüketimi tek işlem olarak kaydedilsin.
- Üretim hesabını animasyon karelerinden ayır. Arka plana geçiş, kapanma ve yeniden açılmada tek zaman hesabı kullan. Saat geri alındığında negatif kazanç veya kaynak kaybı oluşmasın.
- Android ilk doğrulama platformu. Farklı ekran oranları, güvenli alanlar, geri hareketi ve düşük performanslı bir cihaz test edilsin. iOS için platforma özgü hizmetler ayrılabilsin. Cihaz hedefleri ve eklentiler henüz seçilmedi.

## AI ile üretim

Her içerik için kaynak istemi, kullanılan model veya araç bilgisi mevcutsa sürümü, referansların kaynağı, inceleme sonucu ve kabul edilen sürümü kaydet. Karakterin farklı açılarında renk, ölçek ve ayırt edici işaretleri aynı tasarım sayfasıyla karşılaştır. Önce bir yaratığın tam hareket setini doğrula. Ardından tür sayısını artır.

Kod üretimi başladığında her değişikliğin amaçladığı oyuncu davranışını ve test sonucunu yaz. Satın alma ve reklam sağlayıcılarını seçmeden önce güncel resmî belgeleri ayrıca doğrula.

## İleriki bölümlerde sınanacak durumlar

| Durum | Beklenen sonuç |
| --- | --- |
| Aynı yaratık iki işe çağrılır | Oyuncu mevcut işin nasıl etkileneceğini görür. Aynı süre için iki ödül oluşmaz. |
| Oyuncu tüm ürününü satar | Ücretsiz şekilde yeniden ekim yapabilir ve temel sefere çıkabilir. |
| Uygulama ödül alınırken kapanır | Tekrar açıldığında ödül tam bir kez hesaba geçer. |
| Bir saati açık ve kapalı geçiren iki özdeş çiftlik | Oyuncu müdahalesi ve rastgele sonuçlar sabitlendiğinde aynı kaynak sonucunu verir. |
| Reklam yüklenemez veya satın alma iptal edilir | Temel ödül korunur. Oyuncu oyuna dönebilir. |
| Kayıt yeni sürüme taşınır | Yaratık adları, gelişim, açık katlar ve kazanılmış haklar korunur. |
