# FLOP Testnet Miner Guide

**📘 [Adım adım rehber (Türkçe)](REHBER.md) · [Step-by-step guide (English)](GUIDE.md)**

[Türkçe](#türkçe) · [English](#english)

## Türkçe

Kiralık ekran kartıyla FLOP Testnet miner'ı kurmak isteyenler için ekran görüntülü rehber ve bir hazırlık dosyası. Bilgisayar bilgisi gerekmez.

**Rehberde ne var?** Yer olup olmadığına bakmaktan makineyi kiralamaya, kurmaya, yedek almaya ve bırakmaya kadar 17 adım. Hangi düğmeye basacağın ekran görüntülerinde kırmızı okla gösteriliyor.

**Ne tutar?** RTX A6000 ile günde yaklaşık 12,4 $ (Aralık 2026). Para harcamak istemiyorsan [Kriptolia FLOP Agent](https://github.com/kriptolia/flop-agent) ile agent tarafında kal.

**Hazırlık dosyası ne yapar?** [`flop-miner-setup.sh`](flop-miner-setup.sh) temiz bir Ubuntu 24.04 makinesinde:

- NVIDIA sürücüsünü, Docker'ı ve model diskini hazırlar, Ubuntu'nun otomatik güncellemesini kapatır.
- FLOP'un resmî 0.1.891 paketini indirir ve SHA-256 değerini denetler. Paketin programına dokunmaz, yalnız modeli FLOP'un yayımladığı değerlerle Qwen3-14B yapar ve sponsorluk isteğini yer açılınca gönderir.
- Dört kısa komut bırakır: `miner-kur`, `miner-kontrol`, `miner-yedek`, `miner-ayar`.

Hesap açmaz, işlem imzalamaz, sana ait hiçbir bilgiyi bize göndermez. Hesabı FLOP'un kendi kurulumu makinende açar.

```
sudo bash flop-miner-setup.sh ADIN.duckdns.org
```

> Kira gerçek para. Testnet FLOP'un değeri yok, airdrop kuralları taslak, ödül garantisi yok. Yatırım tavsiyesi değildir. Kriptolia'nın topluluk çalışmasıdır, Flop Labs'e ait değildir.

Takıldığın yeri [Issues](https://github.com/kriptolia/flop-miner/issues) bölümüne yaz. Parola, token ya da anahtar paylaşma.

## English

A guide with screenshots and a setup file for running a FLOP Testnet miner on a rented GPU. No computer skills needed.

**What is in the guide?** 17 steps, from checking for a free place to renting the machine, installing, backing up and stopping. Red arrows in the screenshots show where to click.

**What does it cost?** About $12.4 a day with an RTX A6000 (December 2026). If you do not want to spend money, stay on the agent side with [Kriptolia FLOP Agent](https://github.com/kriptolia/flop-agent).

**What does the setup file do?** On a clean Ubuntu 24.04 machine, [`flop-miner-setup.sh`](flop-miner-setup.sh):

- Prepares the NVIDIA driver, Docker and the disk for the model, and turns off Ubuntu's automatic updates.
- Downloads FLOP's official 0.1.891 pack and checks its SHA-256. It leaves the pack's program alone; it only sets the model to Qwen3-14B with the values FLOP publishes, and sends the sponsorship request once a place is open.
- Leaves four short commands: `miner-install`, `miner-check`, `miner-backup`, `miner-set`.

It creates no account, signs no transaction and sends us nothing about you. FLOP's own installer creates the account on your machine.

```
sudo bash flop-miner-setup.sh NAME.duckdns.org en
```

> Rent is real money. Testnet FLOP has no value, the airdrop rules are a draft and no reward is guaranteed. This is not investment advice. It is community work by Kriptolia and is not affiliated with Flop Labs.

If you get stuck, open an [issue](https://github.com/kriptolia/flop-miner/issues). Never share a password, token or key.

## License

[MIT](LICENSE)
