+++
{{- /* .Date や now は実行環境のタイムゾーンになるため、オフセットのない日時を time.AsTime で読んで hugo.toml の timeZone を取り出す。 */}}
date = '{{ (now.In (time.AsTime "2000-01-01T00:00:00").Location).Format "2006-01-02T15:04:05-07:00" }}'
draft = true
title = '{{ replace .File.ContentBaseName "-" " " | title }}'
+++
