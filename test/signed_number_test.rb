require_relative "test_helper"

class SignedNumberTest < Minitest::Test
  def test_from_positive_integer
    number = Sangi::SignedNumber.from_integer(123)
    assert_equal 1, number.sign
    assert_equal [3, 2, 1], number.digits
    assert_equal 123, number.to_i
  end

  def test_from_negative_integer
    number = Sangi::SignedNumber.from_integer(-120)
    assert_equal(-1, number.sign)
    assert_equal [0, 2, 1], number.digits
    assert_equal(-120, number.to_i)
  end

  def test_zero_has_zero_sign
    number = Sangi::SignedNumber.from_integer(0)
    assert_equal 0, number.sign
    assert_equal [0], number.digits
    assert_equal 0, number.to_i
  end
end
