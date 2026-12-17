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

tui_menu() {
    while true; do
        local secim
        secim=$(whiptail --title "Yedekleme Robotu (TUI)" --menu "Bir islem seciniz:" 18 60 9 \
            "1" "Yedekleme Yap" \
            "2" "Yedekten Geri Yukle" \
            "3" "Yedekleri Listele" \
            "4" "Eski Yedekleri Temizle" \
            "5" "Raporu Goster" \
            "6" "Otomatik Zamanlama Ekle (Cron)" \
            "7" "Otomatik Zamanlamayi Kaldir" \
            "8" "Cikis" 3>&1 1>&2 2>&3)

        if [ $? -ne 0 ] || [ "$secim" = "8" ]; then
            break
        fi

        case "$secim" in
            1)
                local dizin
                dizin=$(whiptail --inputbox "Yedeklenecek klasor yolu:" 10 60 "$HEDEF_DIZIN" 3>&1 1>&2 2>&3)
                if [ -n "$dizin" ]; then
                    local sonuc
                    sonuc=$(yedekle "$dizin")
                    whiptail --title "Sonuc" --msgbox "$sonuc" 10 60
                fi
                ;;
            2)
                local dosya
                dosya=$(whiptail --inputbox "Geri yuklenecek .tar.gz dosya yolu:" 10 60 "$YEDEK_KLASORU/" 3>&1 1>&2 2>&3)
                if [ -n "$dosya" ]; then
                    local sonuc
                    sonuc=$(geri_yukle "$dosya" "$HOME")
                    whiptail --title "Sonuc" --msgbox "$sonuc" 10 60
                fi
                ;;
            3)
                local liste
                liste=$(yedek_listele)
                whiptail --title "Yedek Listesi" --msgbox "$liste" 18 70
                ;;
            4)
                local sonuc
                sonuc=$(yedek_sil "$ESKI_YEDEK_SAYISI")
                whiptail --title "Temizlik" --msgbox "$sonuc" 10 60
                ;;
            5)
                local rapor
                rapor=$(rapor_olustur)
                whiptail --title "Rapor" --msgbox "$rapor" 15 60
                ;;
            6)
                local saat
                saat=$(whiptail --inputbox "Saat (00-23):" 10 40 "02" 3>&1 1>&2 2>&3)
                local dakika
                dakika=$(whiptail --inputbox "Dakika (00-59):" 10 40 "30" 3>&1 1>&2 2>&3)
                if [ -n "$saat" ] && [ -n "$dakika" ]; then
                    local sonuc
                    sonuc=$(cron_ekle "$saat" "$dakika")
                    whiptail --title "Cron" --msgbox "$sonuc" 10 60
                fi
                ;;
            7)
                local sonuc
                sonuc=$(cron_kaldir)
                whiptail --title "Cron" --msgbox "$sonuc" 10 60
                ;;
        esac
    done
}

gui_menu() {
    while true; do
        local secim
        secim=$(zenity --list --title="Yedekleme Robotu (GUI)" \
            --text="Yapmak istediginiz islemi secin:" \
            --column="Islem" \
            "Yedekleme Yap" \
            "Yedekten Geri Yukle" \
            "Yedekleri Listele" \
            "Eski Yedekleri Temizle" \
            "Raporu Goster" \
            "Otomatik Zamanlama Ekle" \
            "Otomatik Zamanlamayi Kaldir" \
            "Cikis" --width=400 --height=350)

        if [ $? -ne 0 ] || [ "$secim" = "Cikis" ] || [ -z "$secim" ]; then
            break
        fi

        case "$secim" in
            "Yedekleme Yap")
                local dizin
                dizin=$(zenity --file-selection --directory --title="Yedeklenecek Klasoru Secin")
                if [ -n "$dizin" ]; then
                    local sonuc
                    sonuc=$(yedekle "$dizin")
                    zenity --info --title="Sonuc" --text="$sonuc" --width=350
                fi
                ;;
            "Yedekten Geri Yukle")
                local dosya
                dosya=$(zenity --file-selection --title="Yedek Dosyasini (.tar.gz) Secin" --filename="$YEDEK_KLASORU/")
                if [ -n "$dosya" ]; then
                    local sonuc
                    sonuc=$(geri_yukle "$dosya" "$HOME")
                    zenity --info --title="Sonuc" --text="$sonuc" --width=350
                fi
                ;;
            "Yedekleri Listele")
                local liste
                liste=$(yedek_listele)
                zenity --info --title="Yedek Listesi" --text="$liste" --width=450
                ;;
            "Eski Yedekleri Temizle")
                local sonuc
                sonuc=$(yedek_sil "$ESKI_YEDEK_SAYISI")
                zenity --info --title="Temizlik" --text="$sonuc" --width=350
                ;;
            "Raporu Goster")
                local rapor
                rapor=$(rapor_olustur)
                zenity --info --title="Yedekleme Raporu" --text="$rapor" --width=400
                ;;
            "Otomatik Zamanlama Ekle")
                local saat
                saat=$(zenity --entry --title="Zamanlama" --text="Saat girin (ornek: 02):" --entry-text="02")
                local dakika
                dakika=$(zenity --entry --title="Zamanlama" --text="Dakika girin (ornek: 30):" --entry-text="30")
                if [ -n "$saat" ] && [ -n "$dakika" ]; then
                    local sonuc
                    sonuc=$(cron_ekle "$saat" "$dakika")
                    zenity --info --title="Cron" --text="$sonuc" --width=350
                fi
                ;;
            "Otomatik Zamanlamayi Kaldir")
                local sonuc
                sonuc=$(cron_kaldir)
                zenity --info --title="Cron" --text="$sonuc" --width=350
                ;;
        esac
    done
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
    --tui)
	tui_menu
	;;
    --gui)
        gui_menu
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

