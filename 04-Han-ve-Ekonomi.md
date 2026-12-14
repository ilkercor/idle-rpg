# Han, mutfak ve ekonomi

## Gold döngüsü ve otomasyon planı

Yatırımları aynı süre içinde kazanılan net Gold ve oyuncunun elle yaptığı iş sayısıyla değerlendir. Net kazanç için ürünlerin satış değerinden kullanılan tohum ve mama maliyetini düş. Tek seferlik görev ödüllerini düzenli gelire katma. Bir yükseltmenin geri ödeme süresini hesaplarken yalnızca sağladığı ek kazancı kullan.

**Mevcut örnek.** Dört tarhta on tur, 40 tohum harcar. Tüm ürünler satılırsa Sunroot 80, Berrybean 120 Gold bırakır. Dört çalışan pet için bir günlük 8 Gold mama giderini de düşünce sırasıyla 72 ve 112 Gold kalır. Hesap bir oyun günü içinde tamamlanan on turu, temel petleri ve aynı fiyatlarla yenilenen tohumları varsayar.

Figgy’nin ilk yükseltmesi 20 Gold tutar. On hasatta bir ek ürün verdiği için yalnızca Sunroot ekilirse 50, yalnızca Berrybean ekilirse 30 hasatta maliyetini karşılar. Miso ise ilk seviyede dört tarhın ürününü tek seferde taşıyabilir. Çantada ürün birikmiyorsa kapasite artışı geliri artırmaz.

### Pazar tezgâhı ve ticaret petleri · v0.15.0

Tezgâh kütüğün altında. Çit, tezgâhın önündeki geçidin güneyinde. Shop düğmesiyle aynı ekranı açar. Tallywhisk ve Nibby için otomasyon ayarları **Pets** ekranında kendi kartlarında bulunur. Her yolculuk tek yönde 4 saniye sürer.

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
2. **Yeni yatırımlar.** Üretim arttıkça tarh genişletme ve han mutfağı yeni harcama alanları açabilir. Her otomasyon ayrı açılıp kapatılabilmeli. Fiyatlar oyun testleriyle belirlenecek.

## Tarla yükseltmeleri

**Shop → Fields** tüm tarhları birlikte geliştirir. Seviye hasat anında okunur. Elle hasat ve Figgy aynı olasılıkları kullanır. Çoklu hasatta aralıktaki her sayı eşit olasılıkla seçilir. Diğer hasatlarda tek ürün çıkar. Figgy’nin eğitim bonusu bu hesaptan sonra eklenir.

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
| Gear Up | +100 Gold | First Steps sonrası sulama kabı ≥ 3, göğüslük ve kask ≥ 2 olunca bir kez | `REWARDS.gear_up` |
| Sulama kabı | −30 × mevcut seviye | Onaylanan her yükseltme | `UPGRADE_BASE.watering_can` |
| Kılıç | −30 × mevcut seviye | Onaylanan her yükseltme | `UPGRADE_BASE.sword` |
| Kalkan | −30 × mevcut seviye | Onaylanan her yükseltme | `UPGRADE_BASE.shield` |
| Kask | −30 × mevcut seviye | Onaylanan her yükseltme | `UPGRADE_BASE.helmet` |
| Göğüslük | −30 × mevcut seviye | Onaylanan her yükseltme | `UPGRADE_BASE.chestplate` |
| Eldiven | −30 × mevcut seviye | Onaylanan her yükseltme | `UPGRADE_BASE.gloves` |
| Bot | −30 × mevcut seviye | Onaylanan her yükseltme | `UPGRADE_BASE.boots` |

**Gear Up bütçesi.** Seviye 1’den başlayan oyuncu sulama kabına 90, göğüslük ve kaska 30’ar Gold harcar. İlk ödülün üzerine 50 Gold gerekir. Mevcut yükseltmeler yeniden satın alınmaz.

**Deneme bütçesi.** Oyuncu 100 Gold ile üç farklı ekipmanı seviye 2 yaparsa 10 Gold kalır. Tek ekipmanı seviye 3 yaparsa da 10 Gold kalır. Ürün satışları tekrar eden Gold geliridir. Dört zırh parçasını seviye 2 yapmak 120 Gold, sulama kabı, kılıç ve kalkanla birlikte yedi ekipmanı yükseltmek 210 Gold tutar. Yeni görev dizileri veya satışlar eklenirken bu farkı yeniden değerlendir. Sonraki görev dizileri kendi ödül kimliklerini kullanmalı. First steps yalnızca tarımı öğretir.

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

Her kat 2 Gold ve kat numarasındaki her tam onluk için 1 Gold verir. 10’un katlarında toplam ödül 3 katına, 100’ün katlarında 6 katına çıkar. Push ve Farm aynı ödülü verir.

