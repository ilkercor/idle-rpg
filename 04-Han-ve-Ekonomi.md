# Han ve ekonomi

## Gold döngüsü ve otomasyon planı

Yatırımları aynı süre içinde kazanılan net Gold ve oyuncunun elle yaptığı iş sayısıyla değerlendir. Net kazanç için ürünlerin satış değerinden kullanılan tohum ve mama maliyetini düş. Tek seferlik görev ödüllerini düzenli gelire katma. Bir yükseltmenin geri ödeme süresini hesaplarken yalnızca sağladığı ek kazancı kullan.

**Mevcut örnek.** Dört tarhta on tur, 40 tohum harcar. Tüm ürünler satılırsa Sunroot 80, Berrybean 120 Gold bırakır. Dört çalışan pet için bir günlük 8 Gold mama giderini de düşünce sırasıyla 72 ve 112 Gold kalır. Hesap bir oyun günü içinde tamamlanan on turu, temel petleri ve aynı fiyatlarla yenilenen tohumları varsayar.

Figgy’nin ilk yükseltmesi 20 Gold tutar. On hasatta bir ek ürün verdiği için yalnızca Sunroot ekilirse 50, yalnızca Berrybean ekilirse 30 hasatta maliyetini karşılar. Miso ise ilk seviyede dört tarhın ürününü tek seferde taşıyabilir. Çantada ürün birikmiyorsa kapasite artışı geliri artırmaz.

### Pazar tezgâhı ve ticaret petleri · v0.15.0

Tezgâh kütüğün altında. Çit, tezgâhın önündeki geçidin güneyinde. Tezgâha dokununca Shop açılır. Tallywhisk ve Nibby için otomasyon ayarları **Pets** ekranında kendi kartlarında bulunur. Her yolculuk tek yönde 4 saniye sürer.

| Seviye | Tallywhisk kapasitesi | Satış bonusu | Nibby kapasitesi |
| --- | ---: | ---: | ---: |
| 1 | 5 | %0 | 5 |
| 2 | 10 | %2 | 10 |
| 3 | 15 | %5 | 20 |
| 4 | 25 | %8 | 35 |
| 5 | 40 | %12 | 50 |

Tallywhisk yalnızca izin verilen ürünlerin sandıktaki fazlasını yükler. Satışta küsurat bir sonraki ödemeye devreder. Nibby seçilen tohumu önce stoktan alır. Bütçe çantayı doldurmaya yetmezse karşılayabildiği kadar satın alır. Başlangıçta satışlar kapalı, tohum Sunroot, tedarik eşiği 4 ve rezerv 20 Gold. Ürün ve Gold ayarları yeni yükler için geçerlidir.

### Sıradaki otomasyonlar · taslak

1. **Günlük besleme.** Oyuncunun seçtiği petler gün başında stoktan birer mama tüketir. Mama biterse mevcut uyku davranışı korunur. Otomatik mama alışında da aynı Gold rezervi geçerlidir.
2. **Yeni yatırımlar.** Üretim arttıkça tarh genişletme ve han masaları ve çalışanlar yeni harcama alanları açabilir. Her otomasyon ayrı açılıp kapatılabilmeli. Fiyatlar oyun testleriyle belirlenecek.

## Tarla yükseltmeleri

Tarhların sağındaki **FARM ↑** tabelasından açılan yükseltme ekranı tüm tarhları birlikte geliştirir. Seviye hasat anında okunur. Elle hasat ve Figgy aynı olasılıkları kullanır. Çoklu hasatta aralıktaki her sayı eşit olasılıkla seçilir. Diğer hasatlarda tek ürün çıkar. Figgy’nin eğitim bonusu bu hesaptan sonra eklenir.

| Seviye | Bu seviyeye geçiş | Çoklu hasat | Çoklu hasatta toplam | Ortalama ürün |
| --- | ---: | ---: | ---: | ---: |
| 1 | Başlangıç | %0 | — | 1 |
| 2 | 60 Gold | %10 | 2 | 1,10 |
| 3 | 150 Gold | %20 | 2–3 | 1,30 |
| 4 | 350 Gold | %30 | 2–4 | 1,60 |
| 5 | 750 Gold | %40 | 2–5 | 2,00 |

## Çalışan ekonomi · v0.16.0

**Dengeyi değiştirmek için [game/economy.gd](game/economy.gd) dosyasını düzenle.** Aşağıdaki tablolar 13 Aralık 2026 ayarlarını açıklar. Oyun tutarları doğrudan bu dosyadan okur. Yeni bir gelir veya gider eklerken o dosyaya ayrı bir kimlik, buraya da koşul ve sıklık ekle. Kayıt dosyasında kaynak başına kazanılan ve ekipman başına harcanan toplamlar bulunur. Bakiye bu iki toplamın farkıdır. Tutarları değiştirmek geçmiş işlemleri yeniden fiyatlandırmaz.

