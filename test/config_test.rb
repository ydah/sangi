require_relative "test_helper"

class ConfigTest < Minitest::Test
  def test_edu_defaults
    config = Sangi::Config.new
    assert_equal :edu, config.mode
    assert_equal :digit, config.zero_mode
    assert_equal :modern, config.sign_mode
    assert_equal :brief, config.explain_mode
  end

  def test_hist_defaults
    config = Sangi::Config.new(mode: :hist)
    assert_equal :blank, config.zero_mode
    assert_equal :slash, config.sign_mode
  end

  def test_invalid_mode
    assert_raises(Sangi::ValidationError) { Sangi::Config.new(mode: :bad) }
  end

  def test_max_steps_must_be_positive
    assert_raises(Sangi::ValidationError) { Sangi::Config.new(max_steps: 0) }
  end
end
