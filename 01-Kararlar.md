# Karar günlüğü

**12 Aralık 2026 · İlk proje görüşmesi**

## Kesinleşen proje çerçevesi

| Kayıt | Karar | Dayanak |
| --- | --- | --- |
| K01 | Proje klasörü IdleRPG. Mağaza adı daha sonra seçilecek. | Proje başlangıç talebi |
| K02 | İlk motor kararı Solar2D ve Lua idi. K11 ile değişti. Android önceliği ve ardından iOS sırası sürüyor. | Teknik ve platform tercihi |
| K03 | Hedef pazar ABD. Oyuncuya gösterilen metinler İngilizce. | Pazar ve dil tercihi |
| K04 | Kaliteli 2D pixel art. Kod, tasarım, görseller ve animasyonlar AI ile üretilecek. | Üretim tercihi |
| K05 | Ücretsiz oynanış, oyun içi satın almalar ve isteğe bağlı ödüllü reklamlar. | Gelir modeli tercihi |
| K06 | İlk aşama fikir geliştirme ve Markdown belgeleriyle sınırlıydı. Teknik hazırlığa geçiş K10’da kayıtlı. | İlk aşamanın kapsamı |
| K07 | Çiftlikte karakteri sanal joystick ile yönetmek veya hedefe dokunup işi otomatik yaptırmak mümkün olacak. Oyuncu ayarlardan iki mod arasında geçiş yapabilecek. | 12 Aralık 2026 · Oyuncu kendi oynama tarzını seçebilsin. |
| K08 | İlk Android sürümünde oyun ve menüler yatay ekranda (Landscape) tasarlanacak. | 12 Aralık 2026 · Çiftliği geniş bir kadrajda göstermek ve iki kontrol moduna da yer açmak. |
| K09 | Oyuncu kendi arsasında başlar. Zindanın ilk katına hemen girilebilir. Antrenman sahası başlangıçtan itibaren açıktır (K42). | 12 Aralık 2026 · Başlangıç arsası için oyuncu tercihi. [İlk oturum](02-Oyun-Konsepti.md) ve [sahne düzeni](06-Gorsel-Tasarim.md) güncellendi. |
| K10 | Genel konsept planlamasından teknik hazırlığa geçildi. Oyun bölüm bölüm tasarlanıp sınanacak. | 12 Aralık 2026 · [İlk çiftlik denemesi](07-Gelistirme-Standartlari.md) için kapsam önerisi hazırlandı. |
| K11 | Godot 4.8 Stable (Apple Silicon), GDScript ve Compatibility ile ilk çiftlik denemesi oluşturuldu. K02’nin motor ve dil seçiminin yerini alır. | 12 Aralık 2026 · Izgarada yol bulma, sahne düzenleme ve otomatik test desteği. |
| K12 | Çiftlikte seçili tohum ekilir. v0.2 denemesinde 9 yuvalı alt çubuk ve sol üstte katlanabilir First steps listesi kullanılıyor. | 12 Aralık 2026 · İki tohumla seçimin sonucunu göstermek ve [temel eylemleri](README.md) oyunu durdurmadan öğretmek. |
| K13 | First steps tarım grubunun dört görevi toplam 100 Gold verir. İlerideki grupların ödülleri ayrı tutulur. | 12 Aralık 2026 · [Ekonomi](04-Han-ve-Ekonomi.md) içinde gelirin kaynağı ve harcamanın hedefi izlenebilsin. |
| K14 | Karakter tüm araçlarını ve zırhını seviye 1 edinir. Aynı parça kalıcı olarak güçlenir. | 12 Aralık 2026 · Yeni eşyayla değiştirmeye gerek kalmadan uzun vadeli gelişim. Gold ile geliştirme v0.3 denemesidir. |
| K15 | Kalıcı ekipman Gear sayfasında görüntülenip yükseltilir. Araçlar envanterde yer tutmaz. | 12 Aralık 2026 · Mevcut Gear ekranı yeterli bulundu. |
| K16 | Her hasattan sonra ekim için çapalama gerekir. Sulama ürün başına bir kez büyüme süresini %5 kısaltır. | 16 Aralık 2026 · Dewbun bu bonusu artırabilir. [Denge değerleri](04-Han-ve-Ekonomi.md) deneme amaçlıdır. |
| K17 | Çapa sabit bir tarım aracıdır. Gear ekranında görünmez ve yükseltilemez. Zırh kask, göğüslük, eldiven ve bot olarak ayrı ayrı gelişir. | 12 Aralık 2026 · K14 ve K15’in kapsamı güncellendi. Her parçanın etkisi [ekonomide](04-Han-ve-Ekonomi.md) ayrı izlenir. |
| K18 | Yapılan iş boyunca elde kullanılan araç veya ürün görünür. Eylem bittiğinde seçili yuva geri gelir. | 12 Aralık 2026 · Yuva seçimini değiştirmeden eylemi göstermek. İleride kılıç da aynı sistemi kullanacak. |
| K19 | Kalkan Gear ekranında ayrı yükseltilir ve savunmaya eklenir. | 12 Aralık 2026 · Başlangıç seviyesi 1. |
| K20 | Hasat yalnızca ürün verir. Farm Shop çiftlikten açılır. | 12 Aralık 2026 · Oyuncu fazlasını satıp temel tohum ve yumurta alabilsin. |
| K21 | Farm sekmesinde alış ve satış yan yana, adet seçimi ortaktır. Yumurtalar Eggs sekmesinde yer alır. | 12 Aralık 2026 · Günlük işlemleri tek dokunuşla yapmak ve düğme sayısını azaltmak. |
| K22 | Sol üstte tek Quests düğmesi var. First Steps tamamlanınca Gear Up açılır. Active ve Completed aynı menüde görünür. | 12 Aralık 2026 · K12’deki listeyi değiştirir. Önceki yükseltmeler de sayılır. |
| K23 | Farm Shop her ürünün stok, birim fiyat, adet ve işlem toplamını birlikte gösterir. All tek ürünün adedini seçer. Satışı Sell tamamlar. | 12 Aralık 2026 · K21’deki ortak adet seçiminin yerini alır. Satış seçiliyken alış düğmeleri kullanılabilir. |
| K24 | Yuva iki türden birer ücretsiz yumurtayla açılır. İlk çatlama anlık, sonraki kuluçkalar sürelidir. | 13 Aralık 2026 · İlk yavruya mağaza ve görev koşulu olmadan erişim. |
| K25 | Her yavru ayrı kaydedilir. Tek aktif dost oyuncuyu izler ve büyüdüğünde kendi bonusunu verir. | 13 Aralık 2026 · [Besinler ve büyüme](03-Yaratiklar-ve-Oynanis.md) için ilk deneme. |
| K26 | Çiftlikte dosta dokununca Pet ve Feed açılır. İki kalp yalnızca görsel geri bildirimdir. | 13 Aralık 2026 · Yuvadaki beslemeye çiftlikten de erişilir. |
| K27 | Bir gün 12 gerçek dakika. Gün 06.00’da değişir. Yatakta onayla sabaha geçilir. | 13 Aralık 2026 · Çevrimdışı zaman ve uyku ekinlerle kuluçkaya işler. |
| K28 | Pets ekranından sulama ve ekim atanır. Petler görev yerinde görünür. | 13 Aralık 2026 · K25 ve K26 yerine. Çiftlik işleri ve pet envanteri için [oynanış](03-Yaratiklar-ve-Oynanis.md). |
| K29 | Ev önündeki sandık tüm stoğu, çubuk aynı stoğun kısayollarını gösterir. | 13 Aralık 2026 · Eşya sayısı çubuk kapasitesine bağlı kalmaz. Arama ve uygun eşya önceliği ortaktır. |
| K30 | Pippo ekim yapar, Figgy hasat eder. Toastuft şimdilik görev ve bonus almaz. | 13 Aralık 2026 · K24 ve K28 güncellendi. Dört tür için birer ücretsiz yumurta verilir. |
| K31 | Figgy hasadı çantasında tutar. Miso dört ürüne kadar yükü sandığa taşır. | 13 Aralık 2026 · K30 güncellendi. Beşinci ücretsiz yumurta Miso. Ürünler teslimde stoğa geçer. |
| K32 | Temel petler Nest’te bir kez Gold ile açılır. Dört çiftlik peti Gold ile geliştirilebilir. | 13 Aralık 2026 · K24, K30 ve K31’in ücretsiz yumurta kararını değiştirir. Özel savaş türleri ileride han müşterilerinden gelir. |
| K33 | Her pet oyun günü başına bir Pet Food tüketir. Gün 06.00’da yenilenir. | 13 Aralık 2026 · Aç pet yerinde uyur. Feed All yalnızca aç petleri besler. |
| K34 | Toastuft yuvanın bahçesinde kuluçkayı %25 hızlandırır. Her yükseltme 5 yüzde puan ekler. | 13 Aralık 2026 · K30 ve K32 güncellendi. Bonus yalnızca görevde ve tokken işler. |
| K35 | Petler yalnızca Gold ile 1. seviyeden 5. seviyeye yükselir. | 13 Aralık 2026 · Görevler seviye kazandırmaz. |
| K36 | Gold kazan, üretime ve otomasyona yatır, net geliri artır. | 13 Aralık 2026 · Tekrarlanan işler kademeli olarak otomatikleştirilebilir olmalı. Oyuncu yatırımları seçer. |
| K37 | Tallywhisk otomatik satış, Nibby tohum tedariki yapar. | 13 Aralık 2026 · Tezgâh kütüğün altında. Çit, tezgâhın önündeki geçidin güneyinde. Shop kısayolu korunur. |
| K38 | Pets tüm türleri, beslemeyi ve pet ayarlarını tek yerde toplar. Yeni petler otomatik aktiftir. | 14 Aralık 2026 · Nest yumurta ve kuluçka içindir. Eksik mama onayla alınır. |
| K39 | Savaş petleri ilk kattan itibaren bağımsız sefere çıkar. Kahraman ileride isteğe bağlı katılabilir. | 14 Aralık 2026 · Push ve Farm, Gold ile seviye, tüm ekip yenilince dönüş ve çevrimdışı savaş. |
| K40 | Özel petler kendilerine ait 6 shard ve Unlock ile doğrudan açılır. | 14 Aralık 2026 · K32 güncellendi. İlk altı özel pet zindanda savaşır. Shard kaynakları zindan, görevler ve Pet Center’dır. |
| K41 | Hanın sağında Pet Center, çiftliğin sağ altında antrenman sahası bulunur. Beş cihaz ve beş yatak dolunca geliş sırası korunur. Tek üretim yuvasına atanan pet sefere çıkamaz. | 14 Aralık 2026 · K34 ve K38 güncellendi. Yumurta alışverişi Egg shop üzerinden yapılır. |
| K42 | Tüm boşta olan savaş petleri sağ alttaki sahada uyur, tribünden izler veya dönüşümlü çalışır. Saha yükseltilmez ve güç kazandırmaz. | 14 Aralık 2026 · K09 güncellendi. |
| K43 | Han 1.000 Gold ile açılır. Şef, garson ve kasiyer otomatik gelir ve yalnızca Inn Management üzerinden gelişir. | 14 Aralık 2026 · K38 ve K40 güncellendi. Hanın dokuz seviyesi, dokuz masası ve sekiz saatlik çevrimdışı kazanç sınırı var. |
| K44 | Toastuft 06.00’da pazara gidip eksik mamayı alır, diğer petleri ve son olarak kendini besler. Açken uyumaz. | 18 Aralık 2026 · K33 ve K34 güncellendi. Kuluçka süresi ilk yumurtadan sonra 30 saniyedir. |
| K45 | Pets menüsü sadeleştirildi; alt sıradaki Pet Center, Dungeon ve Collection kısayol düğmeleri kaldırıldı. | 18 Aralık 2026 · K38 güncellendi. Bu ekranlara harita/bina girişlerinden, kısayol tuşlarından (N, K) veya ilgili menülerden erişilir. |

