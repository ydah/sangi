require_relative "test_helper"

class CLITest < Minitest::Test
  def test_version
    stdout, stderr = capture_io do
      assert_equal 0, Sangi::CLI.new.run(["--version"])
    end
    assert_empty stderr
    assert_equal "0.1.0\n", stdout
  end

  def test_help
    stdout, stderr = capture_io do
      assert_equal 0, Sangi::CLI.new.run(["--help"])
    end
    assert_empty stderr
    assert_includes stdout, "Usage: sangi [EXPR] [options]"
    assert_includes stdout, "Examples:"
  end

  def test_all_outputs_steps
    stdout, stderr = capture_io do
      assert_equal 0, Sangi::CLI.new.run(["1+2", "--all"])
    end
    assert_empty stderr
    assert_includes stdout, "result: 3"
    assert_includes stdout, "values:"
    assert_includes stdout, "Work:"
  end

  def test_negative_expression_is_not_treated_as_option
    stdout, stderr = capture_io do
      assert_equal 0, Sangi::CLI.new.run(["-12+7", "--all"])
    end
    assert_empty stderr
    assert_includes stdout, "result: -5"
    assert_includes stdout, "Work:  -5"
  end

  def test_export_without_all
    Dir.mktmpdir do |dir|
      path = File.join(dir, "steps.txt")
      stdout, stderr = capture_io do
        assert_equal 0, Sangi::CLI.new.run(["128+47", "--export", path])
      end
      assert_empty stdout
      assert_empty stderr
      assert File.exist?(path)
      assert_includes File.read(path), "result: 175"
    end
  end

  def test_invalid_expression_returns_one
    stdout, stderr = capture_io do
      assert_equal 1, Sangi::CLI.new.run(["1.2+3", "--all"])
    end
    assert_empty stdout
    assert_includes stderr, "入力式を解釈できません"
  end

  def test_max_steps_error
    stdout, stderr = capture_io do
      assert_equal 1, Sangi::CLI.new.run(["128+47", "--all", "--max-steps", "1"])
    end
    assert_empty stdout
    assert_includes stderr, "ステップ数が上限を超えました"
  end

  def test_color_sign_falls_back_for_captured_output
    stdout, stderr = capture_io do
      assert_equal 0, Sangi::CLI.new.run(["-12+7", "--sign", "color", "--all"])
    end
    assert_empty stderr
    refute_includes stdout, "\e[31m"
    assert_includes stdout, "Work-"
  end
end
