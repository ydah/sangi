require_relative "test_helper"

class SubtractionEngineTest < Minitest::Test
  def test_subtraction_cases
    assert_result "8-3", 5
    assert_result "12-7", 5
    assert_result "100-7", 93
    assert_result "1000-1", 999
    assert_result "7-12", -5
    assert_result "-12+7", -5
    assert_result "3--5", 8
    assert_result "5-5", 0
  end

  def test_borrow_steps_are_generated
    steps = steps_for("100-7")
    assert steps.any? { |step| step.event.type == :borrow_from_upper_place }
    assert_equal 93, steps.last.board.row(:work).value
  end

  private

  def assert_result(source, expected)
    assert_equal expected, steps_for(source).last.board.row(:work).value
  end

  def steps_for(source)
    config = Sangi::Config.new
    expression = Sangi::Parser.new(config).parse(source)
    Sangi::Engine.new(config).build_steps(expression)
  end
end
