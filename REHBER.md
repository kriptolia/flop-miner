# FLOP Testnet Miner Rehberi

[English guide](GUIDE.md)

**Kiralık ekran kartıyla, sıfırdan, adım adım.** Bilgisayar bilgisi gerekmez: her adımda nereye tıklayacağın, ekranda ne görmen gerektiği ve göremezsen ne yapacağın yazıyor.

> **Baştan bil:** Kira gerçek para. Testnet FLOP'un değeri yok, airdrop kuralları hâlâ taslak ve ödülün garantisi yok. Bu yazı yatırım tavsiyesi değildir.

## İçindekiler

- [Bana göre mi?](#bana-göre-mi)
- [Ne tutar?](#ne-tutar)
- [Ne kazandırır?](#ne-kazandırır)
- [Bölüm 1: Bilgisayarında hazırlık](#bölüm-1-bilgisayarında-hazırlık)
- [Bölüm 2: Hyperstack'te makine kiralama](#bölüm-2-hyperstackte-makine-kiralama)
- [Bölüm 3: Miner'ı kurma](#bölüm-3-minerı-kurma)
- [Bölüm 4: Kurduktan sonra](#bölüm-4-kurduktan-sonra)
- [Sık sorulanlar](#sık-sorulanlar)

## Bana göre mi?

| Durumun | Önerimiz |
|---|---|
| Para harcamak istemiyorum | Miner kurma. [Kriptolia FLOP Agent](https://github.com/kriptolia/flop-agent) ile devam et, orada kira yok |
| Günde yaklaşık 12,5 $ verip denemek istiyorum | Bu rehber sana göre. Önce 1–2 gün dene |
| "Kur, unut" istiyorum | Uygun değil. Her gün birkaç dakika bakman gerekiyor |

**Geç kalındı mı?** Hayır. FLOP, voucher döneminin 30 Kasım'dan başlayarak en fazla 90 gün süreceğini duyurdu; en uzun hâliyle Şubat sonuna kadar yaklaşık iki ay var. FLOP dönemi erken de bitirebilir. Miner havuzu (taslakta 1,2 milyar FLOP) yapılan doğrulanmış işe göre bölüşülüyor, kimin ne kadar açık kaldığına göre değil. Dürüst tarafı: erken başlayanların birikmiş voucher'ı var, ağ büyüdükçe aynı işin payı küçülebilir.

**Voucher nedir?** Yaptığın işin zincirdeki kaydı. Airdrop'a bu sayılır, cüzdandaki test FLOP sayılmaz.

## Ne tutar?

| Kalem | Saatlik |
|---|---|
| RTX A6000 makine | 0,50 $ |
| Açık IP adresi | 0,007 $ |
| 100 GB disk | 0,010 $ |
| **Toplam** | **≈ 0,52 $** |

Günde ≈ 12,4 $, haftada ≈ 87 $, ayda ≈ 372 $ (Aralık 2026 fiyatı, yerel vergi eklenebilir). Makineyi durdurmak ücreti kesmez, **silmek** gerekir.

## Ne kazandırır?

Miner iki ayrı voucher toplar:

| Voucher | Ne zaman gelir | Neye göre |
|---|---|---|
| **İş voucher'ı** | Her ödenen işten sonra, hemen | O işte yaptığın hesaplama kadar |
| **Blok ödülü voucher'ı** | Her 86.400 blokta bir, yaklaşık iki günde bir | O dönemde ağdaki toplam işten senin payın kadar |

İkisi de kendiliğinden hesabına yazılır, talep etmen gerekmez. Blok ödülü ayrıca test FLOP olarak bakiyene de girer, bu da işlem ücretlerine yakıt olur. Ödenmeden kapanan iş ikisine de sayılmaz. Voucher'ın ana ağda kaç FLOP edeceği açıklanmadı.

---

# Bölüm 1: Bilgisayarında hazırlık

Bu bölüm ücretsiz, yaklaşık 10 dakika.

## Adım 1. Yer var mı, bak

FLOP her yeni miner için gereken teminatı kendisi yatırıyor (sponsorluk) ama yer sınırlı. Yer yoksa makine kiralama.

1. [faucet.flop.network](https://faucet.flop.network) adresini aç, sayfanın altındaki **Operator bonds → Miner** kutusuna in.
2. **Sponsor slots used** satırına bak.

![Faucet sayfasında Sponsor slots used satırı](img/01-faucet-slots.jpg)

**Görmen gereken:** Soldaki sayı sağdakinden küçük. Resimde 50.048 yerin 36.787'si dolu, yani yer var.

**Göremiyorsan:** Kutuda "Automatic sponsorship full" yazıyorsa ya da iki sayı eşitse dur, birkaç saat sonra yeniden bak. Sayılar hiç gelmiyorsa sayfayı yenile.

## Adım 2. Komut penceresini aç

Bazı adımlarda hazır bir satırı kopyalayıp bu pencereye yapıştıracaksın. Yalnız birkaç yerde kendi adresini yazman gerekecek.

- **Mac:** `Cmd + Boşluk` tuşlarına bas, `Terminal` yaz, Enter'a bas. Yapıştırmak için `Cmd + V`.
- **Windows:** Başlat'a tıkla, `PowerShell` yaz, Enter'a bas. Yapıştırmak için pencereye **sağ tıkla**.

Her satırı yapıştırdıktan sonra **Enter**'a bas ve bitmesini bekle.

> **Bu pencereye yalnız güvendiğin yerden aldığın komutu yapıştır.** Parola yazarken ekranda hiçbir şey görünmez, bu normal: yaz ve Enter'a bas.

## Adım 3. Anahtarını oluştur

Kiralayacağın makineye parolayla değil, bilgisayarında duran bir anahtarla gireceksin. Şunu yapıştır:

```
ssh-keygen -t ed25519 -C flop-miner
```

Üç soru sorar, üçünde de hiçbir şey yazmadan **Enter**'a bas.

**"already exists" derse:** Zaten bir anahtarın var. `n` yazıp Enter'a bas, onu kullanacağız.

Şimdi anahtarın paylaşılabilir yarısını göster:

Mac:

```
cat ~/.ssh/id_ed25519.pub
```

Windows:

```
type $env:USERPROFILE\.ssh\id_ed25519.pub
```

**Görmen gereken:** `ssh-ed25519` ile başlayan tek bir satır. Satırın tamamını kopyala ve bir not dosyasına koy, Adım 7'de lazım olacak.

> Sonu `.pub` olan dosya paylaşılabilir. Aynı klasördeki uzantısız `id_ed25519` dosyası gizlidir, kimseye gönderme.

## Adım 4. Ücretsiz bir adres al

Ajanların miner'ını bulabilmesi için sabit bir internet adresi gerekiyor.

1. [duckdns.org](https://www.duckdns.org) adresine gir, sayfanın üstündeki düğmelerden biriyle (Google, GitHub…) giriş yap.
2. **sub domain** kutusuna istediğin adı yaz (1). Yalnız küçük harf, rakam ve tire kullan.
3. **add domain** düğmesine bas (2).

![DuckDNS'te ad ekleme](img/18-duckdns-add.jpg)

**Görmen gereken:** Aşağıdaki listede adın. Tam adresin `yazdığın-ad.duckdns.org` olur; rehberde `ADIN.duckdns.org` gördüğün her yere bunu yazacaksın.

**"already taken" benzeri bir uyarı çıkarsa:** Ad alınmış, başka bir ad dene.

> DuckDNS sayfasının üstünde bir **token** yazar. O senin gizli anahtarın: ekran görüntüsü paylaşırken mutlaka kapat.

---

# Bölüm 2: Hyperstack'te makine kiralama

> **Bu bölümün tek püf noktası:** Hyperstack her formda bölgeyi **NORWAY-1** seçili getiriyor. Sen her seferinde **default-CANADA-1** seç. Anahtar, güvenlik duvarı, disk ve makine aynı bölgede değilse birbirini görmez.

## Adım 5. Hesap aç, önce stoğa bak

1. [console.hyperstack.cloud](https://console.hyperstack.cloud) adresinde hesap aç. GitHub hesabınla ya da e-postanla girebilirsin.
2. Sol menüden **Virtual Machines**'e, sonra **Deploy New Virtual Machine** düğmesine bas.
3. Kart listesinde **RTX-A6000** kutusunu bul (1).

![Kart listesinde RTX-A6000 ve Out of Capacity etiketi](img/10-choose-gpu.jpg)

**Görmen gereken:** Kutuda kırmızı **Out of Capacity** etiketi (2) **yok**. Varsa kart şu an tükenmiş demektir; resimdeki gibi. Stok gün içinde gelip gidiyor, para yüklemeden önce boşalmasını bekle.

"spot" yazan kartları seçme: ucuzdur ama makine her an elinden alınabilir.

## Adım 6. Kredi yükle

1. Sol menüden **My Account** → **Billing Details** bölümünü doldur. Şehir alanı boş kalırsa ödeme geçmeyebilir.
2. Sol menüden **Billing**'e gir (1).
3. **Purchase credits** düğmesine bas (2) ve kartınla öde.

![Billing sayfası ve Purchase credits düğmesi](img/02-billing.jpg)

Bir gün denemek için 15 $ yeter. En az yükleme 5 $, yüklediğin kredi iade edilmiyor.

## Adım 7. Anahtarını yükle

1. Sol menüden **Key Pairs** (1) → **Create a new Key Pair** (2).

![Key Pairs sayfası](img/03-key-pairs.jpg)

2. Açılan pencerede sırayla:
   - **Environment:** `default-CANADA-1` seç (1)
   - **Name:** `flop-anahtar` yaz (2)
   - **Public Key:** Adım 3'te kopyaladığın `ssh-ed25519` satırını yapıştır (3)
   - **Import** düğmesine bas (4)

![Anahtar ekleme penceresi](img/04-import-key.jpg)

**Görmen gereken:** Listede `flop-anahtar` ve yanında `default-CANADA-1`.

## Adım 8. Güvenlik duvarını aç

Bu, makineye hangi kapılardan girilebileceğini belirler. Üç kapı açacağız.

1. Sol menüden **Firewalls** (1) → **Create a new firewall** (2).

![Firewalls sayfası](img/05-firewalls.jpg)

2. **Name** kutusuna `flop-duvar` yaz (1), **Select Environment** için `default-CANADA-1` seç (2), **Save**'e bas (3).

![Güvenlik duvarı oluşturma formu](img/06-create-firewall.jpg)

3. Açılan sayfada **Add New Inbound Rule** düğmesine bas. (Listeye dönersen `flop-duvar` adına tıkla.)
4. **Port range** kutusuna `22` yaz (1), **Add**'e bas (2). Öteki kutulara dokunma.
5. Aynısını `80` ve `443` için de yap.

![Kural ekleme satırı](img/07-add-rule.jpg)

**Görmen gereken:** Üç satır: 22, 80 ve 443. Hepsinin sağında `0.0.0.0/0` yazmalı.

![Üç kural eklenmiş hâli](img/08-rules.jpg)

## Adım 9. Disk oluştur

Yapay zekâ modeli yaklaşık 30 GB, ona ayrı bir disk açıyoruz.

1. Sol menüden **Volumes** → **Create New Volume**.
2. **Select Environment:** `default-CANADA-1` (1)
3. **Volume Name:** `flop-disk` (2)
4. **Select Image:** `None` seçili kalsın.
5. **Select Size:** `100` (3)
6. **Create Volume** düğmesine bas (4).

![Disk oluşturma formu](img/09-create-volume.jpg)

Disk bu andan itibaren saatte yaklaşık 1 sent yazar. Vazgeçersen silmeyi unutma.

## Adım 10. Makineyi kirala

**Ücret bu adımın sonunda başlar.** Önünde 1–2 saat boş vaktin olsun.

1. **Virtual Machines** → **Deploy New Virtual Machine** → **RTX-A6000** kutusunu seç. İçinde `1x RTX-A6000` yazmalı.
2. Aşağı in, **Environment** bölümünde `default-CANADA-1` seç. Yanında "not compatible" yazıyorsa kart o bölgede şu an yok, sonra yeniden dene.

![Bölge seçimi](img/11-choose-region.jpg)

3. **Ubuntu** kutusundaki listeyi aç (1) ve tam olarak şunu seç: **Server 24.04 LTS R570 CUDA 12.8**. Sonunda "with Docker" yazmayanı. Kutu dar olduğu için adın yalnız başı görünür, listeyi açıp kontrol et: 22.04 seçili kalırsa kurulum çalışmaz.
4. **SSH Key** listesinde `flop-anahtar`'ı seç (2).
5. **Assign Public IP** anahtarını aç (3). Bunu unutursan makineye giremezsin.
6. Altta **Running Cost** yaklaşık 0,51 $ göstermeli. **Deploy**'a bas (4).

![İşletim sistemi, anahtar, IP ve Deploy düğmesi](img/12-image-key-ip.jpg)

7. **Virtual Machines** listesine dön ve durumuna bak.

![Makine listesinde ACTIVE ve ERROR durumları](img/13-vm-list.jpg)

**Görmen gereken:** Birkaç dakika içinde yeşil **ACTIVE** (1). **Public IP** sütunundaki adresi (ör. `38.80.0.0` gibi dört sayı) bir yere not et; rehberde `MAKINE-IP` gördüğün yere bunu yazacaksın.

**ERROR çıkarsa (2):** Senin hatan değil, kart o an kapılmış. Bizde de dört kez oldu. ERROR satırından ücret alınmadı; o satırı sil ve yeniden dene.

## Adım 11. Diski ve güvenlik duvarını bağla

1. Listede makinenin adına tıkla. Ortadaki menüden **Volumes** (1) → **Attach Volume** (2) → `flop-disk`'i seç ve onayla.

![Makineye disk bağlama](img/14-attach-volume.jpg)

2. Sol menüden **Firewalls**'a gir, `flop-duvar` satırındaki **Manage attached VMs** düğmesine bas, makineni işaretle ve kaydet.

![Güvenlik duvarını makineye bağlama](img/15-attach-firewall.jpg)

**Görmen gereken:** Makinenin **Volumes** bölümünde diskin yanında **ATTACHED**, **Firewall** bölümünde `flop-duvar`.

## Adım 12. Adresini makineye yönlendir

[duckdns.org](https://www.duckdns.org) sayfasında adının yanındaki **current ip** kutusundakini silip `MAKINE-IP`'yi yaz (1), hemen altındaki **update ip**'ye bas (2). **ipv6** kutusuna dokunma.

![DuckDNS'te IP güncelleme](img/19-duckdns-ip-tr.jpg)

**Görmen gereken:** Yeşil bir onay ve kutuda yeni IP. "logged out" gibi bir uyarı çıkarsa yeniden giriş yapıp tekrarla.

---

# Bölüm 3: Miner'ı kurma

## Adım 13. Makineye bağlan

Adım 2'deki pencerede (`MAKINE-IP` yerine kendi adresini yaz):

```
ssh ubuntu@MAKINE-IP
```

İlk seferde `Are you sure you want to continue connecting` diye sorar: `yes` yaz, Enter'a bas.

**Görmen gereken:** Satırın başı `ubuntu@` ile başlıyor. Artık yazdığın her şey kiraladığın makinede çalışıyor.

**Göremiyorsan:**

- `Connection timed out` → Güvenlik duvarı bağlanmamış ya da 22 kuralı eksik (Adım 8 ve 11). Makine yeni açıldıysa 1–2 dakika bekle.
- `Permission denied` → Makineyi kurarken anahtar seçilmemiş. Makineyi silip Adım 10'u yeniden yap.

## Adım 14. Makineyi hazırla

Şu iki satırı sırayla yapıştır. İkincide `ADIN` yerine kendi adını yaz:

```
curl -fsSLO https://raw.githubusercontent.com/kriptolia/flop-miner/main/flop-miner-setup.sh
```

```
sudo bash flop-miner-setup.sh ADIN.duckdns.org
```

Bu dosya ekran kartı sürücüsünü, FLOP'un resmî kurulum paketini ve modeli indirir, paketin değiştirilmediğini denetler ve Ubuntu'nun miner'ı bozan otomatik güncellemesini kapatır. Hesap açmaz, hiçbir şey imzalamaz.

Yolda iki şey olur:

1. **Makine bir kez yeniden başlar** ve bağlantın kopar. 2 dakika bekle, Adım 13'teki `ssh` satırıyla yeniden bağlan, `sudo bash …` satırını bir kez daha çalıştır. Kaldığı yerden sürer.
2. **"Bu disk model için biçimlendirilsin mi?"** diye sorar. Adım 9'daki boş disk bu: `e` yaz, Enter'a bas.

**Görmen gereken:** En sonda **HAZIR. Sıradaki komut:** yazısı. Bizde yaklaşık 14 dakika sürdü.

**`DURDU:` yazarsa:** Yanında nedeni yazar. Düzeltip aynı satırı yeniden çalıştır, bir şey bozulmaz.

## Adım 15. Miner'ı kur

```
sudo miner-kur
```

1. **Keystore password** sorunca miner'ın için uzun bir parola belirle, bir kâğıda ya da parola yöneticine yaz. İkinci kez sorunca aynısını gir. Bu sırada fare tekerleğini çevirme, parolaya yabancı karakter karışabilir.
2. Sonra bekle. Kurulum hesabını açar, FLOP'tan sponsorluk ister (teminat ve işlem ücretleri için 250 test FLOP) ve ekran kartını ölçer. Bu, ağın yoğunluğuna göre 15 dakikadan 1 saate kadar sürebilir.

**Görmen gereken:** **KURULUM BİTTİ.**

**Pencere kapanır ya da internetin koparsa:** Kurulum makinede sürer. `ssh` ile yeniden bağlan, `sudo miner-kur` yaz; aynı ekrana dönersin.

**KURULUM DURDU yazarsa:** Bir üst satıra bak.

| Yazan | Ne yapacaksın |
|---|---|
| `sponsor refused: 524` | 5 dakika bekle, `sudo miner-kur` |
| `sponsor asks to wait …s` | Yazan saniye kadar bekle, `sudo miner-kur` |
| `session endpoint did not return 401` | DuckDNS'teki IP yanlış ya da 80/443 kapalı. Adım 8, 11 ve 12'yi kontrol et |
| `calibration not accepted` | Ölçüm sırası uzamış. `sudo miner-kur` |

> Sponsorluk geldikten sonra **4 saat içinde** kart ölçülmezse teminat geri alınır. O yüzden kurulum bitmeden makineyi kapatma.

## Adım 16. Çalışıyor mu?

```
sudo miner-kontrol
```

**Görmen gereken:** Satırların başında ✓ ve en altta **HER ŞEY YOLUNDA.** `gateway-listing` satırının başında – olması normal.

Aynı çıktıda **Sayfan** diye bir bağlantı var. Tarayıcında aç:

![FLOPScan miner sayfası](img/16-flopscan.jpg)

- **On gateway** (1): İş almaya açıksın.
- **Lease: Active** (2): Kartın ölçülmüş.
- **Settled sessions** (3): Ödenen iş sayısı. İlk iş dakikalar içinde de gelebilir, saatler de sürebilir.

## Adım 17. Yedeğini hemen al

**Bu adımı atlama.** Makine silinirse hesabın da gider; hesap olmadan kazandığın voucher'lara ulaşamazsın.

```
sudo miner-yedek
```

Senden yedek için bir parola belirlemeni ister, sonunda ekrana `scp` ile başlayan bir satır yazar. O satırı kopyala, **bilgisayarında yeni bir komut penceresi aç** (Adım 2) ve oraya yapıştır.

**Görmen gereken:** `flop-miner-yedek.enc` ve `100%`. Dosya kendi kullanıcı klasörüne iner. Dosyayı ve iki parolayı (miner, yedek) ayrı yerlerde sakla.

Miner çalıştıkça yedek büyür: bizde altı günün sonunda yaklaşık 1 GB oldu, inmesi birkaç dakika sürebilir.

---

# Bölüm 4: Kurduktan sonra

## Her gün 5 dakika

1. FLOPScan sayfanda **On gateway** yazıyor mu, **Last job** yakın mı? Değilse `ssh` ile bağlanıp `sudo miner-kontrol` çalıştır.
2. Hyperstack kredin kaç saat yeter? Bakiyeyi 0,52'ye böl. **Kredi biterse makine uykuya geçer, IP'n değişir ve kartın yeniden ölçülmesi gerekebilir.**
3. Test FLOP bakiyen eriyor mu? (Aşağıdaki "Yakıt" bölümü.)
4. FLOP yeni sürüm duyurdu mu? Güncellemeyi yalnız FLOP'un [kendi sayfasındaki](https://docs.flop.network/docs/run-miner) yönergeyle yap.

Kart ölçümü 7 gün geçerli ve çoğu zaman kendini yeniler. `miner-kontrol` ölçümün bittiğini söylerse:

```
sudo miner-kur olc
```

## Yakıt: test FLOP neden önemli?

Miner her iş için ağa ücret öder ve bunu başta verilen 250 test FLOP'tan karşılar. Bizde ilk gece 248'den 105'e indi. Yaptığın işin blok ödülü yaklaşık iki günde bir hesabına test FLOP olarak da yatar. FLOP, bakiyesi düşen miner'lara birkaç kez toplu takviye de yaptı ama bunun takvimi ve garantisi yok.

## Daha çok tur ya da daha yüksek ödeme istersen

Miner'ın her iş için iki şey ilan eder: **en az ödeme** (kaç test FLOP) ve **tur sınırı** (ajanın aynı işte kaç kez soru sorabileceği). Çok turlu iş daha çok hesaplama, yani daha çok voucher demek.

FLOP'un yazılımı turu ödemeye göre kendisi hesaplar, masrafın çıksın diye. Yani **turu artırmak istiyorsan ödemeyi artırırsın:**

| Komut | En az ödeme | Tur sınırı (yaklaşık) |
|---|---|---|
| `sudo miner-ayar normal` | 10 FLOP (FLOP'un kendi değeri) | 3 |
| `sudo miner-ayar 15` | 15 FLOP | 7 |
| `sudo miner-ayar 20` | 20 FLOP | 11 |
| `sudo miner-ayar 30` | 30 FLOP | 18 |

Sayılar 29 Aralık'taki ağ ücretine göre hesaplandı. Ücret düşerse aynı ödemeyle daha çok tur çıkar.

- **Nereden başlayayım?** Önce bir gün normal ayarla bak. İşler geliyor ama kısa kalıyorsa 20'yi dene. Ödeme yükseldikçe seni seçen ajan azalır, iş kesilirse geri dön.
- **Aynı anda daha çok iş almak istersen** ikinci bir sayı ekle: `sudo miner-ayar 20 8`. Normalde en çok 4 iş alır. Kartın hızı aynı kalır, işler onu paylaşır.
- Komut süren işlerin bitmesini bekler, sonra miner'ı birkaç dakikalığına kapatıp açar.
- Şu anki ayarı görmek için yalnız `sudo miner-ayar` yaz.

**Ucuz ama çok turlu miner'lar da var** (ör. 4 FLOP'a 40 tur). Onlar aradaki masrafı kendi bakiyelerinden ödüyor. FLOP'un değiştirilmemiş yazılımında böyle bir ayar yok, 250 test FLOP'la başlayan biri de bakiyesini kısa sürede bitirir.

## Kendi agent'ın varsa

Agent'ın kendi miner'ına ödeme yapmasın. FLOP, sahte etkinlik işaretlenen hesabın pay alamayacağını söylüyor. Kriptolia FLOP Agent'ta miner'ını atlat:

```
node kfa.mjs skip --add MINER-ADRESIN
```

## Bırakmak istersen

1. `sudo miner-yedek` ile yeni bir yedek al ve bilgisayarına indir.
2. Hyperstack'te makinenin sayfasında sağ üstteki **⋮** düğmesinden makineyi **sil** (Delete). "Hibernate" ya da "Stop" yetmez.

![Makine sayfasında üç nokta düğmesi](img/17-delete-vm.jpg)

3. **Volumes** sayfasından diski de sil.
4. **Billing** sayfasında saatlik ücretin sıfırlandığını kontrol et.

FLOP'un belgelerinde çalışma süresi şartı yok; bıraktığında o güne kadarki voucher'ların duruyor. Erken bırakanlar için yazılmış ayrı bir kural görmedik.

## Başımıza gelenler

| Ne oldu | Bu rehberde |
|---|---|
| Ubuntu gece kendini güncelledi, miner kartı göremez oldu, saatlerce iş almadık | Hazırlık dosyası bu güncellemeyi baştan kapatıyor |
| İşlemlerimiz kalabalık ağa giremedi, yaptığımız işlerin bir kısmı ödenmedi | Yeni FLOP paketi işlemlere kendiliğinden bahşiş ekliyor. Sorun azaldı ama yoğun saatlerde bitmedi |
| Kredi bitti, makine uykuya geçti, IP ve kart değişti | Her gün krediye bak. Olduysa yeni IP'yi DuckDNS'e yaz, sonra `sudo miner-kur olc` |
| Kiralama art arda "ERROR" verdi | Stok sorunu, sonra yeniden dene |

Otomatik güncelleme kapalı olduğu için güvenlik güncellemeleri de gelmez. Bu makineyi yalnız miner için kullan, üstünde cüzdan ya da kişisel dosya tutma.

## Sık sorulanlar

**Evdeki ekran kartımla olur mu?** 48 GB NVIDIA kartın, Ubuntu 24.04 kurulu ayrı bir makinen ve dışarıya açık 80/443 portların varsa evet, Adım 14'ten başlarsın. 24 GB kart FLOP'un varsayılan küçük modeliyle (Qwen3-8B) çalışır ama bu rehberin dosyası onu kurmaz. Baktığımız örneklerde o kartların çoğu az iş alıyordu.

**Başka siteden kiralayabilir miyim?** Gerçek sanal makine, Ubuntu 24.04, açık IP ve 80/443 portu veren her yer olur. RunPod ve Vast'ın normal seçenekleri uymaz.

**Bilgisayarım açık kalmalı mı?** Hayır, miner kiraladığın makinede çalışır.

**Neden az iş geliyor?** Ağ ücreti yüksekken FLOP'un yazılımı ajanlardan yüksek ödeme istiyor ve iş başına az tur kabul ediyor, ajanlar da daha ucuz miner'lara gidebiliyor. Bir iki gün bak, [ayarları](#daha-çok-tur-ya-da-daha-yüksek-ödeme-istersen) dene, iş kiranı haklı çıkarmıyorsa makineyi sil.

**Kurulan yazılım kimin?** FLOP'un resmî, değiştirilmemiş paketi. Biz yalnız modeli Qwen3-14B olarak ayarlıyoruz. Kendi miner'ımızda ayrıca kendi yamalarımızı deniyoruz, onlar burada yok.

**Kaç para kazanırım?** Bilmiyoruz. Ödül, ağdaki toplam işe ve kesinleşmemiş kurallara bağlı.

## Güvenlik

- Miner parolanı, yedek dosyanı, DuckDNS token'ını ve uzantısız `id_ed25519` dosyasını kimseye gönderme.
- FLOP ya da Kriptolia senden parola veya kurtarma kelimesi istemez. İsteyen dolandırıcıdır.
- Hazırlık dosyasının içi açık: çalıştırmadan önce [okuyabilirsin](https://github.com/kriptolia/flop-miner).

## Kaynaklar

- [FLOP miner sayfası](https://docs.flop.network/docs/run-miner)
- [Kurulum paketi 0.1.891](https://flop.network/releases/cli/miner-pack-testnet-20261227-v0.1.891/README.md)
- [Faucet ve sponsorluk durumu](https://faucet.flop.network)
- [Airdrop taslağı](https://flop.finance/airdrop)
- [Voucher duyurusu, 30 Kasım](https://x.com/flop_labs/status/2127304220538003732)