K07 ile çiftlikteki kontrol seçimi kesinleşti. [Oynanış](03-Yaratiklar-ve-Oynanis.md) ve [mobil arayüz](06-Gorsel-Tasarim.md) belgelerinde iki modun ayrıntıları yer alıyor. Varsayılan mod hâlâ açık.

## Kullanıcının önerdiği oyun yönü

Bunlar ilk konseptin parçaları. Ayrıntılar tartışmaya açık.

- **Çiftlik.** Çeşitli tohumlar ekilir. Ürünler yaratıkları besler, özelliklerine katkı verir ve tariflere girebilir.
- **Yetiştirme.** Bazı yumurtalar dükkândan alınır. Yavrular büyütülür. Bazıları sulama ve hasada, bazıları zindana yatkındır. Evrim sistemi değerlendirilir.
- **Antrenman.** Seviye yükseltmek için Gold gerekir. Oyuncu istediği zaman onları sefere çağırabilir.
- **Zindan.** Oyuncu önce kendisi ilerler. Katlar, otomatik savaş ve ekipman geliştirme birlikte değerlendirilir.
- **Han.** K43 uyarınca çalışanlar otomatik hizmet verir, oyuncu masa ve personel yatırımlarını seçer.
- **Başlangıç.** Oyuncuya tohum, seviye 1 ekipman ve birkaç yumurta öneriliyor. İlk Gold, tarım görevleriyle kazanılır.

