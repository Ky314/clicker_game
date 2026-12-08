require "test_helper"

class PlayerTest < ActiveSupport::TestCase
  test "new player starts with defaults" do
    player = Player.create!
    assert_equal 0, player.points
    assert_equal 1, player.points_per_click
    assert_equal 0, player.points_per_second
    assert_not_nil player.last_collected_at
  end

  test "click adds points_per_click" do
    player = players(:beginner)
    player.click!
    assert_equal 1, player.points
    assert_equal 1, player.total_clicks
  end

  test "buying an item spends points and raises rates" do
    player = players(:rich)
    player.buy!(items(:rolling_pin))
    player.buy!(items(:oven))

    assert_equal 1000 - 15 - 50, player.points
    assert_equal 2, player.points_per_click
    assert_equal 1, player.points_per_second
    assert_equal 1, player.quantity_of(items(:oven))
    assert_equal 58, player.price_of(items(:oven))
  end

  test "cannot buy without enough points" do
    player = players(:beginner)
    assert_raises(Player::NotEnoughPoints) { player.buy!(items(:oven)) }
    assert_equal 0, player.reload.points
    assert_equal 0, player.player_items.count
  end

  test "idle production is collected over time" do
    player = players(:rich)
    player.buy!(items(:oven))
    start = player.last_collected_at

    player.collect_idle_points!(start + 10.5.seconds)
    assert_equal 1000 - 50 + 10, player.points
    # 端数の 0.5 秒は持ち越される
    assert_in_delta (start + 10.seconds).to_f, player.last_collected_at.to_f, 0.001
  end

  test "reset clears progress" do
    player = players(:rich)
    player.buy!(items(:oven))
    player.reset!

    assert_equal 0, player.points
    assert_equal 0, player.points_per_second
    assert_equal 0, player.player_items.count
  end
end