`TRAINING` kademeleri 20, 40, 60 ve 80 Gold. Her kademe Dewbun için +2 sulama puanı, Pippo için 1 saniye büyüme indirimi, Figgy için 10 hasatta 1 ek ürün, Miso için 1 ek taşıma kapasitesi ve Toastuft için kuluçka hızına 5 yüzde puan sağlar.

Fiyatlar `BUY` ve `SELL` tablolarından okunur. Hasat tohum vermez. Her satış türü gelir, her satın alma türü gider olarak kaydedilir. Hiç ekili tarh, tohum ve satılabilir ürün kalmadıysa ve Gold bir Sunroot tohumuna yetmiyorsa Shop tek ücretsiz Sunroot tohumu sunar.

### Ekipman ve süre

- **Çapa** her hasattan sonra zorunludur. Yeni çiftlikteki dört tarh ilk ekime hazır gelir. Çapalama tohum harcamaz. Temel büyüme süresi 30 saniye, çapanın sabit avantajı 3 saniyedir. Çapa Gear dışında kalır ve yükseltilemez. Ayarlar `GROW_SECONDS` ve `HOE_SECONDS` içinde tutulur.
- **Sulama** isteğe bağlıdır. Ürün başına tek uygulama, çapa etkisi sonrası toplam büyüme süresini kısaltır. İlk seviye %5, ikinci %7, üçüncü %9 avantaj sağlar. Deneme değerleri `WATER_START_PERCENT`, `WATER_POINTS_PER_LEVEL` ve `WATER_TOOL_CAP` ile belirlenir. Kap tek başına en fazla %40 kazandırır.
- **Örnek** İlk ekimde 30 saniye sulamayla 28,5 saniyeye iner. Sonraki ekimlerde çapa süreyi 27 saniyeye düşürür. Seviye 1 sulama 1,35 saniye daha kazandırır ve ürün 25,65 saniyede olgunlaşır. Geç sulamada süre dolarsa ürün hemen hasada hazır olur. İkinci sulama, aracı yükseltme veya oyuna yeniden girme aynı ürünün bonusunu artırmaz.
- **Dewbun** ilk Pet Food ile büyür. O gün beslenmiş bir yetişkin sulamaya `DEWBUN_POINTS` kadar katkı verir. İlk seviyede %5 + 5 puan = %10. Toplam sınır `WATER_TOTAL_CAP` ile %60.
- **Toastuft** diğer petlerle aynı mamayı yer. İlk yumurta anında açılır. Sonraki kuluçkalar normalde 30 saniye sürer. Tok ve görevdeki Toastuft kuluçka hızını başlangıçta %25, son kademede %45 artırır. Yeni petin çalışabilmesi için mama gerekir.
- **Pippo** tarh başına bir tohum harcar. **Figgy** olgun tarhlardaki tüm ürünleri toplar. Ürünler Figgy’nin çantasından elle alındığında veya Miso sandığa teslim ettiğinde satışa açılır. Taşıma kapasitesi LOAD_LIMIT, tek yön süresi TRIP_SECONDS değerinden gelir.
- **Kılıç** saldırı, **kalkan, kask, göğüslük, eldiven ve bot** savunma sağlar. Her parça için `STAT_PER_LEVEL` seviye başına 1 puan verir. Toplam savunma başlangıçta 5, kalkan dahil beş parça da seviye 2 olduğunda 10 olur. Aynı kılıç seviye 1000 olduğunda örneğin 1000 saldırı gösterir. 1000 bir üst sınır değildir. Savaş ve gerçek hasar hesabı sonraki aşamada ele alınacak.
- Gold ile yükseltme ve maliyet eğrisi deneme amaçlıdır. Pet seviyesi yalnızca Gold ile yükselir.

## Sonraki bölümler için taslak

Aşağıdaki han, dükkân ve zindan değerleri henüz oynanabilir ekonomiye dahil değil. Gerçek parayla satılacak ürünler veya fiyatlar seçilmedi.

## Hanın ilk gecesi

Üçüncü kattaki bekçi geçilince eski yol açılır. İlk konuk, mutfağın ocağını yakmaya yardım eden gezgin Mara’dır. Hanın ilk açılışında ayrıca inşaat bekleme süresi veya onarım ücreti önerilmiyor.

**Normal servis** — Oyuncu menüye hazır yemek ve içecek ayırır. Konuklar stoktan otomatik satın alır. Menüye ayrılmamış ürünler, yemlik ve sefer erzağı korunur. Stok bittiğinde servis durur, borç oluşmaz.

**Özel masa** — Defterde gezginin silueti, tarif ipucu, eksik malzemenin nereden geldiği ve verilecek shard görünür. Servis oyuncunun onayıyla yapılır. İlk konuk garantidir. Sonraki konuklar için keşfedilen yollar ve hazırlanan menü kullanılabilir. Oyuncu kaçırdığı konuğu defterden tekrar davet edebilir.