## Açık kararlar ve öneriler

| Öncelik | Soru | Şimdilik kullanılan örnek | Neyi etkiler? |
| --- | --- | --- | --- |
| 1 | Yaratığın görevi türüne mi bağlı, yetiştirme biçimine mi? | Tür yatkınlığı ve görev değiştirme | Her yaratık için gerekli davranış ve animasyon sayısı |
| 2 | Zindanda kahraman hangi seferlere katılacak? | Yeni rotalarda kahraman, açılan katlarda bağımsız ekip | Oyunun ne kadar aktif oynanacağı |
| 3 | Yemeğin etkisi kalıcı mı? | Geçici avantaj, seviye ve evrimle kalıcı gelişim | Hasadın değeri ve uzun vadeli güç dengesi |
| 4 | Han yatırımlarının geri ödeme süresi nasıl dengelenmeli? | İlk değerler 150 Gold/saat ve 1.000 Gold açılış bedeli | Oyuncu testleri |
| 5 | Özel yumurtanın bedeli ne? | Oyun içi Gold, türü ve fiyatı önceden belli | Koleksiyonun erişilebilirliği ve gelir modeli |
| 6 | İlk açılışta hangi kontrol modu seçili gelsin? | Dokunarak otomatik iş yapma | İlk öğretici ve ekranda görünen düğmeler |
| 7 | Çiftlikte hangi kamera açısını kullanalım? | 12 Aralık 2026 · İki konsept incelendi. [Hafif yukarıdan klasik 2D](06-Gorsel-Tasarim.md) ilk tercih. | Görsel fark sınırlı bulundu. Kare ızgaranın AI ile parça üretimini ve geliştirmeyi kolaylaştırması bekleniyor. |
| 8 | Oyuncu nerede yaşasın? | [Tek çatı altında ayrı ev ve han girişleri](02-Oyun-Konsepti.md) öneriliyor. Ayrı ev ve hanın üst katında oda seçenekleri de açık. | Arsa kullanımı ve han kapalıyken eve erişim |

İleride kısa işlemler için [isteğe bağlı dikey menüler](06-Gorsel-Tasarim.md) değerlendirilebilir. Bu fikir ilk sürüm kapsamına alınmadı.

İlk oturumun süresi, başlangıç miktarları, canlı isimleri, tarifler, katlar ve ekran ölçüleri deneme amaçlıdır. Üç konseptin birleşimi bir adaydır. Nihai oyun ismi ve kapsamı henüz seçilmedi.

## Yeni karar kaydı

Her yeni karar için tarih, karar, neden, etkilenen belgeler ve varsa yerini aldığı karar yazılacak. Sonuçlanmamış öneriler açık kararlar tablosunda kalacak.
