# IdleRPG

**Çiftlik v0.14.1 · Pet yükseltmeleri · 13 Aralık 2026**
Godot 4.8 · GDScript · Android öncelikli · iOS ikinci aşama · ABD pazarı · İngilizce · 2D pixel art

**Üzerinde konuştuğumuz fikir** — Yumurta çatlat, çiftliğinde yetiştirdiğin ürünlerle küçük bir ekip büyüt ve zindandan geçen ticaret yolunu aç. Hanında ağırladığın gezginler sana yeni türler getirsin.

## Eve gir ve uyu

Saat 06.00’da başlar. Bir gün 12 gerçek dakika sürer ve oyun kapalıyken de zaman geçer. Dışarıdaki ışık gün boyunca kademeli değişir.

Binanın solundaki eve, ardından yatağa dokun. Sleep bir sonraki 06.00’ya geçirir. Stay awake ile vazgeçebilirsin. Çıkmak için kırmızı paspasa dokun. Joystick modunda hedefe yaklaşıp etkileşim düğmesini kullanabilirsin.

Uyurken ekinler ve kuluçka atlanan süre kadar ilerler. Hasadı ve yumurtadan çıkarmayı sen yaparsın.

## İlk yavrunu çıkar

1. Sol üstten **Nest** düğmesini seç, N tuşuna bas veya çiftliğin sağındaki yuvaya git.
2. **Nest** ekranında bir temel türü seçip Gold tutarını onayla. Her tür bir kez açılır. İlk yumurta hemen çatlar. Sonrakiler normalde 30 saniye sonra **Hatch now** ile açılır.
3. **Shop → Pet Food** sekmesinden tanesi 2 Gold’a mama al. **Feed** tek pete, **Feed All** o gün aç olan her pete birer mama verir. Toplu besleme için yeterli mama yoksa hiçbiri tüketilmez. İlk öğün yavruyu büyütür.
4. Saat 06.00’da yeni oyun günü başlayınca tüm petler acıkır. Bir gün 12 gerçek dakikadır. Yatakta uyursan sabaha geçilir. Petler görev yerlerinde yan yatar, nefes alır ve üzerlerinde Zzz görünür. Besleyince görevleri, çantaları ve taşımadaki konumları korunarak devam ederler.
5. **Rename** ile isim ver. Çiftlik petlerinin **Upgrade** düğmesi önce yeni etkiyi gösterir. Onaylayınca Gold harcanır. Dört kademenin fiyatı 20, 40, 60 ve 80 Gold’dur. Petler 1. seviyede başlar ve yalnızca Gold ile 5. seviyeye kadar yükselir.

| Pet | Açma bedeli | Her yükseltmenin etkisi |
| --- | ---: | --- |
| Dewbun | 30 Gold | Sulamaya +2 yüzde puan |
| Pippo | 35 Gold | Ektiği ürünün büyüme süresinden 1 saniye düşer |
| Figgy | 50 Gold | 10 hasatta 1 ek ürün |
| Miso | 60 Gold | Heybede 1 ek ürün |
| Cindercub | 25 Gold | Kuluçka hızına +5 yüzde puan |

![Uyku pozları](docs/sleeping-pets.png)

## Pets ve sandık

![Dewbun, Pippo dinlenirken ve ekerken, Figgy](docs/farm-pets.png)

