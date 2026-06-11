require_relative "test_helper"

class StepViewerTest < Minitest::Test
  def test_end_key_renders_last_step
    config = Sangi::Config.new
    expression = Sangi::Parser.new(config).parse("7+8")
    steps = Sangi::Engine.new(config).build_steps(expression)
    input = StringIO.new("e\nq\n")
    output = StringIO.new

    Sangi::StepViewer.new(
      steps: steps,
      renderer: Sangi::Renderer::AsciiRenderer.new(config),
      input: input,
      output: output,
      clear_screen: false
    ).start

    assert_includes output.string, "step: #{steps.size}/#{steps.size}"
    assert_includes output.string, "Work:  15"
  end

  def test_navigation_help_and_autoplay_keys
    config = Sangi::Config.new
    expression = Sangi::Parser.new(config).parse("0+0")
    steps = Sangi::Engine.new(config).build_steps(expression)
    input = StringIO.new("n\np\nr\n?\nx\na\n")
    output = StringIO.new
    viewer = Sangi::StepViewer.new(
      steps: steps,
      renderer: Sangi::Renderer::AsciiRenderer.new(config),
      input: input,
      output: output,
      clear_screen: false
    )

    viewer.start

    assert_includes output.string, "n/Enter: next"
    assert_includes output.string, "step: #{steps.size}/#{steps.size}"
  end

  def test_autoplay_can_be_stopped_with_second_a
    config = Sangi::Config.new
    expression = Sangi::Parser.new(config).parse("7+8")
    steps = Sangi::Engine.new(config).build_steps(expression)
    input = StringIO.new("a\na\nq\n")
    output = StringIO.new

    Sangi::StepViewer.new(
      steps: steps,
      renderer: Sangi::Renderer::AsciiRenderer.new(config),
      input: input,
      output: output,
      clear_screen: false
    ).start

    refute_includes output.string, "step: #{steps.size}/#{steps.size}"
  end
end
