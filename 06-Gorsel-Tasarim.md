# Görsel tasarım dili

**Kesin yön** — Kaliteli 2D pixel art. Tüm görsel ve animasyon üretimi AI ile yapılacak.  
**İlk sanat yönetimi önerisi** — Sıcak bir çiftlik, serin bir yeraltı dünyası ve ikisini bağlayan kehribar renkli fenerler. Bu belge bir görsel üretim planıdır.

## Menü tasarım dili · 18 Aralık 2026

Dungeon, bundan sonra yenilenecek ekranlar için ilk uygulama. [Onaylanan konsept çizimine bak](docs/dungeon-concept.png). Yeni bir menüye geçerken o mekâna ait bir nesne seç. Dungeon’da takım listesi bir gezginin defterinde, savaş düzeni ise mağaranın içinde görünür. Mağazada fiyatlar tezgâha asılı etiketlerde, handa masa yükseltmeleri bir kat planında gösterilebilir.

- **Yerleşim.** Yatay ekranda sol üçte biri seçime, kalan alanı seçimin sonucuna ayır. Defterdeki satırları ince kesik çizgilerle ayır. Ekran adını, altını ve ilgisiz kısayolları tepede tekrarlama.
- **Malzeme ve renk.** Sıcak parşömen üzerinde koyu kahverengi mürekkep (`#372225`), serin mağara üzerinde gölgeli krem yazı kullan. Hareketli veya açık renkli zeminde kısa metinlerin arkasını lacivertle koyulaştır. Kehribar ışığı fenerler ve dikkat isteyen küçük ayrıntılar için sakla.
- **Eylemler.** Sağ alttaki yapraklı yeşil düğme oyuncunun sıradaki işini söyler. Sayfa, kat, geri dönüş ve kapatma için ahşap düğmeler kullan. Renkle verilen bilgiyi simge, sayı veya kısa bir fiille de anlat.
- **Yazı.** Etiketleri görsele gömme. Ad, seviye, maliyet ve sayaçlar oyun verisinden çizilir. [Piksel yazı tipi](game/pixel_type.gd) küçük harfleri korur. Eksik karakterlerde satırın tamamı Godot yazı tipine geçer. Başlık en büyük, eylem ikinci, açıklama en küçük ölçüde okunmalı.
- **İlk kullanım.** Hazır takım yoksa ilk uygun peti vurgula ve boş platformları artı işaretiyle göster. Yumurta, yem veya iyileşme gerekiyorsa yalnızca sıradaki adımı açıkla. Dokunarak seçim ve sürükleyerek yerleştirme aynı sırayı üretmeli.
- **Hareket.** Fener ışığı, su akışı ve küçük ışık parçacıkları sahneyi canlı tutar. Yazılar, düğmeler ve bırakma hedefleri sabit kalır.

### Dungeon uygulama notları

![Takım yerleşiminin oyun çizim komutlarından oluşturulan önizlemesi](docs/dungeon-preview.png)

[Menü kodu](game/dungeon_menu.gd) 968 × 536 birimlik alanda [defteri](game/art/dungeon/journal.png), [bölge çizimlerini](game/art/dungeon/regions.png) ve [düğmeleri](game/art/dungeon/controls.png) birleştirir. Petler, düşman, can ve sıra bilgisi ayrı çizilir. Yeni görsel hazırlarken üç petin ayak noktalarını ve düşmanın platformunu koru. Bırakma alanları aynı ayak noktalarından hesaplanır.

[Bölge sırası](game/expedition.gd) görselde soldan sağa, yukarıdan aşağıya Mossy Caverns, Sunken Ruins, Crystal Depths, Ember Hollow, Frozen Abyss ve Forgotten Kingdom şeklindedir. Her 50 katta sahne değişir. Altı bölge tamamlanınca döngü yeniden başlar.

Her güncellemede küçük yatay ekranda ilk açılışı, tam takımı, sürüklemeyi, en uzun bölge adını, savaş sırasındaki can değerlerini ve dönüş raporunu kontrol et. Yeni ekranlara geçtikçe bu belgeye uygulama örneklerini ekle.

## Dikey ve yatay ekran karşılaştırması

