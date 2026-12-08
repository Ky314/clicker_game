require "test_helper"

class ItemTest < ActiveSupport::TestCase
  test "price grows by 15% per owned item" do
    item = items(:oven)
    assert_equal 50, item.price_for(0)
    assert_equal 58, item.price_for(1)
    assert_equal 67, item.price_for(2)
  end

  test "requires a positive cost" do
    item = Item.new(name: "タダのクッキー", cost: 0)
    assert_not item.valid?
  end
end
