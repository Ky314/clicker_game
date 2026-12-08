# ゲームで購入できるアイテム（何度実行しても同じ結果になる）
[
  { name: "強化めん棒",     icon: "🥢", cost: 15,      points_per_click: 1,  points_per_second: 0,
    description: "クリック1回あたりのクッキー +1" },
  { name: "オーブン",       icon: "🔥", cost: 50,      points_per_click: 0,  points_per_second: 1,
    description: "毎秒 1 枚のクッキーを焼く" },
  { name: "パン職人",       icon: "🧑‍🍳", cost: 300,     points_per_click: 0,  points_per_second: 5,
    description: "毎秒 5 枚のクッキーを焼く" },
  { name: "黄金の手袋",     icon: "🧤", cost: 1_000,   points_per_click: 10, points_per_second: 0,
    description: "クリック1回あたりのクッキー +10" },
  { name: "クッキー農園",   icon: "🌾", cost: 2_500,   points_per_click: 0,  points_per_second: 30,
    description: "毎秒 30 枚のクッキーを収穫する" },
  { name: "クッキー工場",   icon: "🏭", cost: 20_000,  points_per_click: 0,  points_per_second: 150,
    description: "毎秒 150 枚のクッキーを量産する" },
  { name: "宇宙ベーカリー", icon: "🚀", cost: 250_000, points_per_click: 0,  points_per_second: 1_200,
    description: "毎秒 1,200 枚のクッキーを宇宙から届ける" }
].each do |attrs|
  Item.find_or_initialize_by(name: attrs[:name]).update!(attrs)
end
