# IdleRPG

**IdleRPG v0.22.0 · Inn · 14 Aralık 2026**
Godot 4.8 · GDScript · Android öncelikli · iOS ikinci aşama · ABD pazarı · İngilizce · 2D pixel art

Çiftliği petlerle işlet, özel savaş petlerini zindanda keşfet ve kazandığın Gold ile eski hanı canlandır.

## Han

Evin sağındaki büyük kapıya veya **INN** tabelasına dokun. Joystick kullanıyorsan kapıya yaklaş ve **Restore** veya **Enter** düğmesine bas. **Restore** ile 1.000 Gold tutarını incele, **Confirm** ile hanı aç. Büyücü, şövalye, tüccar, köylü ve elf müşteriler kuzeyden gelir. Aynı anda dışarıda en fazla dört müşteri bulunur, en fazla ikisi kapıda bekler.

Han içinde boş zemine dokunarak masaların arasından yürüyebilir, joystick veya WASD ile dolaşabilirsin. M tuşuyla kontrol modunu değiştir. **Pets** altındaki **Build Management** düğmesi **Inn** ve **Farm** sekmelerini açar. Han kapısının solundaki **INN ↑** tabelası doğrudan **Inn** sekmesine gider. Yükseltmeyi seçtiğinde saatlik gelirin nasıl değişeceğini görürsün. E veya boşluk tuşu salonda yönetimi açar, paspas üzerindeyken handan çıkarır. Paspasa dokunursan karakter çıkışa yürür. **Exit** veya Esc ile hemen çiftliğe dönebilirsin.

- Han 1 sağlam ve 8 kırık masayla açılır. Her seviye bir masa onarır. 9. seviyede dokuz masa da çalışır.
- Şef **Biscuit**, garson **Sprig** ve kasiyer **Copper** açılışta gelir. Çalışanlar yalnızca handa görünür. Besleme veya malzeme gerekmez.
- Başlangıçta her 120 saniyede 5 Gold kazanırsın. Ödemeler otomatik yapılır. Şef hazırlığı, garson servisi hızlandırır. Kasiyer ödeme miktarını artırır. Oyun kapalıyken en fazla 8 saatlik gelir birikir.
- Müşteri hareketleri görsel amaçlıdır. Kazancı gerçek zaman ve han seviyeleri belirler. Uyuyarak günü atlamak ek Gold vermez.

## Eve gir ve uyu

Saat 06.00’da başlar. Bir gün 12 gerçek dakika sürer ve oyun kapalıyken de zaman geçer. Dışarıdaki ışık gün boyunca kademeli değişir.

Binanın solundaki eve, ardından yatağa dokun. Sleep bir sonraki 06.00’ya geçirir. Stay awake ile vazgeçebilirsin. Çıkmak için kırmızı paspasa dokun. Joystick modunda hedefe yaklaşıp etkileşim düğmesini kullanabilirsin.

Uyurken ekinler ve kuluçka atlanan süre kadar ilerler. Süresi dolan yumurtalar kendiliğinden açılır.

## İlk petini çıkar

1. **Pet Center**’ın solundaki kuluçka bölümüne git veya **N** tuşuna basıp **Egg shop**’u aç. Kuluçka süresi Pets düğmesinde görünür.
2. **Egg shop** ekranında bir temel türü seçip Gold tutarını onayla. Her tür bir kez açılır. İlk yumurta hemen çatlar. Sonrakiler normalde 30 saniye sonra kendiliğinden açılır.
3. Pet yumurtadan çıkınca görev yerine gider. **Pets → Feed All** her aç pete bir mama verir. Eksik mama varsa kaç adet alınacağını ve toplam bedeli gösterir. Onaylayınca yalnızca eksik miktar tanesi 2 Gold’dan alınır. Tüm petler yetişkin çıkar. Mama onları o gün çalışmaları veya sefere çıkmaları için uyandırır.
4. Saat 06.00’da yeni oyun günü başlayınca tüm petler acıkır. Bir gün 12 gerçek dakikadır. Yatakta uyursan sabaha geçilir. Toastuft dışındaki aç petler görev yerlerinde yan yatar, nefes alır ve üzerlerinde Zzz görünür. Besleyince görevleri, çantaları ve taşımadaki konumları korunarak devam ederler.
5. **Pets** ekranında petin kartına dokun. Seviyenin yanındaki yeşil oka dokunarak mevcut ve sonraki seviyeyi karşılaştır. **Upgrade** ile onaylayınca Gold harcanır. Son seviyede okun yerinde **MAX** görünür. Dört kademenin fiyatı 20, 40, 60 ve 80 Gold’dur. Çiftlik petleri 1. seviyede başlar ve yalnızca Gold ile 5. seviyeye kadar yükselir.

