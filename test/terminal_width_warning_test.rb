require_relative "test_helper"

class TerminalWidthWarningTest < Minitest::Test
  class FakeTTY
    def initialize(width)
      @width = width
    end

    def tty?
      true
    end

    def winsize
      [24, @width]
    end
  end

  class FakePipe
    def tty?
      false
    end
  end

  def test_message_is_nil_for_wide_terminal
    steps = steps_for("128+47")
    warning = Sangi::TerminalWidthWarning.new(output: FakeTTY.new(120))

    assert_nil warning.message(steps)
  end

  def test_message_is_returned_for_narrow_terminal
    steps = steps_for("128+47")
    warning = Sangi::TerminalWidthWarning.new(output: FakeTTY.new(30))

    assert_includes warning.message(steps), "output may wrap"
  end

  def test_message_is_nil_for_non_tty
    steps = steps_for("128+47")
    warning = Sangi::TerminalWidthWarning.new(output: FakePipe.new)

    assert_nil warning.message(steps)
  end

  private

  def steps_for(source)
    config = Sangi::Config.new
    expression = Sangi::Parser.new(config).parse(source)
    Sangi::Engine.new(config).build_steps(expression)
  end
end
