require "test_helper"

class GameControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get root_url
    assert_response :success
    assert_select ".cookie"
    assert_select ".item", Item.count
  end

  test "index returns state as json" do
    get root_url(format: :json)
    assert_response :success
    assert_equal 0, response.parsed_body["points"]
    assert_equal Item.count, response.parsed_body["items"].size
  end

  test "player is kept in the session" do
    assert_difference("Player.count", 1) do
      get root_url
      post click_game_url, as: :json
      post click_game_url, as: :json
    end
    assert_equal 2, response.parsed_body["points"]
    assert_equal 1, response.parsed_body["earned"]
  end

  test "click without javascript redirects to the game" do
    post click_game_url
    assert_redirected_to root_url
  end

  test "buy item" do
    get root_url
    player = Player.order(:id).last
    player.update!(points: 100)

    post buy_item_url(items(:oven)), as: :json
    assert_response :success
    assert_equal 50, response.parsed_body["points"]
    assert_equal 1, response.parsed_body["points_per_second"]
  end

  test "buy item without enough points" do
    post buy_item_url(items(:oven)), as: :json
    assert_response :unprocessable_content
    assert_match "クッキーが足りません", response.parsed_body["error"]
  end

  test "buy unknown item" do
    post buy_item_url(id: 0), as: :json
    assert_response :not_found
  end

  test "reset" do
    post click_game_url, as: :json
    post reset_game_url
    assert_redirected_to root_url
    assert_equal 0, Player.order(:id).last.points
  end
end
