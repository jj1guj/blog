# JJ1GUJのブログ

Hugo と Hollo を Docker Compose で動かす、Fediverse 連携ブログです。記事は Markdown で管理し、公開するとブログのアカウントから Fediverse に投稿します。

## セットアップと使い方

- [開発環境のセットアップ手順](docs/development-setup.md)
- [本番環境のセットアップ手順](docs/production-setup.md)
- [記事の作成](docs/writing-posts.md)
- [記事の自動投稿と OAuth 設定](publisher/README.md)
- [ローカルの Misskey との連合確認](docs/local-federation.md)

## 構成

```mermaid
flowchart LR
    clients["ブラウザー・Fediverse"]
    tunnel["Cloudflare Tunnel<br>本番のみ"]
    local["ローカルブラウザー"]
    caddy["Caddy"]
    hugo["Hugo<br>Markdown からサイト生成"]
    hollo["Hollo"]
    postgres[("PostgreSQL")]
    goatcounter["GoatCounter"]
    publisher["Publisher"]
    postmap["投稿対応表"]

    clients --> tunnel --> caddy
    local --> caddy
    hugo -->|"生成ファイル"| caddy
    caddy -->|"未生成のページ"| hollo
    caddy -->|"/gc/"| goatcounter
    hollo <--> postgres
    hugo -. RSS .-> publisher
    publisher -->|"投稿 API"| hollo
    publisher --> postmap --> caddy
```

## イメージのバージョン

`compose.yml`、`compose.dev.yml`、`publisher/Dockerfile` のイメージは、`latest` ではなくバージョンとダイジェストで固定しています。新しいバージョンが出ると、[Renovate](https://docs.renovatebot.com/) が `master` へ更新のプルリクエストを作ります。設定は [renovate.json](renovate.json) にあります。

- 自動でマージはしません。リリースノートを確認してからマージしてください。Hollo の更新では、PR に書かれた確認事項とバックアップの手順に従ってください。
- タグを変えずに中身だけ作り直されたイメージ（ダイジェストの更新）は、週に1回まとめて PR にします。
- PostgreSQL のメジャーバージョンを上げるにはデータの移行が必要なため、Renovate の対象外にしています。

## ライセンス

[MIT License](LICENSE) です。ただし `static/` 以下の favicon 類は対象外です。`layouts/` の一部は [hugo-PaperMod](https://github.com/adityatelange/hugo-PaperMod)（MIT License）をもとにしています。詳しくは [LICENSE](LICENSE) を参照してください。
