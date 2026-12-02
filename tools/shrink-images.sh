#!/bin/sh
# 記事に置く写真を縮小し、EXIF などのメタデータを削除する。
#
# 使い方: tools/shrink-images.sh 画像ファイル...
#
# - 長辺が MAX_SIZE（既定 3200px）を超える画像を縮小する。小さい画像は拡大しない。
# - EXIF（位置情報など）・XMP・IPTC を削除する。色を保つため ICC プロファイルは残す。
# - 削除で向きの情報も消えるため、先に画像を正しい向きに回転しておく。
# - 縮小もメタデータの削除も要らない画像は、再エンコードで劣化させないよう触らない。
#
# 対象は JPEG・PNG・WebP。ファイルは上書きする。
# ImageMagick 6 は PNG の EXIF（eXIf チャンク）を読めないため、PNG のメタデータは削除できない。
# ImageMagick（6 / 7 のどちらでもよい）が必要。macOS は `brew install imagemagick`、
# Debian / Ubuntu は `sudo apt install imagemagick` で入る。

set -eu

MAX_SIZE=${MAX_SIZE:-3200}
QUALITY=${QUALITY:-90}

main() {
	if command -v magick >/dev/null 2>&1; then
		im_identify='magick identify'
		im_convert='magick'
	elif command -v identify >/dev/null 2>&1 && command -v convert >/dev/null 2>&1; then
		im_identify='identify'
		im_convert='convert'
	else
		echo "ImageMagick not found. Install it and try again." >&2
		return 1
	fi

	if [ "$#" -eq 0 ]; then
		echo "Usage: $0 IMAGE..." >&2
		return 1
	fi

	for file in "$@"; do
		case $(printf '%s' "$file" | tr '[:upper:]' '[:lower:]') in
			*.jpg | *.jpeg | *.png | *.webp) ;;
			*) continue ;;
		esac
		shrink "$file"
	done
}

shrink() {
	file=$1

	size=$($im_identify -ping -format '%w %h\n' "$file" | head -n 1)
	width=${size% *}
	height=${size#* }
	large=false
	if [ "$width" -gt "$MAX_SIZE" ] || [ "$height" -gt "$MAX_SIZE" ]; then
		large=true
	fi

	# ICC 以外のプロファイル（exif・xmp・iptc など）が残っていれば削除が要る。
	metadata=false
	if profiles "$file" | grep -qvx 'icc'; then
		metadata=true
	fi

	if [ "$large" = false ] && [ "$metadata" = false ]; then
		return 0
	fi

	set -- "$file" -auto-orient +profile '!icc,*'
	if [ "$large" = true ]; then
		set -- "$@" -resize "${MAX_SIZE}x${MAX_SIZE}>"
	fi
	case $(printf '%s' "$file" | tr '[:upper:]' '[:lower:]') in
		*.png) format=PNG ;;
		*.webp) format=WEBP; set -- "$@" -quality "$QUALITY" ;;
		*) format=JPEG; set -- "$@" -quality "$QUALITY" ;;
	esac

	# 一時ファイルに書き出してから中身を書き戻し、元のファイルの権限を保つ。
	tmp=$(mktemp)
	if ! $im_convert "$@" "$format:$tmp"; then
		rm -f "$tmp"
		return 1
	fi
	cat "$tmp" >"$file"
	rm -f "$tmp"

	echo "Shrank and stripped metadata: $file (${width}x${height} → $($im_identify -ping -format '%wx%h\n' "$file" | head -n 1))"
}

# 画像に含まれるプロファイルの名前を 1 行に 1 つ出力する。
profiles() {
	# ImageMagick 7 は %[profiles] でカンマ区切りの一覧を返す。
	# 6 は版によって対応していないため、時間はかかるが -verbose の出力から読み取る。
	if [ "$im_identify" = 'magick identify' ]; then
		# プロファイルが 1 つもない画像では警告が出るだけなので、標準エラーは捨てる。
		$im_identify -ping -format '%[profiles]\n' "$1" 2>/dev/null | head -n 1 | tr ',' '\n' | sed '/^$/d'
	else
		$im_identify -ping -verbose "$1" | sed -n 's/^ *Profile-\([^:]*\):.*/\1/p'
	fi
}

main "$@"