| İşlem | Oyuncuya etkisi | Ne zaman? | Ayar |
| --- | ---: | --- | --- |
| Yeni çiftlik | 0 Gold | Henüz ödül ve harcama yok | Boş hesap |
| First steps | +100 Gold | Dört tarım görevi birlikte bitince kayıt başına bir kez | `REWARDS.first_steps` |
| First Helper | +50 Gold | First Steps sonrası Pippo’nun ilk otomatik ekimi için bir kez | `REWARDS.first_helper` |
| Gear Up | +100 Gold | First Steps sonrası göğüslük ve kask ≥ 2 olunca bir kez | `REWARDS.gear_up` |
| Kılıç | −30 × mevcut seviye | Onaylanan her yükseltme | `UPGRADE_BASE.sword` |
| Kalkan | −30 × mevcut seviye | Onaylanan her yükseltme | `UPGRADE_BASE.shield` |
| Kask | −30 × mevcut seviye | Onaylanan her yükseltme | `UPGRADE_BASE.helmet` |
| Göğüslük | −30 × mevcut seviye | Onaylanan her yükseltme | `UPGRADE_BASE.chestplate` |
| Eldiven | −30 × mevcut seviye | Onaylanan her yükseltme | `UPGRADE_BASE.gloves` |
| Bot | −30 × mevcut seviye | Onaylanan her yükseltme | `UPGRADE_BASE.boots` |

**Gear Up bütçesi.** Seviye 1’den başlayan oyuncu göğüslük ve kaska 30’ar Gold harcar. First Steps ödülünden 40 Gold kalır. Gear Up ödülüyle bakiye 140 Gold olur. Mevcut yükseltmeler yeniden satın alınmaz.

**Deneme bütçesi.** Oyuncu 100 Gold ile üç farklı ekipmanı seviye 2 yaparsa 10 Gold kalır. Tek ekipmanı seviye 3 yaparsa da 10 Gold kalır. Ürün satışları tekrar eden Gold geliridir. Dört zırh parçasını seviye 2 yapmak 120 Gold, kılıç ve kalkanla birlikte altı ekipmanı yükseltmek 180 Gold tutar. Yeni görev dizileri veya satışlar eklenirken bu farkı yeniden değerlendir. Sonraki görev dizileri kendi ödül kimliklerini kullanmalı. First steps yalnızca tarımı öğretir.

| Kaynak | Giriş | Çıkış | Ayar |
| --- | --- | --- | --- |
| Sunroot ve Berrybean tohumu | Başlangıçta sırasıyla 6 ve 3, ardından Shop | Ekimde 1 | `START_SEEDS`, `BUY`, `SEED_COST` |
| Ürün | Tarla seviyesine göre 1–5, ayrıca Figgy bonusu | Shop satışı | `FIELD_COST`, `EXTRA_CHANCE_PER_LEVEL` |
| Ekipman | Başlangıçta tür başına bir kalıcı parça, seviye 1 | Tüketilmez ve yenisiyle değiştirilmez | `START_LEVEL` |

### Farm Shop

| Tür | Alış | Ürün satışı | Ekim başına net Gold |
| --- | ---: | ---: | ---: |
| Sunroot | 2 | 4 | 2 |
| Berrybean | 4 | 7 | 3 |
| Pet Food | 2 | — | — |

Temel yumurtalar Egg shop ekranında tür başına bir defa açılır. `UNLOCK` fiyatları Dewbun için 30, Pippo için 35, Figgy için 50, Miso için 60, Toastuft için 25, Tallywhisk için 100 ve Nibby için 150 Gold. Yedi çiftlik petinin günlük mama gideri 14 Gold. Yedi Sunroot satışının tohum maliyeti sonrası net geliri bu tutarı karşılar.

Mossnug 25, Fangsy 30 ve Puffina 30 Gold karşılığında açılır. On petin günlük toplam mama maliyeti 20 Gold’dur. Savaş petlerinde seviye sınırı yoktur. Her yükseltme mevcut seviye × 15 Gold tutar. Revirde otomatik iyileşme ücretsizdir. Anında iyileştirme yaralı pet başına 5 Gold’dur. Toplu işlemde bekleyenler dahil toplam yaralı sayısı üzerinden ücret alınır.

