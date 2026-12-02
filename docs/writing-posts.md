# 記事の作成

記事は開発環境で作成して push し、本番環境では pull するだけで公開します。

## 1. 開発環境で記事を作る

[開発環境](development-setup.md)の Hugo を起動した状態で、リポジトリのルートから実行します。`<article-name>` は記事のスラッグに置き換えてください。

```sh
docker compose -f compose.dev.yml exec hugo hugo new content posts/<article-name>/index.md
```

`content/posts/<article-name>/index.md` が作成されます。

作成されたファイルの `title` を編集し、`+++` の下に Markdown で本文を書きます。開発環境では下書きも表示されるので、`http://127.0.0.1:28080/` で確認しながら書けます。

### 画像

画像は記事と同じフォルダーに置きます。サイトには長辺 1600px の WebP に縮小したものが公開され、元の画像は公開されません。長辺が 1600px を超える画像は、タップしたときの拡大表示用に長辺 2400px の WebP も公開されます。

リポジトリが大きくなりすぎないよう、写真はコミットする前に `tools/shrink-images.sh` で長辺 3200px 以内に縮小し、位置情報などの EXIF を削除します。ImageMagick が必要です（macOS は `brew install imagemagick`、Debian / Ubuntu は `sudo apt install imagemagick`）。

```sh
tools/shrink-images.sh content/posts/<article-name>/*.jpg
```

次のコマンドを一度実行しておくと、コミットするたびに追加・変更した画像へ自動で実行されます。

```sh
git config core.hooksPath .githooks
```

縮小せずにコミットしたいときは `git commit --no-verify` を使います。

## 2. push する

書き終えたら `draft = false` にして、commit と push をします。`draft = true` のまま push した記事は、本番環境では公開されません。未来の日付の記事も公開されません。

## 3. 本番環境で pull する

```sh
git pull
```

Hugo が変更を検知してビルドし、記事が公開されます。

Hugo の起動時に存在しなかった `static/` を初めて追加した場合は、自動で反映されません。pull 後に一度だけ `docker compose restart hugo` を実行し、監視対象に追加してください。

publisher が有効でアクセストークンが設定され、初回確認を終えていれば、新しい記事は Fediverse にも自動投稿されます。初回確認時に既にあった記事は、既定では投稿されません。

投稿済み記事の修正や削除は Fediverse の投稿に反映されません。詳しくは[記事の自動投稿](../publisher/README.md)を参照してください。
