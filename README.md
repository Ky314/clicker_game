# クッキークリッカー

Ruby on Rails 8 で作ったクッキークリッカーゲームです。

## 遊び方

- 大きなクッキーをクリックするとクッキーが増えます。
- 右側のショップでアイテムを買うと、1クリックあたりの枚数や毎秒の自動生産が増えます。
- アイテムの価格は、買うたびに 15% ずつ上がります。
- 進み具合はセッションごとにデータベースへ保存されます。ページを閉じている間も自動生産は進みます。

## 仕組み

| 部分 | 内容 |
| --- | --- |
| `app/models/player.rb` | クリック、購入、放置中の生産、リセット |
| `app/models/item.rb` | アイテムと価格の計算 |
| `app/models/player_item.rb` | プレイヤーが持っているアイテムの数 |
| `app/controllers/game_controller.rb` | 画面表示と JSON API（`/game/click`、`/game/buy_item/:id`、`/game/reset`） |
| `app/javascript/controllers/game_controller.js` | Stimulus で画面を更新（JavaScript がなくてもフォームで遊べます） |
| `db/seeds.rb` | ショップのアイテム |

## セットアップ

```bash
bundle install
bin/rails db:prepare   # データベースを作り、アイテムを登録する
bin/rails server
```

http://localhost:3000 を開いてください。

## テスト

```bash
bin/rails test
bin/rubocop
```
