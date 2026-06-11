require_relative "test_helper"

class ParserTest < Minitest::Test
  def setup
    @config = Sangi::Config.new
    @parser = Sangi::Parser.new(@config)
  end

  def test_parse_simple_addition
    expr = @parser.parse("1+2")
    assert_equal 1, expr.left
    assert_equal :+, expr.operator
    assert_equal 2, expr.right
  end

  def test_parse_subtraction_with_spaces
    expr = @parser.parse("1 - 2")
    assert_equal 1, expr.left
    assert_equal :-, expr.operator
    assert_equal 2, expr.right
  end

  def test_parse_negative_left
    expr = @parser.parse("-1+2")
    assert_equal(-1, expr.left)
    assert_equal :+, expr.operator
    assert_equal 2, expr.right
  end

  def test_parse_double_minus
    expr = @parser.parse("3--5")
    assert_equal 3, expr.left
    assert_equal :-, expr.operator
    assert_equal(-5, expr.right)
    assert_equal 5, expr.effective_right
    assert_equal "3 + 5", expr.normalized_source
  end

  def test_parse_spaced_negative_right
    expr = @parser.parse("3 - -5")
    assert_equal 3, expr.left
    assert_equal :-, expr.operator
    assert_equal(-5, expr.right)
  end

  def test_reject_multiple_operators
    assert_raises(Sangi::ParseError) { @parser.parse("1+2+3") }
  end

  def test_reject_double_plus
    assert_raises(Sangi::ParseError) { @parser.parse("1++2") }
  end

  def test_reject_decimal
    assert_raises(Sangi::ParseError) { @parser.parse("1.2+3") }
  end

  def test_reject_too_many_digits
    parser = Sangi::Parser.new(Sangi::Config.new(max_digits: 2))
    assert_raises(Sangi::ValidationError) { parser.parse("123+1") }
  end
end
