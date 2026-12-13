#!/bin/bash

# Betigin bulundugu klasoru otomatik bul (cron'da sorun cikmasin diye)
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# shellcheck source=config.sh
source "$SCRIPT_DIR/config.sh"
# shellcheck source=functions.sh
source "$SCRIPT_DIR/functions.sh"

kullanim_goster() {
    echo "Kullanim:"
    echo "  $0 --backup [klasor]           -> Yedekleme yapar"
    echo "  $0 --restore <dosya> [hedef]   -> Yedekten geri yukler"
    echo "  $0 --list                      -> Yedekleri listeler"
    echo "  $0 --delete [sayi]             -> Eski yedekleri siler"
    echo "  $0 --report                    -> Disk ve yedek raporu verir"
    echo "  $0 --cron-add [saat] [dakika]  -> Otomatik yedekleme kurar"
    echo "  $0 --cron-remove               -> Otomatik yedeklemeyi siler"
    echo "  $0 --tui                       -> Terminal arayuzunu acar"
    echo "  $0 --gui                       -> Grafik arayuzu acar"
}

case "$1" in
    --backup)
        yedekle "$2"
        ;;
    --restore)
        geri_yukle "$2" "$3"
        ;;
    --list)
        yedek_listele
        ;;
    --delete)
        yedek_sil "$2"
        ;;
    --report)
        rapor_olustur
        ;;
    --cron-add)
        cron_ekle "$2" "$3"
        ;;
    --cron-remove)
        cron_kaldir
        ;;
    --help|-h|"")
        kullanim_goster
        ;;
    *)
        echo "Bilinmeyen parametre: $1"
        kullanim_goster
        exit 1
        ;;
esac
