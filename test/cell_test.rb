require_relative "test_helper"

class CellTest < Minitest::Test
  def setup
    @factory = Sangi::RodFactory.new
  end

  def test_digit_seven
    cell = Sangi::Cell.from_digit(place_index: 0, digit: 7, rod_factory: @factory)
    assert_equal 7, cell.value
    assert_equal 1, cell.five_rods.size
    assert_equal 2, cell.unit_rods.size
  end

  def test_orientation_alternates
    assert_equal :vertical, Sangi::Cell.empty(place_index: 0).orientation
    assert_equal :horizontal, Sangi::Cell.empty(place_index: 1).orientation
  end

  def test_clone_deep_keeps_arrays_independent
    cell = Sangi::Cell.from_digit(place_index: 0, digit: 2, rod_factory: @factory)
    clone = cell.clone_deep
    clone.unit_rods.pop
    assert_equal 2, cell.unit_rods.size
    assert_equal 1, clone.unit_rods.size
  end
end
