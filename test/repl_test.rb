require_relative "test_helper"

class REPLTest < Minitest::Test
  def test_help_and_quit
    input = StringIO.new(":help\n:q\n")
    output = StringIO.new

    status = Sangi::REPL.new(config: Sangi::Config.new, input: input, output: output).start

    assert_equal 0, status
    assert_includes output.string, "sangi>"
    assert_includes output.string, "式を入力すると計算を開始します"
  end

  def test_expression_enters_step_viewer_and_returns_to_repl
    input = StringIO.new("7+8\nq\n:q\n")
    output = StringIO.new

    status = Sangi::REPL.new(config: Sangi::Config.new, input: input, output: output).start

    assert_equal 0, status
    assert_includes output.string, "expr: 7+8"
    assert_includes output.string, "sangi>"
  end
end