1. **Pets → Farm** ekranını sol üstten veya P ile aç. Watering için Dewbun, Planting için Pippo, Harvesting için Figgy, Delivery için Miso, Incubation için Cindercub seç ve **Assign** düğmesine dokun. **Unassign** ile görevi bırakır.
2. Menüde portreye veya tarladaki pete dokun. Sağda ortak stok, solda petin çantası görünür. Pippo için tohumlar önce listelenir. Sağdan bir tohuma dokunarak bir adet ver, soldan dokunarak geri al. Dewbun malzeme istemez. Pet ve Feed düğmeleri de burada.
3. Pippo boş tarhları çantasındaki tohumlarla eker. Yalnızca ekim anında hortumundan tohum püskürtür. Figgy görevdeyse olgun ürünleri kendi çantasında biriktirir. Çantasındaki ürüne dokunarak bir adet alabilirsin. Görevde değilse kendin hasat edebilirsin. Tohum kaldıysa toprağı hazırlayıp yeniden eker. Dewbun elle veya otomatik ekilmiş her büyüyen ürünü bir kez sular.
4. Miso görevdeyken Figgy’nin çantasında ürün varsa sandıktan yola çıkar. İlk seviyede en fazla dört ürünü heybesine alıp sandığa taşır. Ürünler teslim edilince satılabilir. Görevden alınınca heybesini korur ve yeniden atandığında devam eder.
5. Evin önündeki sandığı aç. **Global Inventory** içinde ada göre ara. **Pin to bar** ve **Unpin** ile kısayolları değiştir. Çubuk doluysa seçili kısayol değişir. Stok sandıkta kalır.

Cindercub yuvanın sağındaki bahçede ısı yayar. Tokken kuluçka hızını %25 artırır. Böylece 30 saniyelik süre 24 saniyeye iner. Dört yükseltmeyle hız bonusu %45 olur. Sabah acıkınca veya görevden ayrılınca önceki ilerleme korunur.

![Cindercub yuvanın bahçesinde](docs/cindercub.png)

![Figgy ve Miso, boş ve dolu heybeler](docs/miso.png)

## Çiftliği çalıştır

Godot 4.8 proje yöneticisinden IdleRPG’yi aç ve sağ üstteki oynat düğmesine bas. Proje listede yoksa **İçe Aktar** ile [game/project.godot](game/project.godot) dosyasını seç. İlk içe aktarmada görsellerin yüklenmesini bekle.