| Pet | Açma bedeli | Her yükseltmenin etkisi |
| --- | ---: | --- |
| Dewbun | 30 Gold | Sulamaya +2 yüzde puan |
| Pippo | 35 Gold | Ektiği ürünün büyüme süresinden 1 saniye düşer |
| Figgy | 50 Gold | 10 hasatta 1 ek ürün |
| Miso | 60 Gold | Heybede 1 ek ürün |
| Toastuft | 25 Gold | Mama dağıtımında yürüyüş hızına +15 yüzde puan |
| Tallywhisk | 100 Gold | Araba kapasitesi ve satış bonusu artar |
| Nibby | 150 Gold | Çantaya daha çok tohum sığar |

![Uyku pozları](docs/sleeping-pets.png)

## Pet Center

Hanın sağındaki turkuaz çatılı, pati armalı binaya dokun. Karakter kapıya yürür ve merkeze girer. Zemin üzerinde yürüyebilir, istasyonlara dokunabilir ve alttaki pati desenli paspastan çiftliğe dönebilirsin. Joystick ile istasyona yaklaş ve etkileşim düğmesine bas. Eski yuva ve N tuşu yumurta mağazasını açar.

- **Solda** beş cihaz aynı anda çalışır. **Egg shop** üzerinden alınan yumurta boş cihaza gider. Tüm cihazlar doluysa sepete girer. Sırayı görmek için sepete dokun. Soldaki küçük kristale dokunarak koleksiyona geç.
- **Üst ortada** büyük kristale dokunarak kilidini açtığın tok bir özel savaş petini seç. Pet yalnızca kendi shard’ını üretir. **Start** üretimi başlatır. Her 5 gerçek dakikada 1 shard otomatik eklenir. Pet o sırada sefere çıkamaz. Şafakta acıkınca ilerleme korunur. **Manage pet** ile besleyince kaldığı yerden devam eder. **Release pet** tamamlanmamış shard ilerlemesini siler.
- **Sağda** beş yataklı revir bulunur. Mendingpaw kilitliyken de revir çalışır. Sıfır canla dönen petler otomatik tedaviye alınır. Yataklar doluysa önce gelen ilk boşalan yatağa geçer. Yataklara dokunarak **Infirmary** ekranını aç. Ücretsiz tedaviyi bekleyebilir veya petin altındaki **Heal** ile 5 Gold karşılığında hemen iyileştirebilirsin. Sağ alttaki **Heal All** sırada bekleyenler dahil tüm yaralıları kapsar. Ücreti kontrol edip aynı düğmeye tekrar dokunarak onayla. Sağlıklı petlerle yeni bir sefer başlatabilirsin.

Üç bölüm de oyun kapalıyken ilerler. Yatakta sabaha atlamak yalnızca kuluçkayı ve tarlayı hızlandırır.

## Dungeon

![Mossnug, Fangsy ve Puffina](docs/battle-pets.png)

**Antrenman sahası** çiftliğin sağ altında tüm savaş petlerinin bekleme alanıdır. Seferdeki, revirdeki ve shard üreten petler sahada görünmez. Saha yükseltilmez ve antrenman güç veya deneyim kazandırmaz.

- Aç petler önce üç ayrı mindere yerleşir. Dördüncüden itibaren minderleri ikişerli paylaşırlar. Yedinci, sekizinci ve dokuzuncu pet köşelerdeki çimlerde uyur.
- Aynı anda en fazla üç tok pet çalışır. Kalanlar tribünden izler. Her 24 saniyede sıradakiler sahaya geçer. Bazı hareketleri iki pet karşılıklı yapar.
- Uyuyan, çalışan veya tribünde oturan bir pete dokunarak kartını açabilirsin. Sıra değişimi zindan takımını etkilemez.

