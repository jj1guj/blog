#!/bin/sh
# 本番の Hugo コンテナーで、サイト全体をビルドして公開する（compose.yml の hugo サービス）。
#
# --watch の差分ビルドは変更を拾い漏らすことがある（下書きを公開したとき、記事の画像が
# 見つからない状態で出力された）。本番では毎回サイト全体をビルドする。
#
# releases/ の下の新しいフォルダーへビルドし、成功したときだけ current の
# シンボリックリンクを切り替える。ビルドに失敗したときは、公開中のサイトを変えない。
# Caddy と publisher は current を参照する。

set -eu

out=/public
releases="$out/releases"
mkdir -p "$releases"
# 名前を見てビルドした日時がわかるよう、日時から始める。
release="$(basename "$(mktemp -d "$releases/$(date -u +%Y%m%dT%H%M%SZ)-XXXXXX")")"

if ! hugo --destination "$releases/$release" --noTimes "$@"; then
	rm -rf "${releases:?}/$release"
	echo "Build failed; the published site is unchanged." >&2
	exit 1
fi

# 開発用の構成（compose.dev.yml）は current に直接出力するため、実際のフォルダーになっている
# ことがある。シンボリックリンクで置き換えられるよう、先に削除する。
if [ -d "$out/current" ] && [ ! -L "$out/current" ]; then
	rm -rf "${out:?}/current"
fi

# リンクを作ってから名前を変えると、current は常にどちらかのビルドを指す。
# ボリュームのマウント先は Caddy と publisher で異なるため、相対パスでリンクする。
rm -f "$out/current.tmp"
ln -s "releases/$release" "$out/current.tmp"
mv -Tf "$out/current.tmp" "$out/current"
echo "Published releases/$release"

# 古いビルドを削除する。切り替えの直前に古いビルドを読み始めた Caddy や publisher が
# 読み終えられるよう、新しいものから 3 つは残す。
# 公開中のビルドは必ず残す。
ls -1t "$releases" | tail -n +4 | while read -r old; do
	[ "$old" = "$release" ] && continue
	rm -rf "${releases:?}/$old"
done
