#!/bin/bash

#log tutma
log_yaz() {
	local mesaj="$1"
	echo"$(date '+%Y-%m-%d %H:%M:%S') | $mesaj" >> "$LOG_DOSYASI"
}

#Yedekleme yapma
yedekle() {
    local kaynak="${1:-$HEDEF_DIZIN}"

    if [ ! -d "$kaynak" ]; then
        echo "HATA: Yedeklenecek klasor bulunamadi -> $kaynak"
        log_yaz "HATA: Yedekleme basarisiz, klasor yok ($kaynak)"
        return 1
    fi

    mkdir -p "$YEDEK_KLASORU"
    local tarih
    tarih=$(date '+%Y-%m-%d_%H-%M-%S')
    local yedek_adi="yedekleme-$tarih.tar.gz"
    local yedek_yolu="$YEDEK_KLASORU/$yedek_adi"

    tar -czf "$yedek_yolu" -C "$(dirname "$kaynak")" "$(basename "$kaynak")" 2>/dev/null
    local durum=$?

    if [ "$durum" -ne 0 ]; then
        echo "HATA: Yedekleme sirasinda sorun olustu!"
        log_yaz "HATA: tar komutu basarisiz ($kaynak)"
        return 1
    fi

    echo "BASARILI: Yedek olusturuldu -> $yedek_yolu"
    log_yaz "BASARILI: Yedekleme tamamlandi ($yedek_yolu)"
}

#Yedekten geri yukleme
yedekle() {
    local kaynak="${1:-$HEDEF_DIZIN}"

    if [ ! -d "$kaynak" ]; then
        echo "HATA: Yedeklenecek klasor bulunamadi -> $kaynak"
        log_yaz "HATA: Yedekleme basarisiz, klasor yok ($kaynak)"
        return 1
    fi

    mkdir -p "$YEDEK_KLASORU"
    local tarih
    tarih=$(date '+%Y-%m-%d_%H-%M-%S')
    local yedek_adi="yedekleme-$tarih.tar.gz"
    local yedek_yolu="$YEDEK_KLASORU/$yedek_adi"

    tar -czf "$yedek_yolu" -C "$(dirname "$kaynak")" "$(basename "$kaynak")" 2>/dev/null
    local durum=$?

    if [ "$durum" -ne 0 ]; then
        echo "HATA: Yedekleme sirasinda sorun olustu!"
        log_yaz "HATA: tar komutu basarisiz ($kaynak)"
        return 1
    fi

    echo "BASARILI: Yedek olusturuldu -> $yedek_yolu"
    log_yaz "BASARILI: Yedekleme tamamlandi ($yedek_yolu)"
}

#Yedekleri listeleme
yedek_listele() {
    if [ ! -d "$YEDEK_KLASORU" ]; then
        echo "Henuz hic yedekleme klasoru yok."
        return 0
    fi

    echo "--- Mevcut Yedekler ---"
    local liste
    liste=$(find "$YEDEK_KLASORU" -maxdepth 1 -type f | grep -E "yedekleme-.*\.tar\.gz$" | sort)

    if [ -z "$liste" ]; then
        echo "Hic yedek dosyasi bulunamadi."
    else
        echo "$liste"
    fi
}

#Eski yedekleri silme
yedek_sil() {
    local saklanacak_sayi="${1:-$ESKI_YEDEK_SAYISI}"

    if [ ! -d "$YEDEK_KLASORU" ]; then
        echo "Yedek klasoru bulunamadi."
        return 0
    fi

    local yedekler=()
    local dosya
    while IFS= read -r dosya; do
        yedekler+=("$dosya")
    done < <(find "$YEDEK_KLASORU" -maxdepth 1 -type f -name "yedekleme-*.tar.gz" | sort)

    local toplam=${#yedekler[@]}
    if [ "$toplam" -le "$saklanacak_sayi" ]; then
        echo "Silinecek eski yedek yok. (Toplam: $toplam, Sinir: $saklanacak_sayi)"
        return 0
    fi

    local silinecek_adet=$((toplam - saklanacak_sayi))
    local i
    for ((i=0; i<silinecek_adet; i++)); do
        rm -f "${yedekler[$i]}"
        echo "Eski yedek silindi: ${yedekler[$i]}"
        log_yaz "BILGI: Eski yedek silindi (${yedekler[$i]})"
    done
}

#Rapor olusurma
rapor_olustur() {
    echo "=============================="
    echo "      YEDEKLEME RAPORU        "
    echo "=============================="

    if [ -d "$YEDEK_KLASORU" ]; then
        local sayi
        sayi=$(find "$YEDEK_KLASORU" -maxdepth 1 -type f -name "yedekleme-*.tar.gz" | wc -l)
        local boyut
        boyut=$(du -sh "$YEDEK_KLASORU" 2>/dev/null | cut -f1)
        echo "Toplam yedek sayisi : $sayi"
        echo "Yedeklerin boyutu   : $boyut"
    else
        echo "Toplam yedek sayisi : 0"
        echo "Yedeklerin boyutu   : 0"
    fi

    local kalan_alan
    kalan_alan=$(df -h "$HOME" | tail -1 | awk '{print $4}')
    echo "Kalan disk alani    : $kalan_alan"
    echo "Log dosyasi         : $LOG_DOSYASI"
    echo "=============================="
}

#Cron ekleme
cron_ekle() {
    local saat="${1:-02}"
    local dakika="${2:-00}"
    local betik_yolu="$SCRIPT_DIR/yedekle.sh"
    local yeni_gorev="$dakika $saat * * * $betik_yolu --backup $HEDEF_DIZIN"

    (crontab -l 2>/dev/null | grep -v "yedekle.sh"; echo "$yeni_gorev") | crontab -
    local durum=$?

    if [ "$durum" -ne 0 ]; then
        echo "HATA: Cron gorevi eklenemedi."
        log_yaz "HATA: Cron eklenemedi"
        return 1
    fi

    echo "BASARILI: Her gun saat $saat:$dakika icin otomatik yedekleme kuruldu."
    log_yaz "BASARILI: Cron eklendi ($yeni_gorev)"
}

#Cron kaldirma
cron_kaldir() {
    crontab -l 2>/dev/null | grep -v "yedekle.sh" | crontab -
    echo "BASARILI: Otomatik yedekleme zamanlayicisi kaldirildi."
    log_yaz "BILGI: Cron gorevi kaldirildi"
}