| Tarif | Girdi | Ekibe verilirse | Handa sunulursa |
| --- | --- | --- | --- |
| Berry Fizz | 2 Berrybean | Henüz belirlenmedi | Normal satıştan 12 Gold |
| Lantern Broth | 1 Sunroot ve 1 Mooncap | Bir sefer boyunca zehir direnci | Normal satıştan 24 Gold veya Mara’ya özel servis ve shard ödülü |

Özel servis satış gelirini de verir. Yemek tek porsiyondur. Aynı porsiyonu hem satıp hem ekibe veremeyiz. Sipariş ekranında son porsiyon uyarısı ve iki eylemin sonucu yan yana görünür.

## Giriş pazarında ne satılır?

**12 Aralık 2026 · Öneri.** [Zindan lobisindeki](02-Oyun-Konsepti.md) iki tezgâh temel ihtiyaçları karşılar. İlerleme için ilk alışveriş zorunlu tutulmaz.

| Satıcı | İlk karşılaşma | İlerledikçe |
| --- | --- | --- |
| Seed Shop | Sunroot ve Berrybean tohumları | Açılan yollardan yeni bitki çeşitleri gelir. |
| Pet Food | Tüm petlere uygun tek mama | Temel yumurtalar Egg shop ekranında açılır. |
| Handaki özel konuk | Han açılınca Mara sipariş verir. | Mossbell gibi konuklara özel türler ilgili siparişle açılır ve normal tezgâha girmez. |

**Tekrar alışveriş.** Oyuncu tohumcuyla tanıştıktan sonra daha önce aldığı tohumu tarhın ekim menüsünden aynı Gold fiyatıyla yeniden sipariş edebilir. Yeni çeşitleri keşfetmek için tezgâha uğrar. Ücretsiz tohum için Farm Shop koşulları uygulanır.

## Özel pet shard’ları

Her özel savaş peti için ayrı bir sayaç tutulur. Unlock aynı türden 6 shard tüketir. Shard’lar satılmaz ve türler arasında dönüştürülmez. Fazlası saklanır. [Katlar ve oranlar](README.md#battle-collection) ilk denge değerleridir. Altı özel petin tamamını beslemek günlük 6 mama daha gerektirir. 16 petin tamamı için günlük toplam 32 Gold gerekir.

Han açıldığında özel servisler aynı sayaçlara katkı sağlayabilir. Örneğin Mara’ya Lantern Broth vermek 1 Briaruff shard’ı kazandırabilir. İlk shard zindandan gelir. Pet Center içinde tok bir savaş peti, keşfedilmiş bir tür için her 300 saniyede 1 shard üretebilir. Bu sırada sefere katılamaz.

## Kaynakların dolaşımı

| Kaynak | Geldiği yer | Başlıca kullanımı |
| --- | --- | --- |
| Gold | First steps, kat ödülleri, normal ve özel servis, fazla hasat | Tohum, bilinen türden yumurta, ekipman geliştirme |
| Sunroot, Berrybean | Tarla | Besleme, antrenman, tarif, satış |
| Mooncap | İkinci kat ve tekrar seferleri | Özel tarif |
| Geliştirme malzemesi | Zindan ganimeti | Kahramanın ekipmanı |

**Tıkanmayı önleme** — Kaynaklar tamamen tükendiğinde Shop yardım tohumu sunar. Kahraman ilk katı yem ve giriş ücreti olmadan tekrarlayabilir. İlk Mooncap garantidir ve ikinci kattan yeniden alınabilir. Özel yemek kullanılırsa müşteri bekler. Hiçbir temel kaynak yalnızca han açıldıktan sonra alınan bir yaratığa bağlı kalmaz.

## Gelir modeli için sınır önerileri

- Kesinleşen model ücretsiz erişim, oyun içi satın almalar ve isteğe bağlı ödüllü reklamlar.
- İlk ürün adayları han cephesi, yaratık aksesuarları ve mevsimlik tarh görünümleri. Bir ürünün ne verdiği satın almadan önce görünür.
- Ödüllü reklam için örnek teklif, normal servis kazancını aldıktan sonra tek seferlik ek bahşiş. Reklam reddedilirse veya yüklenmezse temel kazanç korunur.
- Özel pet shard’larını oynayarak elde edilebilir tutalım. Ücretli rastgele yumurta, zorunlu reklam ve açlık cezasını kaldırmak için ödeme bu taslakta yok.
- Önce reklamsız ve satın almasız akışı test edelim. Ürün fiyatları, reklam sıklığı ve sağlayıcılar daha sonra değerlendirilecek.