**12 Aralık 2026 · K08 · Yatay ekran (Landscape).** İlk Android sürümünde çiftlik, han, zindan ve menüler yatay tasarlanacak. Tap to Move ve Joystick aynı yatay düzeni kullanacak. İki başparmak alt köşelerdeyken tarhlar, yaratıklar ve gidilecek bina görünür kalmalı.

| Oyuncunun yaptığı iş | Dikey ekran | Yatay ekran |
| --- | --- | --- |
| Çevrimdışı kazancı alıp ekibi yeniden gönderme | Ana eylemleri alta toplamak ve telefonu tek elle kullanmak kolay. | Telefonu çevirmek kısa bir ziyaret için ek adım. Dönüş özetinden doğrudan tekrar sefer başlatılabilmeli. |
| Çiftliği kontrol etme | Kuyuyu, tarhları ve hanı aşağıdan yukarı uzanan bir yol boyunca dizebiliriz. Yan yana yayılan alanlar için kamerayı kaydırmak gerekebilir. | Han, tarhlar ve mağara yolu aynı ölçekte yan yana sığabilir. Yukarı ve aşağı görüş azalır. |
| Tap to Move ile hasat | Alt yarıdaki hedeflere tek elle ulaşmak kolay. | Yan yana daha çok tarh görünür. Uzak köşelere erişmek için ikinci el gerekebilir. |
| Joystick ile yürüme | İki başparmak dar alt şeritteki yakın hedefleri örtebilir. | Joystick ve eylem düğmesi köşelere ayrılır. Arada karakteri ve seçili tarhı izlemek için yer kalır. |
| Handa tarif seçme | Uzun tarif listesinde aynı anda daha fazla satır görünür. | Sipariş ve malzeme stoğu yan yana karşılaştırılabilir. Uzun listeler daha çok kaydırma gerektirir. |
| Otomatik zindan savaşı | Ekip ve rakipleri üst üste yerleştirmek için uygun. | Önerilen yandan görünümde kahraman, iki yaratık ve rakipler arasındaki hareketi izlemek kolaylaşır. |

**Kısa ziyaretleri koruyalım.** Oyuncu dönüş özetinden kazancı alıp aynı ekibi aynı kata yeniden gönderebilsin. Bunun için kahramanı mağaraya kadar yürütmek gerekmesin.

**İlk sürümde sınanacak işler.** Yatay ekranda iki kontrol moduyla da kazancı alıp yeniden sefere çıkmayı, ürün toplayıp hana gitmeyi ve sipariş hazırlamayı deneyelim. Süreyi, yanlış dokunuşları ve görünmeyen hedefleri kaydedelim. Henüz cihaz testi yapılmadı.

### İleride değerlendirilecek fikir · Dikey hızlı işlemler

Oyuncu telefonu dik tutarken çevrimdışı kazancını alabilir, yemliği doldurabilir veya ekibini son sefere tekrar gönderebilir. Bu işlemleri tek bir isteğe bağlı menüde toplamak, kısa ziyaretler için tüm çiftliği dikey düzene uyarlama ihtiyacını azaltabilir. Hangi işlemlerin sunulacağı ve menünün nasıl açılacağı henüz kararlaştırılmadı.

## Yatay ekran için ilk sahne önerisi

**Solda ev ve han.** İki kapılı öneride aynı çatının altında küçük bir ev bölümü ve yüksek tavanlı bir salon var. Evin çiçekli, tek kanatlı kapısı tarhlara bakıyor. Penceresi aydınlık. Yol tarafındaki geniş çift kanatlı han kapısı tahtalarla kapatılmış. Üstündeki ay tabelası eğri duruyor. İki girişin arasına bir pencere genişliğinde boşluk bırakalım. Her kapıya ayrı patika ulaşsın.

**Bina tabelaları.** INN, PET CENTER, SHOP ve DUNGEON aynı yazısız ahşap levhayı kullanır. game/art/roof_sign.png içindeki altın kenarlar ve ayaklar sabit kalırken levhanın ortası bina genişliğine uyarlanır. game/map_signs.gd metinleri Godot üzerinden çevirir. Tabelalar ayaklarının ortası sabit tutularak %80 ölçekte çizilir. Pet Center levhası 168 dünya pikseli genişliğindedir. Tabelaya dokunmak da binanın etkileşimini başlatır.