Haritada mağara girişine dokun veya **K** tuşuna basarak **Dungeon** ekranını aç. Karttan bir yumurta seç, peti çıkar ve **Pets → Feed All** ile besle. **Send team** ile 1–3 tok savaş petini gönder. Kahraman çiftlikte kalır.

| Pet | Yumurta | Yetenek |
| --- | ---: | --- |
| Mossnug | 25 Gold | Önde durur. Her 8 saniyenin ilk 3 saniyesinde aldığı hasarı %70 azaltır. |
| Fangsy | 30 Gold | Aynı düşmana her beşinci vuruşta üç kat hasar verir. |
| Puffina | 30 Gold | Her 6 saniyede can oranı en düşük ayaktaki ekip üyesini iyileştirir. |

- **Push** geçemediğin kattan devam eder. Her 10 katta bir boss, her 100 katta bir büyük boss gelir. Bölge 50 katta bir değişir.
- **Farm** geçtiğin bir katı seçip tekrar tekrar Gold kazanmanı sağlar. Ekip her zaferden sonra kalan canıyla devam eder. Ayakta kalanlar azami canlarının %10’unu geri kazanır.
- **×** ile çiftliğe dönüp çalışabilirsin. Savaş oyun kapalıyken de sürer. Sefer ancak son pet de yenilince biter. Şafak ve yatakta uyumak savaşı kesmez. Kolay katları tekrarlayan bir ekip hiç yenilmezse sefer süresiz devam eder. Kazanılan Gold her zaferde kaydedilir.
- Sefer sonu raporu geçilen kat sayısını ve kazanılan altını gösterir. Yenilgide yaralılar 3 dakika, boss yenilgisinde 5 dakika tedavi görür. Yaralı ekip sefere çıkamıyorsa **Visit Pet Center** ile merkeze gidip sağdaki reviri açabilirsin. Ekip döndüğünde pet kartına dokunup **Upgrade** ile seviyesini artırabilirsin. Ücret mevcut seviyenin 15 katı kadar Gold’dur.

## İlk sefer ve Mendingpaw

1. İlk savaş petini aldığında **Into the Depths** açılır. Herhangi bir seferden dönünce 6 Mendingpaw shardı kazanırsın. Kat geçmek gerekmez. Mevcut kaydında sefer raporu varsa ödülü sen de alırsın.
2. Raporda **Open Collection** ile **Support Pets** sekmesine geç. **Unlock** ile altı shardı birleştir. **Piece by Piece** shard ile açılan ilk pet için 50 Gold verir. Başka bir özel peti daha önce açtıysan o da sayılır.
3. **Manage pet** ile Mendingpaw’ı besle. Seviyenin yanındaki oka dokunup **Upgrade** ile yükselt. **A Helping Paw** 3. seviyede 100 Gold verir. Her ödül yalnızca bir kez verilir.

Mendingpaw’a revirdeki simgesinden veya **Collection → Support Pets** ekranından ulaşabilirsin. Savaş takımına katılmaz. Shardları sadece görevden gelir. Beslendiğinde tedavi süresini seviyesine göre %10, %20, %30, %40 veya %50 kısaltır. Devam eden tedavilerde yalnızca kalan süre değişir. Saat 06.00’da yeniden besleyene kadar tedavi normal hızda sürer. **Feed All** Mendingpaw’ı da besler.

## Battle Pets

**Collection → Battle Pets** ekranında (Pet Center’daki küçük kristalden veya Dungeon’dan açılır) her özel savaş petinin silueti, yeteneği ve shard sayısı görünür. Zindanda aynı türden 6 shard biriktirip **Unlock** düğmesine dokun. Pet doğrudan yetişkin olarak açılır. Gold harcamaz ve kuluçkayı etkilemez. Açılış animasyonundan sonra ekrana dokun.

**Manage pet** üzerinden besle ve yükselt. **Use as Tank**, **Use as Fighter** veya **Use as Healer** seçilen peti o role getirir. Önceki pet koleksiyonda kalır. Sefer sürerken takım değişmez. Standart petlere de Collection üzerinden dönebilirsin.