İlk zindan dönüşünde **Into the Depths** 6 Mendingpaw shardı verir. **Piece by Piece** shard ile ilk pet açıldığında 50 Gold, **A Helping Paw** Mendingpaw 3. seviyeye ulaştığında 100 Gold verir. Üç ödül de tek seferliktir. Mendingpaw’ın günlük maması 2 Gold, dört yükseltmesi toplam 200 Gold tutar. Beslendiği gün tedavi süresini seviye başına %10 kısaltır. 5. seviyede normal yenilgi 90, boss yenilgisi 150, yaralı dönüşü 30 saniye sürer. Ücretli tedavinin fiyatı değişmez.

Her kat 2 Gold ve kat numarasındaki her tam onluk için 1 Gold verir. 10’un katlarında toplam ödül 3 katına, 100’ün katlarında 6 katına çıkar. Push ve Farm aynı ödülü verir.

`TRAINING` kademeleri 20, 40, 60 ve 80 Gold. Her kademe Dewbun için +2 sulama puanı, Pippo için 1 saniye büyüme indirimi, Figgy için 10 hasatta 1 ek ürün, Miso için 1 ek taşıma kapasitesi ve Toastuft için dağıtım yürüyüş hızına 15 yüzde puan sağlar.

Fiyatlar `BUY` ve `SELL` tablolarından okunur. Hasat tohum vermez. Her satış türü gelir, her satın alma türü gider olarak kaydedilir. Hiç ekili tarh, tohum ve satılabilir ürün kalmadıysa ve Gold bir Sunroot tohumuna yetmiyorsa Shop tek ücretsiz Sunroot tohumu sunar.

### Ekipman ve süre

- **Çapa** her hasattan sonra zorunludur. Yeni çiftlikteki dört tarh ilk ekime hazır gelir. Çapalama tohum harcamaz. Temel büyüme süresi 30 saniye, çapanın sabit avantajı 3 saniyedir. Çapa Gear dışında kalır ve yükseltilemez. Ayarlar `GROW_SECONDS` ve `HOE_SECONDS` içinde tutulur.
- **Sulama** isteğe bağlıdır. Ürün başına tek uygulama, çapa etkisi sonrası toplam büyüme süresini kısaltır. Sulama kabının temel etkisi %5’tir (`WATER_START_PERCENT`).
- **Örnek** İlk ekimde 30 saniye sulamayla 28,5 saniyeye iner. Sonraki ekimlerde çapa süreyi 27 saniyeye düşürür. Sulama 1,35 saniye daha kazandırır ve ürün 25,65 saniyede olgunlaşır. Geç sulamada süre dolarsa ürün hemen hasada hazır olur. İkinci sulama veya oyuna yeniden girme aynı ürünün bonusunu artırmaz.
- **Dewbun** ilk Pet Food ile büyür. O gün beslenmiş bir yetişkin sulamaya `DEWBUN_POINTS` kadar katkı verir. İlk seviyede %5 + 5 puan = %10. Toplam sınır `WATER_TOTAL_CAP` ile %60.
- **Toastuft** her gün 06.00’da eldeki mamayı kontrol eder ve aç pet sayısına göre eksik mamayı pazardan otomatik alır. En son kendisi yer. Aç kalsa da uyumaz. İlk yumurta anında, diğerleri 30 saniyede açılır.
- **Pippo** tarh başına bir tohum harcar. **Figgy** olgun tarhlardaki tüm ürünleri toplar. Ürünler Figgy’nin çantasından elle alındığında veya Miso sandığa teslim ettiğinde satışa açılır. Taşıma kapasitesi LOAD_LIMIT, tek yön süresi TRIP_SECONDS değerinden gelir.
- **Kılıç** saldırı, **kalkan, kask, göğüslük, eldiven ve bot** savunma sağlar. Her parça için `STAT_PER_LEVEL` seviye başına 1 puan verir. Toplam savunma başlangıçta 5, kalkan dahil beş parça da seviye 2 olduğunda 10 olur. Aynı kılıç seviye 1000 olduğunda örneğin 1000 saldırı gösterir. 1000 bir üst sınır değildir. Savaş ve gerçek hasar hesabı sonraki aşamada ele alınacak.
- Gold ile yükseltme ve maliyet eğrisi deneme amaçlıdır. Pet seviyesi yalnızca Gold ile yükselir.

## Han geliri

[Han dengesi](game/inn.gd) 1.000 Gold açılış bedeli ve üç çalışan içerir. Personel stok, ürün ve mama tüketmez. Gelir toplanmayı beklemeden cüzdana eklenir.