**Pet Center.** Hanın sağında küçük bir boşluktan sonra turkuaz çatılı, altın pati armalı bina bulunur. Antrenman sahası çiftliğin sağ altındadır. İçeri girildiğinde ayrı bir oda açılır. Solda kuluçka ve sepet, üst ortada shard üretimi, sağda revir yer alır. Alt ortadaki pati desenli paspas çıkıştır. Oda ve dış cephe için sırasıyla game/art/clinic_room.png ve game/art/clinic.png kullanılır.

**Ortada avlu.** Evden çıkınca dört küçük tarh ve kuyu görünür. Tarhların sağındaki çimenlik boş kalır. Sulama görevi atanırsa Dewbun burada su damlalarını toprağa silkeler. Alt köşelerde kontrol düğmelerinin altında kalabilecek alanlara çimen ve küçük taşlar yerleştirelim.

**Sağ altta antrenman sahası, sağ üstte açık zindan (K09).** Saha bağımsız game/art/training_yard.png görselini kullanır. Üç turkuaz minder arka çit boyunca dizilir. Pati armasının iki yanındaki ahşap tribüne üçer pet oturur. Öndeki kumlukta en fazla üç pet çalışır. Mağaranın iki feneri ilk karede yansın. Avludan mağaraya uzanan patikada inşaat malzemesi veya kilit olmasın.

**İlerlemeyi aynı kadrajda gösterelim.** Takım ön kapıdan ayrılır ve zindana yürür. Üçüncü kattaki yol bekçisi geçildiğinde hanın tahtaları sökülür, tabela düzelir, salonun ışıkları yanar. İlk gezgin büyük kapıya yürür. Evin ışığı ve çiçekli kapısı baştan beri aynı kalır.

## Çiftlik kamerası için ilk tercih · Klasik 2D

**12 Aralık 2026 · Konsept değerlendirmesi.** İlk görseldeki hafif yukarıdan bakışı ve kare ızgarayı temel alalım. İzometrik açı özellikle hanın yan cephesine hacim katıyor. İki görselde de çiftliğin sıcak atmosferi ve yaratıkların karakteri korunduğu için bu farkın ek üretim işine değmeyeceğini düşünüyoruz. Maliyet farkı henüz ölçülmedi.

| Aday | Güçlü yanı | Kontrol edilecek risk |
| --- | --- | --- |
| Hafif yukarıdan, kare ızgaralı 2D | Tarhlar net seçilir. Yüzler ve binaların önü aynı karede okunur. | Düz bir pano hissi oluşabilir. Katmanlı bitkiler ve gölgelerle derinlik denenecek. |
| İzometrik 2D | Binanın hacmi ve küçük maket görünümü güçlenir. | Binaların arkasında kalan hedefler ve ayrı üretilen parçaların çapraz kenarlarını hizalama işi. |

**Üretimde beklenen avantaj.** Ayrı üretilen çitleri, yolları ve tarhları yatay ve dikey kenarlardan birleştirmek daha kolay olabilir. Ekrandaki bir dokunuşu tarla hücresine çevirmek için kare ızgarada satır ve sütun hesabı yeterli. Karakterin kaç yöne animasyon gerektirdiğini hareket tasarımı belirleyecek.

**İlk görsel deneme için öneri.** Aynı çit ve yol parçalarını farklı uzunluklarda birleştirip ek yerlerini kontrol edelim. Hanın saçak gölgesi, ön plandaki çalılar ve Dewbun’ın toprağa düşen gölgesiyle derinliği koruyalım. Zindan savaşlarında yandan sabit kamera ayrıca değerlendirilecek.

## Palet denemesi