| Katlar | Bölge | Pet | Rol | Yetenek | Normal / tekrar boss |
| --- | --- | --- | --- | --- | --- |
| 1–50 | Mossy Caverns | Briaruff | Tank | Engelleme sonrası hasarın yarısını yansıtır | %7 / %28 |
| 51–100 | Sunken Ruins | Tidewhim | Healer | 4 saniyede bir iyileştirir | %6 / %24 |
| 101–150 | Crystal Depths | Glimclaw | Fighter | Her 4. vuruşta üç kat hasar verir | %5 / %20 |
| 151–200 | Ember Hollow | Flaruffin | Fighter | Boss’lara iki kat hasar verir | %4 / %16 |
| 201–250 | Frozen Abyss | Rimepuff | Tank | Her 8 saniyenin ilk 5 saniyesinde hasarı %70 azaltır | %3 / %12 |
| 251–300 | Forgotten Kingdom | Crowndusk | Healer | İki kat iyileştirir | %2 / %8 |

Bölgeler 300 katta bir tekrarlanır. Her yeni boss katını ilk geçişte 1 shard garanti. Diğer zaferlerde tabloda belirtilen olasılıkla 1 shard düşer. **Farm** ve çevrimdışı savaşlar da shard verir. **Last report** kazanılan shard’ları gösterir. Fazla shard’lar saklanır. Özel savaş petlerinin her yükseltmesi Gold ücretine ek olarak o pete ait 1 shard tüketir.

## Tarla geliştirme

**Build Management → Farm** sekmesini aç veya tarhların sağındaki **FARM ↑** tabelasına dokun.