| Yatırım | Gold bedeli, sırayla | Etki |
| --- | --- | --- |
| Han 2–9 | 250, 500, 900, 1.500, 2.400, 3.600, 5.200, 7.200 | Her seviyede bir masa onarılır |
| Biscuit 2–5 | 150, 400, 900, 1.800 | Hazırlık 60 saniyeden 20 saniyeye düşer |
| Sprig 2–5 | 150, 400, 900, 1.800 | Servis 60 saniyeden 20 saniyeye düşer |
| Copper 2–5 | 150, 400, 900, 1.800 | Müşteri başına 5 Gold’dan 9 Gold’a çıkar |

Saatlik gelir = 3.600 × sağlam masa sayısı × ödeme / (hazırlık saniyesi + servis saniyesi). Başlangıçta 150 Gold/saat, tüm yükseltmeler tamamlandığında 7.290 Gold/saat kazanılır. İlk yatırım 6 saat 40 dakikada karşılanır. Fiyatlar deneme değerleridir.

Oyun kapalıyken en fazla 8 saat sayılır. Tamamlanan servisler eski oranla ödenir. Son servisin tamamlanan yüzdesi yükseltmeden sonra korunur. Görsel müşteri trafiği ve oyun içi saat hesaplamadan bağımsızdır.

## Giriş pazarında ne satılır?

**12 Aralık 2026 · Öneri.** [Zindan lobisindeki](02-Oyun-Konsepti.md) iki tezgâh temel ihtiyaçları karşılar. İlerleme için ilk alışveriş zorunlu tutulmaz.

| Satıcı | İlk karşılaşma | İlerledikçe |
| --- | --- | --- |
| Seed Shop | Sunroot ve Berrybean tohumları | Açılan yollardan yeni bitki çeşitleri gelir. |
| Pet Food | Tüm petlere uygun tek mama | Temel yumurtalar Egg shop ekranında açılır. |

**Tekrar alışveriş.** Oyuncu tohumcuyla tanıştıktan sonra daha önce aldığı tohumu tarhın ekim menüsünden aynı Gold fiyatıyla yeniden sipariş edebilir. Yeni çeşitleri keşfetmek için tezgâha uğrar. Ücretsiz tohum için Farm Shop koşulları uygulanır.

## Özel pet shard’ları

Her özel savaş peti için ayrı bir sayaç tutulur. Unlock aynı türden 6 shard tüketir. Shard’lar satılmaz ve türler arasında dönüştürülmez. Fazlası saklanır. [Katlar ve oranlar](README.md#battle-pets) ilk denge değerleridir. Altı özel petin tamamını beslemek günlük 6 mama daha gerektirir. 16 petin tamamı için günlük toplam 32 Gold gerekir.

Her özel savaş petinin ilk 6 shard’ı zindandan gelir. Kilidi açılmış ve tok bir özel savaş peti Pet Center’da her 300 saniyede yalnızca kendi türünden 1 shard üretir. Her seviye yükseltmesi Gold ücretine ek olarak o petin 1 shard’ını tüketir. Bu sırada sefere katılamaz.

## Kaynakların dolaşımı

| Kaynak | Geldiği yer | Başlıca kullanımı |
| --- | --- | --- |
| Gold | First steps, kat ödülleri, han geliri, fazla hasat | Tohum, bilinen türden yumurta, ekipman geliştirme |
| Sunroot, Berrybean | Tarla | Shop ve otomatik satış |
| Geliştirme malzemesi | Zindan ganimeti | Kahramanın ekipmanı |

**Tıkanmayı önleme** — Kaynaklar tamamen tükendiğinde Shop yardım tohumu sunar. Kahraman ilk katı yem ve giriş ücreti olmadan tekrarlayabilir. Hiçbir temel kaynak yalnızca han açıldıktan sonra alınan bir yaratığa bağlı kalmaz.

## Gelir modeli için sınır önerileri

- Kesinleşen model ücretsiz erişim, oyun içi satın almalar ve isteğe bağlı ödüllü reklamlar.
- İlk ürün adayları han cephesi, yaratık aksesuarları ve mevsimlik tarh görünümleri. Bir ürünün ne verdiği satın almadan önce görünür.
- Ödüllü reklam için örnek teklif, normal servis kazancını aldıktan sonra tek seferlik ek bahşiş. Reklam reddedilirse veya yüklenmezse temel kazanç korunur.
- Özel pet shard’larını oynayarak elde edilebilir tutalım. Ücretli rastgele yumurta, zorunlu reklam ve açlık cezasını kaldırmak için ödeme bu taslakta yok.
- Önce reklamsız ve satın almasız akışı test edelim. Ürün fiyatları, reklam sıklığı ve sağlayıcılar daha sonra değerlendirilecek.
