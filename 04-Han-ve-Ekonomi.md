# Han, mutfak ve ekonomi

## Çalışan ekonomi · v0.8

**Dengeyi değiştirmek için [game/economy.gd](game/economy.gd) dosyasını düzenle.** Aşağıdaki tablolar 13 Aralık 2026 ayarlarını açıklar. Oyun tutarları doğrudan bu dosyadan okur. Yeni bir gelir veya gider eklerken o dosyaya ayrı bir kimlik, buraya da koşul ve sıklık ekle. Kayıt dosyasında kaynak başına kazanılan ve ekipman başına harcanan toplamlar bulunur. Bakiye bu iki toplamın farkıdır. Tutarları değiştirmek geçmiş işlemleri yeniden fiyatlandırmaz.

| İşlem | Oyuncuya etkisi | Ne zaman? | Ayar |
| --- | ---: | --- | --- |
| Yeni çiftlik | 0 Gold | Henüz ödül ve harcama yok | Boş hesap |
| First steps | +100 Gold | Dört tarım görevi birlikte bitince kayıt başına bir kez | `REWARDS.first_steps` |
| Gear Up | +100 Gold | First Steps sonrası sulama kabı ≥ 3, göğüslük ve kask ≥ 2 olunca bir kez | `REWARDS.gear_up` |
| Eski çapa harcaması iadesi | +Ödenen Gold | v3 veya v4 kaydından ilk geçişte | `hoe_refund` |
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
| Ürün | Hasatta ilgili türden 1 | Shop satışı veya yavrunun ilk öğünü | `HARVEST_CROP` |
| Ekipman | Başlangıçta tür başına bir kalıcı parça, seviye 1 | Tüketilmez ve yenisiyle değiştirilmez | `START_LEVEL` |

### Farm Shop

| Tür | Tohum veya yumurta alışı | Ürün satışı | Ekim başına net Gold |
| --- | ---: | ---: | ---: |
| Sunroot | 2 | 4 | 2 |
| Berrybean | 4 | 7 | 3 |
| Dewbun Egg | 40 | — | — |
| Cindercub Egg | 60 | — | — |

Fiyatlar `BUY` ve `SELL` tablolarından okunur. Hasat tohum vermez. Her satış türü gelir, her satın alma türü gider olarak kaydedilir. Satın alınan yumurtalar envantere girer. Yuva bir işlemde tek yumurta tüketir. Hiç ekili tarh, tohum ve satılabilir ürün kalmadıysa ve Gold bir Sunroot tohumuna yetmiyorsa Shop tek ücretsiz Sunroot tohumu sunar.

### Ekipman ve süre

- **Çapa** her hasattan sonra zorunludur. Yeni çiftlikteki dört tarh ilk ekime hazır gelir. Çapalama tohum harcamaz. Temel büyüme süresi 30 saniye, çapanın sabit avantajı 3 saniyedir. Çapa Gear dışında kalır ve yükseltilemez. Ayarlar `GROW_SECONDS` ve `HOE_SECONDS` içinde tutulur.
- **Sulama** isteğe bağlıdır. Ürün başına tek uygulama, çapa etkisi sonrası toplam büyüme süresini kısaltır. İlk seviye %5, ikinci %7, üçüncü %9 avantaj sağlar. Deneme değerleri `WATER_START_PERCENT`, `WATER_POINTS_PER_LEVEL` ve `WATER_TOOL_CAP` ile belirlenir. Kap tek başına en fazla %40 kazandırır.
- **Örnek** İlk ekimde 30 saniye sulamayla 28,5 saniyeye iner. Sonraki ekimlerde çapa süreyi 27 saniyeye düşürür. Seviye 1 sulama 1,35 saniye daha kazandırır ve ürün 25,65 saniyede olgunlaşır. Geç sulamada süre dolarsa ürün hemen hasada hazır olur. İkinci sulama, aracı yükseltme veya oyuna yeniden girme aynı ürünün bonusunu artırmaz.
- **Dewbun** bir Sunroot ile büyür. Aktif yetişkin sulamaya `DEWBUN_POINTS` kadar katkı verir. İlk seviyede %5 + 5 puan = %10. Toplam sınır `WATER_TOTAL_CAP` ile %60.
- **Cindercub** bir Berrybean ile büyür. Aktif yetişkin yeni kuluçka süresini `HATCH_SECONDS` değerinden `WARMTH_SECONDS` kadar düşürür. İlk yumurta anında açılır. Sonrakiler 30 saniye, katkıyla 24 saniyedir. İki farklı başlangıç yumurtası bir defaya mahsus ücretsizdir. Ek kuluçka bedeli yoktur.
- **Kılıç** saldırı, **kalkan, kask, göğüslük, eldiven ve bot** savunma sağlar. Her parça için `STAT_PER_LEVEL` seviye başına 1 puan verir. Toplam savunma başlangıçta 5, kalkan dahil beş parça da seviye 2 olduğunda 10 olur. Eski tek zırhın seviyesi ve Gold harcaması göğüslüğe geçer. Aynı kılıç seviye 1000 olduğunda örneğin 1000 saldırı gösterir. 1000 bir üst sınır değildir. Savaş ve gerçek hasar hesabı sonraki aşamada ele alınacak.
- Gold ile yükseltme ve maliyet eğrisi deneme amaçlıdır. Zindan malzemesi veya kullanıma bağlı deneyim ileride değerlendirilebilir.

