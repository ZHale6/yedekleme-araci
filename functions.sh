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
