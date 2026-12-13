# IdleRPG

**Çiftlik v0.9.1 · Yeni ev çizimi · 13 Aralık 2026**  
Godot 4.8 · GDScript · Android öncelikli · iOS ikinci aşama · ABD pazarı · İngilizce · 2D pixel art

**Üzerinde konuştuğumuz fikir** — Yumurta çatlat, çiftliğinde yetiştirdiğin ürünlerle küçük bir ekip büyüt ve zindandan geçen ticaret yolunu aç. Hanında ağırladığın gezginler sana yeni türler getirsin.

## Eve gir ve uyu

Saat 06.00’da başlar. Bir gün 12 gerçek dakika sürer ve oyun kapalıyken de zaman geçer. Dışarıdaki ışık gün boyunca kademeli değişir.

Binanın solundaki eve, ardından yatağa dokun. Sleep bir sonraki 06.00’ya geçirir. Stay awake ile vazgeçebilirsin. Çıkmak için kırmızı paspasa dokun. Joystick modunda hedefe yaklaşıp etkileşim düğmesini kullanabilirsin.

Uyurken ekinler ve kuluçka atlanan süre kadar ilerler. Hasadı ve yumurtadan çıkarmayı sen yaparsın.

## İlk yavrunu çıkar

1. Sol üstten **Nest** düğmesini seç, N tuşuna bas veya çiftliğin sağındaki yuvaya git.
2. İlk kez açtığında Dewbun ve Cindercub yumurtaları hazır. İkisi de ücretsiz. İlk seçtiğin hemen çatlar. Diğer yumurtalar için **Incubate** seç. Sayaç bitince **Hatch now** ile yavruyu çıkar.
3. **Rename** ile ismini yaz ve **Save name** ile kaydet. Envanterinde Dewbun için bir Sunroot veya Cindercub için bir Berrybean varsa **Feed** ile besle. Besleme bir ürün harcar.
4. Yuvadaki oklarla aktif dostunu değiştir. Aktif yavru seni takip eder. Büyüyen Dewbun sulamaya 5 yüzde puan ekler. Büyüyen Cindercub yeni kuluçkaları 30 saniyeden 24 saniyeye indirir. Oyun kapalıyken süre ilerler.

## Çiftlikte dostunla etkileşim

Seni takip eden dosta dokun veya fareyle tıkla. **Pet** ikinizin başında kısa süreli birer kalp gösterir. **Feed** yavruya bir Sunroot (Dewbun) veya Berrybean (Cindercub) verir. Yetişkinler tok görünür ve ürün tüketmez. Menü dışına dokunarak ya da Esc ile kapatabilirsin. Nest üzerinden besleme de kullanılabilir.

## Çiftliği çalıştır

Godot 4.8 proje yöneticisinden IdleRPG’yi aç ve sağ üstteki oynat düğmesine bas. Proje listede yoksa **İçe Aktar** ile [game/project.godot](game/project.godot) dosyasını seç. İlk içe aktarmada görsellerin yüklenmesini bekle.