## Sonraki bölümler için taslak

Aşağıdaki han, dükkân ve zindan değerleri henüz oynanabilir ekonomiye dahil değil. Gerçek parayla satılacak ürünler veya fiyatlar seçilmedi.

## Hanın ilk gecesi

Üçüncü kattaki bekçi geçilince eski yol açılır. İlk konuk, mutfağın ocağını yakmaya yardım eden gezgin Mara’dır. Hanın ilk açılışında ayrıca inşaat bekleme süresi veya onarım ücreti önerilmiyor.

**Normal servis** — Oyuncu menüye hazır yemek ve içecek ayırır. Konuklar stoktan otomatik satın alır. Menüye ayrılmamış ürünler, yemlik ve sefer erzağı korunur. Stok bittiğinde servis durur, borç oluşmaz.

**Özel masa** — Defterde gezginin silueti, tarif ipucu, eksik malzemenin nereden geldiği ve karşılaşılacak yumurta görünür. Servis oyuncunun onayıyla yapılır. İlk konuk garantidir. Sonraki konuklar için keşfedilen yollar ve hazırlanan menü kullanılabilir. Oyuncu kaçırdığı konuğu defterden tekrar davet edebilir.

| Tarif | Girdi | Ekibe verilirse | Handa sunulursa |
| --- | --- | --- | --- |
| Berry Fizz | 2 Berrybean | Bir antrenmanda ek deneyim | Normal satıştan 12 Gold |
| Lantern Broth | 1 Sunroot ve 1 Mooncap | Bir sefer boyunca zehir direnci | Normal satıştan 24 Gold veya Mara’ya özel servis ve yumurta teklifi |

Özel servis satış gelirini de verir. Yemek tek porsiyondur. Aynı porsiyonu hem satıp hem ekibe veremeyiz. Sipariş ekranında son porsiyon uyarısı ve iki eylemin sonucu yan yana görünür.

## Giriş pazarında ne satılır?

**12 Aralık 2026 · Öneri.** [Zindan lobisindeki](02-Oyun-Konsepti.md) iki tezgâh temel ihtiyaçları karşılar. İlerleme için ilk alışveriş zorunlu tutulmaz.

| Satıcı | İlk karşılaşma | İlerledikçe |
| --- | --- | --- |
| Seed Shop | Sunroot ve Berrybean tohumları | Açılan yollardan yeni bitki çeşitleri gelir. |
| Egg Shop | Dewbun ve Cindercub yumurtaları | Yeni bölgelerden standart türler gelir. Satın almadan önce türü ve yeteneği görünür. |
| Handaki özel konuk | Han açılınca Mara sipariş verir. | Mossbell gibi konuklara özel türler ilgili siparişle açılır ve normal tezgâha girmez. |

**Tekrar alışveriş.** Oyuncu tohumcuyla tanıştıktan sonra daha önce aldığı tohumu tarhın ekim menüsünden aynı Gold fiyatıyla yeniden sipariş edebilir. Yeni çeşitleri keşfetmek için tezgâha uğrar. Ücretsiz tohum için Farm Shop koşulları uygulanır.

## İlk özel yumurtayı satın almak

Bu örnekte “parayla” ifadesi oyun içinde kazanılan **Gold** anlamında kullanılıyor. Başlangıç hayvanları ücretsiz ve türleri belli. Dükkânda temel türler, gezginlerde belirli özel türler var.

| İşlem | Değişim | Bakiye |
| --- | ---: | ---: |
| First steps tamamlandı | +100 | 100 |
| İlk üç katın ilk tamamlama ödülleri | +15, +20, +25 | 160 |
| İsteğe bağlı ekipman geliştirme | −30 | 130 |
| Mara’ya çorba servisi | +24 | 154 |
| Mossbell Egg | −110 | 44 |

Geliştirme alan oyuncu da örnek rotada yumurtayı alabiliyor. Başka alışveriş yapmışsa yumurta defterde aynı fiyata bekler. Üç yükseltmeye toplam 90 Gold harcarsa aynı rotada yumurta için 16 Gold eksik kalır. Han testinde tekrar eden gelirle bu açığın ne kadar sürede kapandığını ölçelim.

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
- Özel konuk yumurtalarını oynayarak elde edilebilir tutalım. Ücretli rastgele yumurta, zorunlu reklam ve açlık cezasını kaldırmak için ödeme bu taslakta yok.
- Önce reklamsız ve satın almasız akışı test edelim. Ürün fiyatları, reklam sıklığı ve sağlayıcılar daha sonra değerlendirilecek.
