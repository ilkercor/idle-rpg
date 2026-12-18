# Bir çiftlik, bir ekip, eski bir han

**14 Aralık 2026 · Güncel han kararı**

Han bağımsız bir pasif gelir kaynağıdır. Büyük kapı 1.000 Gold ile açılır. Çalışanlar otomatik gelir. Her yeni han seviyesi bir masa onarır. Şef, garson ve kasiyer kendi menüsünden geliştirilir. Özel petler için zindan, görevler ve Pet Center kullanılır. [Oynanabilir sürüm](README.md#han) ve [gelir hesabı](04-Han-ve-Ekonomi.md#han-geliri) güncel kuralları içerir.

## Arşiv · İlk konsept

Aşağıdaki 12 Aralık taslağındaki geçit, müşteri siparişleri, tarifler ve handan shard kazanma fikirleri K43 ile kaldırıldı.

**Tartışma taslağı · 12 Aralık 2026**  
Oyuncu vaadi önerisi — *Raise tiny monsters, grow their favorite food, and reopen an inn where travelers bring rare eggs.*

## Oyuncu neyin hayalini kuracak?

Sabah çiftliğe döndüğünde dün yumurtadan çıkardığın yaratığı ilk kez kendi başına iş yaparken görüyorsun. Hemen yanında, müşteri girişine yıllardır tahta çakılmış bir han var. Mağaranın içinden geçen eski ticaret yolunu açtıkça gezginler geri geliyor. Her birinin yanında başka bir diyardan getirdiği bir shard var. Bir gün bu gezginlerin hepsini ağırlamak istiyorsun.

**Ana öneri** — Yaratık yetiştiriciliği oyunun merkezinde olsun. Tarla neyle besleyeceğini, zindan nerelere ulaşacağını, han da sırada kimi yetiştireceğini belirlesin.

## Gold ile ilerleme

Oyuncu ilk ürünlerini elle yetiştirip satar. İlk kazancıyla ekim ve sulamayı petlere devredebilir. Sonra hasat ve taşımayı otomatikleştirir. Bir sonraki yatırım kararı çiftliğin ihtiyacına bağlıdır. Tarhlar boş bekliyorsa tohum tedariki, ürünler çantada birikiyorsa taşıma, ikisi de sorunsuzsa verim artışı değer kazanır.

İleride han açıldığında oyuncu ürünün ne kadarını hemen satacağını, ne kadarını daha yüksek gelir getiren yemekler için ayıracağını seçebilir. Tekrarlanan işleri otomatikleştirirken bu kararları oyuncuda tut. [Ekonomi ve otomasyon planı](04-Han-ve-Ekonomi.md)

| Çıkış fikri | Birleşimdeki işlevi | İlk denemede sadeleştirdiğimiz kısım |
| --- | --- | --- |
| Monster Ranch | Yumurtayı seç, yavruyu büyüt, görev ver, gelişimini izle. | Az sayıda, davranışından tanınan tür. |
| Pocket Dungeon | Kahramanınla yolu aç, yaratıkları otomatik sefere gönder, ekipman geliştir. | Tek bölge ve bir ana ekip. |
| Dungeon Inn | Kendi ürünlerinden yemek ve içecek sat, gezginlerin güvenini kazan. | Başta tek özel masa. Konuklardan ikinci bir maceracı ordusu yönetmeyi sonraya bırak. |

## Başlangıç arsası ve oyuncunun evi

**K09 · Kesinleşti.** Oyuncu kendi arsasında başlar. Antrenman sahası açıktır. Zindana ilk andan itibaren tek başına girebilir. İlk yumurtayı açmak, ürün yetiştirmek veya inşaatı tamamlamak giriş koşulu değildir. Mağaraya giriş açıktır, içerideki ticaret yolu ise henüz güvenli değildir.

| Ev seçeneği | Oyuncunun kazanacağı şey | Tasarımda dikkat edilecek nokta |
| --- | --- | --- |
| Ayrı küçük ev | Evin bahçesini ve görünümünü handan bağımsız geliştirebilir. | İkinci bina çiftlikte yer kaplar. |
| Hanın üst katında oda, ortak kapı | Oyuncu ilk günden hanın içinde yaşar. | Müşteri kabul etmeyen hana neden girilebildiğini ve özel odaya nasıl geçileceğini anlatmak gerekir. |
| Bitişik ev ve han, iki dış kapı | Oyuncunun kendi eşiği vardır. Han açıldığında aynı yapının başka bir bölümü canlanır. | İki giriş küçük ekranda kolayca ayırt edilmelidir. |

**v0.13.0** · Soldaki evde yatak ve çıkış paspası kullanılabilir. İçerideki şömine ve sandık dekor olarak durur. Evin önündeki sandık ortak envanteri açar. Han kapalıdır.

**Öneri · İki kapılı tek bina.** Oyuncu ilk sabah küçük ev kapısından avluya çıkar. Evde yatağı, sandığı ve ilk yumurtası için bir sepet vardır. Yandaki büyük salonun kepenkleri kapalıdır. Oyuncu salonun kapısını incelerse “The inn will reopen when the road is safe.” yazısını görür. Yol açıldığında ilk müşteri büyük kapıya gelir. Evin girişi ve oyuncunun eşyaları yerinde kalır.

**Antrenman sahası.** Görevde olmayan savaş petleri beslenince 24 saniyelik turlarla çalışma ve izleme sırasını paylaşır. Acıkanlar minderlerde veya köşelerdeki çimlerde uyur.

## Zindan girişinde küçük bir pazar

**12 Aralık 2026 · Öneri.** Çiftlikteki taş kemerden geçince güvenli bir mağara salonuna giriyoruz. Burası hem pazar hem zindan lobisi. Oyuncu alışveriş yapmadan da doğrudan katlara inebilir.

Solda gün ışığı alan bir kaya oyuğunda tohumcu, sağda sıcak fenerlerin altında mama satıcısı var. Ortadaki geniş merdivenlerin başında kat haritası asılı. Oyuncu merdivenleri seçince açık katları, o katta bulabileceği malzemeleri ve ekibini aynı ekranda görür. İlk kat baştan açıktır. Her yeni kat bir önceki geçilince açılır. Sefer sonunda “Back to Market” veya “Back to Farm” seçilebilir.

v0.6 sürümünde temel alışveriş çiftlikteki Shop düğmesiyle yapılır. İleride lobide yeni türler keşfedilebilir.

İki yerel satıcı vadinin bu tarafında yaşadığı için ilk gün de tezgâhlarını açabilir. Üçüncü kattaki geçit temizlenince karşı vadiden kervanlar gelir. Önceden boş duran raflar dolar ve ilk gezgin hana doğru yürür. Böylece aynı ilerlemeyi hem pazarda hem çiftlikte görürüz.

[Tezgâhların stokları ve hanın shard ödülleri](04-Han-ve-Ekonomi.md) ayrı tutulur. Daha önce temizlenen kata hızlı sefer göndermek için oyuncunun lobiden tekrar geçmesi gerekmez.

## Oyunun akılda kalacak anı

Bir gezgin kapıdaki deftere küçük bir mantar çizip şu notu bırakmış.

> “I miss the soup we used to make under the glowcaps. Save me a bowl and I’ll bring an egg from the marsh.”  
> — Mara, the Marsh Keeper

Çiftlikte **Sunroot** var. Eksik **Mooncap** mağarada yetişiyor. Tekrar sefere çıkıp mantarı getiriyor, **Lantern Broth** pişiriyorsun. Önünde iki makul seçenek var. Çorbayı ekibine verip sıradaki zehirli katta avantaj kazanabilir veya Mara’nın masasına koyabilirsin.

Mara çorbayı içince sana bir Briaruff shard’ı veriyor. Zindandan beş tane topladıysan artık Collection ekranında Briaruff’ı açabilirsin.

## İlk oturum için kâğıt üzerinde oynanış

Süreler ve miktarlar deneme değerleri. Aşağıdaki sıra önce çiftliğe yönelen oyuncuyu örnekliyor. Zindana doğrudan giden oyuncu dönüşte de yumurtalarını açabilir.

| Hedef zaman | Oyuncu eylemi | Ekranda görülen sonuç |
| --- | --- | --- |
| İlk dakika | Sunroot ve Berrybean eker, ikisini de toplar. | First Steps ödülüyle 100 Gold kazanır. |
| 1–3 dk | Nest’te Dewbun ve Pippo’yu açar, iki mama alır. | Sulama ve ekim için 69 Gold harcar, 31 Gold kalır. |
| 3–5 dk | Kahraman giriş pazarından geçip merdivenlerden ilk kata iner. Savaş otomatik işler. | Döndüğünde bir tarhın sulandığını görür. Kat haritası üçüncü kattaki engeli gösterir. |
| 5–8 dk | Takımını sahada kontrol eder. Figgy için Gold biriktirir. | Hazır ekibiyle ikinci kata çıkabilir. |
| 8–12 dk | İkinci kattan Mooncap getirir. Üçüncü katta yol bekçisini geçer. | Ticaret yolu açılır. Hanın salonu aydınlanır ve mutfak kullanılabilir hâle gelir. |
| 12–15 dk | İlk siparişi tamamlar. | Mara bir shard verir. Sonraki hedef, oyuncunun verdiği bir karar olur. |

**Başlangıç sandığı önerisi** — 6 Sunroot ve 3 Berrybean tohumu, 4 tarh, sabit çapa ve sulama kabı, kılıç, kalkan, kask, göğüslük, eldiven ve bot. v0.5 sıfır Gold ile başlar. Dört tarım görevini tamamlayan oyuncu tek seferde 100 Gold alır. İlk üç katta tekrar gerektirmeden han açılabilsin. İlk özel pet için shard toplama önerisi [ekonomi örneğinde](04-Han-ve-Ekonomi.md) gösteriliyor.

## İlk denemede ne yeterli?

Tek çiftlik sahnesi, 3 tür, 2 tarla ürünü, 1 mağara mantarı, 2 tarif, 5 kat, 1 özel konuk ve 1 örnek evrim. İlk üç kat hanı açar. Dördüncü kat yeni yemeği ve yaratığı kullanmak için sebep verir. Beşinci kat bölüm sonu karşılaşmasıdır.

Serbest kasaba gezisi, tam konaklama simülasyonu, çiftleştirme, dekorasyon kataloğu, onlarca ekipman yuvası ve rekabetçi modlar daha sonra tartışılabilir. Bunlar ilk fikri sınamak için gerekli görünmüyor.

## Fikri hangi sorularla sınayacağız?

- Oyuncu ilk yaratığını adıyla ve yaptığı işle hatırlıyor mu?
- İkinci porsiyonu pişirdiğinde ilkinden farklı bir amaçla kullanmak istiyor mu?
- Han açılınca neden yeniden zindana dönmek istediğini söyleyebiliyor mu?
- Hanı açmadan çıkan biri, bir sonraki girişinde neyi hedefleyeceğini biliyor mu?

İlk yanıtlar olumsuzsa daha fazla içerik eklemeden önce ilk yaratığın davranışını, sipariş ipucunu ve yemek seçiminin görünürlüğünü yeniden ele alalım.
