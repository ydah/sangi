require_relative "test_helper"

class BoardTest < Minitest::Test
  def setup
    @factory = Sangi::RodFactory.new
  end

  def test_row_value
    row = Sangi::Row.from_integer(name: :a, value: -128, place_count: 3, rod_factory: @factory)
    assert_equal(-128, row.value)
  end

  def test_board_from_numbers
    board = Sangi::Board.from_numbers(
      a: 12,
      b: 7,
      work: 0,
      place_count: 2,
      rod_factory: @factory
    )
    assert_equal 12, board.row(:a).value
    assert_equal 7, board.row(:b).value
    assert_equal 0, board.row(:work).value
  end

  def test_clone_deep
    board = Sangi::Board.from_numbers(
      a: 12,
      b: 7,
      work: 0,
      place_count: 2,
      rod_factory: @factory
    )
    clone = board.clone_deep
    clone.row(:a).cells[0].unit_rods.pop
    assert_equal 12, board.row(:a).value
    assert_equal 11, clone.row(:a).value
  end
end