| Kullanım | Renk | Uygulama |
| --- | --- | --- |
| Ana kontur | `#30263D` | Dış çizgiler, gölge ve koyu yazı |
| Krem | `#FFF0CF` | Açık metin, tarif kartı zemini |
| Yaprak | `#81B65B` | Tarla ve olgun bitki |
| Kiremit | `#B85B42` | Han çatısı, toprak kaplar |
| Fener | `#FFC35A` | Sıcak ışık, görev tamamlanma anı |
| Su | `#63D4CB` | Dewbun, kuyu ve su hareketleri |
| Mağara | `#414070` | Zindanın arka planı |
| Mantar | `#C59AF7` | Mooncap üzerindeki noktalar ve çorbadaki dilimler |

Her ortamda bir baskın renk ve bir vurgu kullan. Tıklanabilen nesneler şekil veya hareketle de anlaşılmalı. Olgun üründe başak yukarı kalksın, susuz üründe toprak çatlasın. Renk tek başına bilgi taşımasın.

## Pixel art ve hareket tutarlılığı

- Deneme ölçeği 16 × 16 piksel arazi birimi, 32 × 32 yetişkin yaratık ve 32 × 48 kahraman hücresi. Yavruyu ayrı çiz. Ölçek değerleri ham çizime aittir, dokunma alanını tarif etmez.
- Tek ışık yönü sol üst. Her ana yüzeyde önce üç ton dene. Dış kontur ve zemine basma noktası kareler arasında sabit kalsın. Piksel kenarlarında bulanıklaştırma kullanma.
- Ayırt edici şekiller uzaktan da okunmalı. Dewbun’ın kulakları, Pippo’nun hortumu, Figgy’nin filizi, Miso’nun uzun kulakları ve heybeleri ile Toastuft’un kuyruğu siyah siluette bile birbirinden ayrılmalı.
- İlk deneme seti bekleme için 4, yürüyüş için 6, görev için 6–8 kare. Kulak ve kuyruk hareketi gövdeyi biraz gecikmeyle izlesin. Sulamada damla ayrılmadan önce kulak gerilsin, damla düşünce toprak değişsin.
- AI üretiminde önce tek referans görünümü, ardından yönler, sonra hareket kareleri hazırlanır. Boyut, eksik uzuv, renk kayması, sıçrayan gölge ve döngü dikişi kontrol edilir.

## Mobil arayüz

Ana sahne çiftlik olsun. Üst şeritte Gold ve güncel hedef görünsün. Görev değişimi örneği “Take Dewbun along? Your crops will grow more slowly.” şeklinde sonucu açıklar.

**Kontrol seçimi (K07)** — İki mod arasında ayarlardan geçiş yapılacak. Menü ve yerleşim önerisi aşağıda.

- **Settings → Controls → Tap to Move** — Joystick gizlenir. Seçilen tarhın köşeleri belirginleşir, üzerinde yapılacak işin küçük simgesi görünür. Karakter ulaştığında işi otomatik yapar.
- **Settings → Controls → Joystick** — Sol altta sanal joystick, sağ altta hedefe göre “Water”, “Harvest” veya “Enter” düğmesi görünür. Hangi tarhın seçildiği aynı köşe işaretleriyle gösterilir.

İlk öğretici seçili moda göre değişsin. Aynı ürün için “Tap the ripe Sunroot to harvest it.” veya “Walk up to the Sunroot and press Harvest.” gösterilebilir. [İki modun davranışları](03-Yaratiklar-ve-Oynanis.md) birlikte sınanmalı.

**Tasarım referansı · 12 Aralık 2026** — [Stardew Valley mobil kontrolleri](https://stardewvalleywiki.com/Mobile_Controls) ayarlardan dokunarak yürüme ve ekran joystick’i dahil farklı kontrol şemaları seçilebildiğini gösteriyor.

Kısa başlıklarda okunaklı pixel font, uzun içerikte sade ve büyük bir yazı tipi deneyelim. Metinler görsellere gömülmesin. Oyuncu küçük telefonda yanlış tarha dokunmadan seçim yapabilmeli. Reklam teklifi normal ödül düğmesiyle karışmamalı.

**İlk görsel değerlendirme** — Yazıları kapatınca oyuncu susuz tarhı, açık hanı ve işe hazır yaratığı gösterebiliyor mu? Aynı karakterin yavru ve yetişkin hâlini eşleştirebiliyor mu? Bu soruları tek bir sahne üzerinde çözmeden tüm türleri üretmeyelim.