Dört tarh tek bir seviyeyi paylaşır. **Upgrade** ile fiyatı kontrol et, **Confirm** ile satın al. Her hasatta en az bir ürün çıkar. Seviye arttıkça birden fazla ürün çıkma ihtimali ve üst sınır artar. Beşinci seviyede %40 ihtimalle 2–5 ürün, kalan %60 ihtimalle tek ürün çıkar. Figgy’nin ek ürünü ayrıca hesaplanır. [Fiyat ve olasılık tablosu](04-Han-ve-Ekonomi.md#tarla-yükseltmeleri)

## Tallywhisk ve Nibby

Sandığın solundaki patika kütüğün sağından dolaşıp pazar tezgâhına çıkar. Tallywhisk satışa giderken bu yolu izler. Tezgâha dokunarak Shop’u açabilirsin.

![Pazar tezgâhı, Tallywhisk ve Nibby](docs/market.png)

1. **Pets** ekranından Tallywhisk veya Nibby kartını aç. Ayarları burada düzenle. Ortak stoğu görmek için **Inventory** düğmesine dokun.
2. **Tallywhisk** için her ürünün sandıkta kalacak miktarını ayarla. **Off** satışı kapatır. **0** tümünü, **3** ise üç adedin üzerindeki stoğu satar. Gold tezgâhta hesaba geçer.
3. **Nibby** için tohumu, alım eşiğini ve korunacak Gold miktarını seç. Başlangıçta Pippo’nun Sunroot tohumu dördün altına düşünce mevcut tohumlardan alır ve eksikleri 20 Gold bırakacak şekilde satın alır. Pippo’nun tok olması gerekir.
4. İlgili petin detayından çıkınca yeni seferler başlar. Yola çıkmış yükler önceki ayarlarla teslim edilir. Oyunun kapalı kaldığı süre için ticaret simüle edilmez.

## Pets ve sandık

![Dewbun, Pippo dinlenirken ve ekerken, Figgy](docs/farm-pets.png)

1. Sol üstten veya P ile **Pets** ekranını aç. Kırmızı rozet aç pet sayısını gösterir. Kilitli temel pet kartına dokununca Egg shop açılır. Petler beslendikten sonra işlerine otomatik olarak devam eder.
2. Menüde portreye veya tarladaki pete dokun. Sağda ortak stok, solda petin çantası görünür. Pippo için tohumlar önce listelenir. Sağdan bir tohuma dokunarak bir adet ver, soldan dokunarak geri al. Dewbun malzeme istemez. Pet ve Feed düğmeleri de burada.
3. Pippo boş tarhları çantasındaki tohumlarla eker. Yalnızca ekim anında hortumundan tohum püskürtür. Figgy toksa olgun ürünleri kendi çantasında biriktirir. Çantasındaki ürüne dokunarak bir adet alabilirsin. Figgy uyuyorsa kendin hasat edebilirsin. Tohum kaldıysa toprağı hazırlayıp yeniden eker. Dewbun elle veya otomatik ekilmiş her büyüyen ürünü bir kez sular.
4. Miso tokken Figgy’nin çantasında ürün varsa sandıktan yola çıkar. İlk seviyede en fazla dört ürünü heybesine alıp sandığa taşır. Ürünler teslim edilince satılabilir. Yeni gün başladığında heybesini korur ve beslenince kaldığı yerden devam eder.
5. Evin önündeki sandığı aç. **Global Inventory** içinde ada göre ara. **Pin to bar** ve **Unpin** ile kısayolları değiştir. Çubuk doluysa seçili kısayol değişir. Stok sandıkta kalır.

**Toastuft** her oyun günü 06.00’da pazara gider. İlk açıldığında o günün turuna hemen başlar. Depodaki mamaları sayar ve yalnızca eksiği tanesi 2 Gold’dan otomatik alır. Aç petleri tek tek besler, son mamayı kendisi yer. Altın yetmezse uyanık kalır ve mama veya Gold gelince devam eder. Tamamlanan turun ardından çıkan petler bir sonraki sabah beslenir. İstersen onları elle besleyebilirsin. Oyunu tekrar açtığında yalnızca içinde bulunduğun gün için mama harcanır. İlk yumurta anında çatlar, diğerleri 30 saniyede açılır.

![Figgy ve Miso, boş ve dolu heybeler](docs/miso.png)

## Çiftliği çalıştır

Godot 4.8 proje yöneticisinden IdleRPG’yi aç ve sağ üstteki oynat düğmesine bas. Proje listede yoksa **İçe Aktar** ile [game/project.godot](game/project.godot) dosyasını seç. İlk içe aktarmada görsellerin yüklenmesini bekle.

- **Hızlı erişim çubuğu** ekranın altında 9 kısayol gösterir. Bir yuvaya dokun veya 1–9 tuşlarını kullan. Altın çerçeve eldeki eşyayı gösterir. Bir paketi sürükleyerek boş bir yuvaya taşıyabilir ya da iki eşyanın yerini değiştirebilirsin.
- **Tap to Move** ilk açılışta seçili. Turuncu Sunroot veya pembe Berrybean paketini seçip boş bir tarha dokun. Karakter tarha vardığında elindeki paketten bir tohum eker. Ürün olgunlaştığında tarha dokunarak hasat et. Hasat tohum vermez. Hasat için elinde herhangi bir eşya tutman gerekmez.
- **Joystick** için sağ üstteki dişliyi aç. Sol alttaki çubuğu sürükleyerek yaklaş. Seçili tarhın köşeleri parlar. Sağdaki düğme tarhın durumuna göre Till, Plant, Water, Check veya Harvest gösterir.
- **Quests** sol üstteki düğme veya J ile açılır. Active bölümünden devam eden görevi, Completed bölümünden biten görevlerin ayrıntılarını ve alınan ödülleri görebilirsin.
- **First Steps** Sunroot ek, Berrybean tohumunu seç, Berrybean ek ve iki türden de ürün topla. Sıra serbest. Liste kapalıyken de ilerleme sayılır. Dördünü tamamlayınca tek seferde 100 Gold alırsın. Önceki sürümde tamamladıysan ödül ilk açılışta gelir.
- **Shop** pazar tezgâhından veya B ile açılır. Buy sekmesinden tohum ve pet maması al, Sell sekmesinden ürün sat. Her üründe birim fiyat ve stok görünür. Adedi o ürünün − ve + düğmeleriyle değiştir. +5 bütçenin yettiği kadar, en fazla beş adet ekler. All yalnızca o ürünün tüm stoğunu seçer. Birkaçını saklamak için − ile azalt. Buy veya Sell düğmesinde ödeyeceğin ya da alacağın toplam Gold gösterilir. İşlem için bu düğmeye dokun. Tüm petler aynı mamayı yer. Pets menüsünden petlerini besleyebilirsin.
- **First Helper** ve **Gear Up** aynı anda açılır. First Helper için Pippo’yu yumurtadan çıkar, Pets ekranından besle, sonra Pippo kartını açıp ortak stoktan bir tohuma dokun. Pippo ilk otomatik ekimi yaptığında 50 Gold kazanırsın. Tüm tarhlar doluysa birini hasat et. Görev düğmesi her adımda ilgili ekrana götürür.
- **Gear Up** tarım görevinden sonra açılır. Open Gear ile göğüslük ve kaskı en az seviye 2 yap. Önceki yükseltmeler sayılır. İki hedef tamamlanınca 100 Gold otomatik eklenir.
- **Gear** için sağ üstteki Gold göstergesine dokun veya G tuşuna bas. Kılıç ve kalkan solda, dört zırh parçası sağda görünür. Helmet, Chestplate, Gloves ve Boots ayrı ayrı seviye 1 başlar. Her parçanın katkısı Defense toplamına eklenir. Upgrade ile maliyeti ince, Confirm ile onayla. Savaş etkileri zindan bölümünde kullanılacak.
- **Çapalama** için hasattan sonra çapa simgeli tarha dokun. Bu işlem tohum harcamaz. Hazırlanan tarha seçtiğin tohumla tekrar dokunarak ekim yap. Yeni çiftlikte ilk ekim için toprak hazırdır.
- **Sulama** için büyüyen ürüne bir kez dokun. Sulama kabı simgesi kaybolur ve toprak koyulaşır. Tekrar dokununca kalan süreyi görürsün. Sulama kabı süreyi %5 kısaltır. Sulama isteğe bağlıdır.
- **Araçlar** dokuz envanter yuvasını kullanmaz. Karakterin elinde çapalama sırasında çapa, sulamada sulama kabı, ekimde tohum paketi ve hasatta topladığı ürün görünür. İş bitince seçili yuvaya döner. Çapa ve sulama kabı sabittir ve Gear ekranında yer almaz.
- **Mac** üzerinde WASD veya ok tuşlarıyla hareket et. E ya da boşluk yakındaki tarhla etkileşir. M kontrol modunu değiştirir. Eski sürüm çalışıyorsa Godot’ta durdurup yeniden başlat.
- **Kayıt** Güncel çiftlik, envanter, petler, görevler ve Gold bakiyesi saklanır. Güncel kayıt açılamazsa yedeği denenir. Geliştirme aşamasında eski kayıt biçimleri dönüştürülmez.

Kahramanın zindana isteğe bağlı katılımı ileri bir sürüme bırakıldı.

[Denge ayarları](game/economy.gd) · [Gelir ve gider tablosu](04-Han-ve-Ekonomi.md)

## Okuma rehberi

| Belge | Yanıtladığı soru |
| --- | --- |
| [01 · Kararlar](01-Kararlar.md) | Neler kesinleşti, hangi konuları konuşacağız? |
| [02 · Oyun konsepti](02-Oyun-Konsepti.md) | İlk 15 dakikada oyuncunun başından ne geçiyor? |
| [03 · Yaratıklar ve oynanış](03-Yaratiklar-ve-Oynanis.md) | Petler nasıl gelişiyor? Çiftlik, antrenman ve sefer nasıl bağlanıyor? |
| [04 · Han ve ekonomi](04-Han-ve-Ekonomi.md) | Hana yapılan yatırım ne kadar kazandırır? Özel petler nasıl açılır? |
| [05 · Rakipler](05-Rakipler.md) | Yedi oyunda hangi mekanikler var, neyi farklı deneyebiliriz? |
| [06 · Görsel tasarım](06-Gorsel-Tasarim.md) | Çiftlik telefonda nasıl görünecek? Yaratıklar nasıl hareket edecek? |
| [07 · Geliştirme standartları](07-Gelistirme-Standartlari.md) | Kararlar, AI üretimi, kayıtlar ve testler nasıl yönetilecek? |

## Çalışma düzeni

Her bölümde önce bir oyuncu eylemini baştan sona çalıştıracağız. Aynı sahnede görselleri ve hareketleri iyileştirip test sonucunu kaydettikten sonra sıradaki bölüme geçeceğiz.