- **Hızlı erişim çubuğu** ekranın altında 9 kısayol gösterir. Bir yuvaya dokun veya 1–9 tuşlarını kullan. Altın çerçeve eldeki eşyayı gösterir. Bir paketi sürükleyerek boş bir yuvaya taşıyabilir ya da iki eşyanın yerini değiştirebilirsin.
- **Tap to Move** ilk açılışta seçili. Turuncu Sunroot veya pembe Berrybean paketini seçip boş bir tarha dokun. Karakter tarha vardığında elindeki paketten bir tohum eker. Ürün olgunlaştığında tarha dokunarak bir ürün al. Hasat tohum vermez. Hasat için elinde herhangi bir eşya tutman gerekmez.
- **Joystick** için sağ üstteki dişliyi aç. Sol alttaki çubuğu sürükleyerek yaklaş. Seçili tarhın köşeleri parlar. Sağdaki düğme tarhın durumuna göre Till, Plant, Water, Check veya Harvest gösterir.
- **Quests** sol üstteki düğme veya J ile açılır. Active bölümünden devam eden görevi, Completed bölümünden biten görevlerin ayrıntılarını ve alınan ödülleri görebilirsin.
- **First Steps** Sunroot ek, Berrybean tohumunu seç, Berrybean ek ve iki türden de ürün topla. Sıra serbest. Liste kapalıyken de ilerleme sayılır. Dördünü tamamlayınca tek seferde 100 Gold alırsın. Önceki sürümde tamamladıysan ödül ilk açılışta gelir.
- **Shop** sağ üstten veya B ile açılır. Farm sekmesinde soldan tohum al, sağdan ürün sat. Her üründe birim fiyat ve stok görünür. Adedi o ürünün − ve + düğmeleriyle değiştir. +5 bütçenin yettiği kadar, en fazla beş adet ekler. All yalnızca o ürünün tüm stoğunu seçer. Birkaçını saklamak için − ile azalt. Buy veya Sell düğmesinde adetle birlikte ödeyeceğin ya da alacağın toplam Gold gösterilir. İşlem için bu düğmeye dokun. Pet Food sekmesinde tüm türler için aynı mama satılır. Open Nest ile yuvaya geçebilirsin.
- **Gear Up** tarım görevinden sonra açılır. Open Gear ile sulama kabını en az seviye 3, göğüslük ve kaskı en az seviye 2 yap. Önceki yükseltmeler sayılır. Üç hedef birlikte tamamlanınca 100 Gold otomatik eklenir.
- **Gear** için sağ üstteki Gold göstergesine dokun veya G tuşuna bas. Sulama kabı, kılıç ve kalkan solda, dört zırh parçası sağda görünür. Helmet, Chestplate, Gloves ve Boots ayrı ayrı seviye 1 başlar. Her parçanın katkısı Defense toplamına eklenir. Upgrade ile maliyeti ince, Confirm ile onayla. Savaş etkileri zindan bölümünde kullanılacak.
- **Çapalama** için hasattan sonra çapa simgeli tarha dokun. Bu işlem tohum harcamaz. Hazırlanan tarha seçtiğin tohumla tekrar dokunarak ekim yap. Yeni çiftlikte ilk ekim için toprak hazırdır.
- **Sulama** için büyüyen ürüne bir kez dokun. Sulama kabı simgesi kaybolur ve toprak koyulaşır. Tekrar dokununca kalan süreyi görürsün. Seviye 1 sulama kabı süreyi %5 kısaltır. Sulama isteğe bağlıdır.
- **Araçlar** dokuz envanter yuvasını kullanmaz. Karakterin elinde çapalama sırasında çapa, sulamada sulama kabı, ekimde tohum paketi ve hasatta topladığı ürün görünür. İş bitince seçili yuvaya döner. Çapa sabittir ve Gear ekranında yer almaz.
- **Mac** üzerinde WASD veya ok tuşlarıyla hareket et. E ya da boşluk yakındaki tarhla etkileşir. M kontrol modunu değiştirir. Eski sürüm çalışıyorsa Godot’ta durdurup yeniden başlat.
- **Kayıt** Güncel çiftlik, envanter, petler, görevler ve Gold bakiyesi saklanır. Güncel kayıt açılamazsa yedeği denenir. Geliştirme aşamasında eski kayıt biçimleri dönüştürülmez.

Evin içi açık. Zindan girişine yürüyebilirsin. Han ve savaş henüz açılmadı.

[Denge ayarları](game/economy.gd) · [Gelir ve gider tablosu](04-Han-ve-Ekonomi.md)

## Okuma rehberi

| Belge | Yanıtladığı soru |
| --- | --- |
| [01 · Kararlar](01-Kararlar.md) | Neler kesinleşti, hangi konuları konuşacağız? |
| [02 · Oyun konsepti](02-Oyun-Konsepti.md) | İlk 15 dakikada oyuncunun başından ne geçiyor? |
| [03 · Yaratıklar ve oynanış](03-Yaratiklar-ve-Oynanis.md) | Bir yavru nasıl büyüyor? Çiftlik, antrenman ve sefer nasıl bağlanıyor? |
| [04 · Han ve ekonomi](04-Han-ve-Ekonomi.md) | Son çorbayı kime ayırmalı? İlk özel yumurtaya altın yeter mi? |
| [05 · Rakipler](05-Rakipler.md) | Yedi oyunda hangi mekanikler var, neyi farklı deneyebiliriz? |
| [06 · Görsel tasarım](06-Gorsel-Tasarim.md) | Çiftlik telefonda nasıl görünecek? Yaratıklar nasıl hareket edecek? |
| [07 · Geliştirme standartları](07-Gelistirme-Standartlari.md) | Kararlar, AI üretimi, kayıtlar ve testler nasıl yönetilecek? |

## Çalışma düzeni

Her bölümde önce bir oyuncu eylemini baştan sona çalıştıracağız. Aynı sahnede görselleri ve hareketleri iyileştirip test sonucunu kaydettikten sonra sıradaki bölüme geçeceğiz.