- **Envanter** ekranın altındaki 9 yuvadan oluşur. Bir yuvaya dokun veya 1–9 tuşlarını kullan. Altın çerçeve eldeki eşyayı gösterir. Bir paketi sürükleyerek boş bir yuvaya taşıyabilir ya da iki eşyanın yerini değiştirebilirsin.
- **Tap to Move** ilk açılışta seçili. Turuncu Sunroot veya pembe Berrybean paketini seçip boş bir tarha dokun. Karakter tarha vardığında elindeki paketten bir tohum eker. Ürün olgunlaştığında tarha dokunarak bir ürün al. Hasat tohum vermez. Hasat için elinde herhangi bir eşya tutman gerekmez.
- **Joystick** için sağ üstteki dişliyi aç. Sol alttaki çubuğu sürükleyerek yaklaş. Seçili tarhın köşeleri parlar. Sağdaki düğme tarhın durumuna göre Till, Plant, Water, Check veya Harvest gösterir.
- **Quests** sol üstteki düğme veya J ile açılır. Active bölümünden devam eden görevi, Completed bölümünden biten görevlerin ayrıntılarını ve alınan ödülleri görebilirsin.
- **First Steps** Sunroot ek, Berrybean tohumunu seç, Berrybean ek ve iki türden de ürün topla. Sıra serbest. Liste kapalıyken de ilerleme sayılır. Dördünü tamamlayınca tek seferde 100 Gold alırsın. Önceki sürümde tamamladıysan ödül ilk açılışta gelir.
- **Shop** sağ üstten veya B ile açılır. Farm sekmesinde soldan tohum al, sağdan ürün sat. Her üründe birim fiyat ve stok görünür. Adedi o ürünün − ve + düğmeleriyle değiştir. +5 bütçenin yettiği kadar, en fazla beş adet ekler. All yalnızca o ürünün tüm stoğunu seçer. Birkaçını saklamak için − ile azalt. Buy veya Sell düğmesinde adetle birlikte ödeyeceğin ya da alacağın toplam Gold gösterilir. İşlem için bu düğmeye dokun. Eggs sekmesinde yumurta alımı ikinci dokunuşla onaylanır. Satın alınan yumurtalar envanterde saklanır. Open Nest ile yuvaya geçebilirsin.
- **Gear Up** tarım görevinden sonra açılır. Open Gear ile sulama kabını en az seviye 3, göğüslük ve kaskı en az seviye 2 yap. Önceki yükseltmeler sayılır. Üç hedef birlikte tamamlanınca 100 Gold otomatik eklenir.
- **Gear** için sağ üstteki Gold göstergesine dokun veya G tuşuna bas. Sulama kabı, kılıç ve kalkan solda, dört zırh parçası sağda görünür. Helmet, Chestplate, Gloves ve Boots ayrı ayrı seviye 1 başlar. Her parçanın katkısı Defense toplamına eklenir. Upgrade ile maliyeti ince, Confirm ile onayla. Savaş etkileri zindan bölümünde kullanılacak.
- **Çapalama** için hasattan sonra çapa simgeli tarha dokun. Bu işlem tohum harcamaz. Hazırlanan tarha seçtiğin tohumla tekrar dokunarak ekim yap. Yeni çiftlikte ilk ekim için toprak hazırdır.
- **Sulama** için büyüyen ürüne bir kez dokun. Sulama kabı simgesi kaybolur ve toprak koyulaşır. Tekrar dokununca kalan süreyi görürsün. Seviye 1 sulama kabı süreyi %5 kısaltır. Sulama isteğe bağlıdır.
- **Araçlar** dokuz envanter yuvasını kullanmaz. Karakterin elinde çapalama sırasında çapa, sulamada sulama kabı, ekimde tohum paketi ve hasatta topladığı ürün görünür. İş bitince seçili yuvaya döner. Çapa sabittir ve Gear ekranında yer almaz.
- **Mac** üzerinde WASD veya ok tuşlarıyla hareket et. E ya da boşluk yakındaki tarhla etkileşir. M kontrol modunu değiştirir. Eski sürüm çalışıyorsa Godot’ta durdurup yeniden başlat.
- **Kayıt** Gold gelir ve giderlerini, ekipman seviyelerini, tarh hazırlığını, sulamayı, ekili türleri ve süreleri, eşyaları, seçili yuvayı, görevleri ve kontrol tercihini saklar. Yeni oyunda 6 Sunroot ve 3 Berrybean tohumu bulunur. v0.1 çiftliğinde önceki ürün ve tohumlar korunur, 3 Berrybean tohumu eklenir. v0.3 kayıtlarında araçların eski yuvaları boşalır. Ürün ve tohumların yeri korunur. Eski zırhın seviyesi göğüslüğe geçer. Çapaya harcanmış Gold varsa ilk geçişte iade edilir.

Evin içi açık. Zindan girişine yürüyebilirsin. Han ve savaş henüz açılmadı.

[Denge ayarları](game/economy.gd) · [Gelir ve gider tablosu](04-Han-ve-Ekonomi.md)

**Sıradaki iş önerisi** — Yetişkin dostlara bağımsız çiftlik işleri atamak.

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
