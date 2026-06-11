require_relative "test_helper"

class AdditionEngineTest < Minitest::Test
  def test_addition_cases
    assert_result "1+2", 3
    assert_result "7+8", 15
    assert_result "9+9", 18
    assert_result "99+1", 100
    assert_result "123+45", 168
    assert_result "-12-7", -19
  end

  def test_steps_are_rod_level
    steps = steps_for("7+8")
    assert_operator steps.size, :>, 5
    assert steps.any? { |step| step.event.type == :place_rod }
    assert steps.any? { |step| step.event.type == :carry_to_next_place }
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
