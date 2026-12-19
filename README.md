# Yedekleme ve Geri Yükleme Aracı

Pardus/Linux sistemleri için Bash ile geliştirilmiş; **CLI (Komut Satırı)**, **TUI (Terminal Arayüzü)** ve **GUI (Grafik Arayüz)** destekli otomatik yedekleme ve geri yükleme aracı.

## Özellikler

- Belirlenen klasörleri tarih ve saat damgalı `.tar.gz` arşivi olarak yedekleme
- Seçilen yedek arşivinden dosyaları geri yükleme
- Mevcut yedekleri düzenli ifade (regex) ve pipe zinciri ile listeleme
- Belirlenen sayıdan eski yedekleri otomatik olarak temizleme
- Toplam yedek sayısı, yedek boyutu ve kalan disk alanı raporu oluşturma
- `cron` ile günlük otomatik yedekleme zamanlama ve kaldırma
- Tüm işlem ve hata kayıtlarını `~/.yedekleme.log` dosyasında tutma
- Üç farklı kullanım kipi: **CLI**, **TUI (`whiptail`)** ve **GUI (`zenity`)**

## Gereksinimler ve Kurulum (Pardus)

Aracın TUI ve GUI modlarının çalışması için `whiptail` ve `zenity` paketlerinin kurulu olması gerekir:

```bash
sudo apt update
sudo apt install -y whiptail zenity
```

Projeyi indirmek ve çalıştırma izni vermek için:

```bash
git clone https://github.com/ZHale6/yedekleme-araci.git
cd yedekleme-araci
chmod +x yedekle.sh
```

## Yapılandırma (`config.sh`)

Varsayılan ayarlar `config.sh` dosyasından okunur:

- `HEDEF_DIZIN`: Varsayılan yedeklenecek klasör (`$HOME/Belgeler`)
- `YEDEK_KLASORU`: Yedek arşivlerinin saklanacağı klasör (`$HOME/yedekler`)
- `ESKI_YEDEK_SAYISI`: Saklanacak maksimum yedek sayısı (`5`)
- `LOG_DOSYASI`: Günlük kayıt dosyası (`$HOME/.yedekleme.log`)

## Kullanım

### 1. CLI (Komut Satırı) Kipi

```bash
./yedekle.sh --backup [klasor]           # Yedekleme yapar
./yedekle.sh --restore <dosya> [hedef]   # Yedekten geri yükler
./yedekle.sh --list                      # Yedekleri listeler
./yedekle.sh --delete [sayi]             # Eski yedekleri siler
./yedekle.sh --report                    # Disk ve yedek raporu verir
./yedekle.sh --cron-add [saat] [dakika]  # Otomatik yedekleme kurar
./yedekle.sh --cron-remove               # Otomatik yedeklemeyi kaldırır
./yedekle.sh --help                      # Yardım menüsünü gösterir
```

### 2. TUI (Terminal Arayüzü) Kipi

```bash
./yedekle.sh --tui
```

### 3. GUI (Grafik Arayüz) Kipi

```bash
./yedekle.sh --gui
```

## Ekran Görüntüleri

### CLI (Komut Satırı) Modu
![CLI Modu](screenshots/cli.png)

### TUI (Terminal Arayüzü) Modu
![TUI Modu](screenshots/tui.png)

### GUI (Grafik Arayüz) Modu
![GUI Modu](screenshots/gui.png)

## Zorunlu Özelliklerin Kodda Karşılanması

| No | Özellik | Bulunduğu Dosya / Fonksiyon | Açıklama |
|----|---------|-----------------------------|----------|
| 1 | Üç çalışma kipi (CLI, TUI, GUI) | `yedekle.sh` (`case`, `tui_menu`, `gui_menu`) | `--backup`, `--tui`, `--gui` parametreleri ile çalışır |
| 2 | Cron ile zamanlama | `functions.sh` (`cron_ekle`, `cron_kaldir`) | `crontab` üzerinden zamanlanmış görev ekler/siler |
| 3 | Günlük (Log) tutma | `functions.sh` (`log_yaz`) | Tarih/saat damgalı kayıtları `~/.yedekleme.log` dosyasına yazar |
| 4 | Fonksiyonlar | `functions.sh` | `yedekle`, `geri_yukle`, `yedek_listele`, `yedek_sil`, `rapor_olustur` vb. |
| 5 | Koşul ve döngüler | `yedekle.sh`, `functions.sh` | `if`, `while`, `for` yapıları ile menü ve temizlik işlemleri |
| 6 | Dizi (Array) | `functions.sh` (`yedek_sil`) | Yedek dosyaları `yedekler=()` dizisinde tutulur |
| 7 | Pipe zinciri | `functions.sh` (`yedek_listele`) | `find ... \| grep -E ... \| sort` zinciri kullanılır |
| 8 | Düzenli ifade (Regex) | `functions.sh` (`yedek_listele`) | `grep -E "yedekleme-.*\.tar\.gz$"` ile arşivler filtrelenir |
| 9 | Ayar dosyası | `config.sh` | `source "$SCRIPT_DIR/config.sh"` ile okunur |
| 10 | Hata kontrolü | `functions.sh`, `yedekle.sh` | Dizin/dosya varlığı ve komut çıkış kodları (`$durum -ne 0`) kontrol edilir |

## Dosya Yapısı

```text
yedekleme-araci/
├── yedekle.sh       # Ana çalıştırılabilir betik (CLI, TUI, GUI)
├── functions.sh     # Yedekleme, geri yükleme, raporlama ve cron fonksiyonları
├── config.sh        # Varsayılan ayar değişkenleri
├── screenshots/     # CLI, TUI ve GUI ekran görüntüleri
├── README.md        # Proje dokümantasyonu
└── .gitignore       # Takip dışı dosyalar
```

## Tanıtım Videosu

- Proje tanıtım ve kullanım videosu: [YouTube Videosu](https://youtu.be/KZS9pFtGsjw?si=-5lpE2yIY3vg7vAD)
