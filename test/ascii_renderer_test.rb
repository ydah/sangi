require_relative "test_helper"

class AsciiRendererTest < Minitest::Test
  def test_render_contains_main_sections
    steps = build_steps("1+2")
    text = Sangi::Renderer::AsciiRenderer.new(Sangi::Config.new).render(steps.last, total_steps: steps.size)

    assert_includes text, "expr:"
    assert_includes text, "step:"
    assert_includes text, "A"
    assert_includes text, "B"
    assert_includes text, "Work"
    assert_includes text, "+-----------+"
    assert_includes text, "values:"
  end

  def test_hist_mode_defaults_are_rendered
    config = Sangi::Config.new(mode: :hist)
    steps = build_steps("-12-7", config)
    text = Sangi::Renderer::AsciiRenderer.new(config).render(steps.last, total_steps: steps.size)

    assert_includes text, "mode: hist"
    assert_includes text, "zero: blank"
    assert_includes text, "sign: slash"
    assert_includes text, "/"
  end

  private

  def build_steps(source, config = Sangi::Config.new)
    expression = Sangi::Parser.new(config).parse(source)
    Sangi::Engine.new(config).build_steps(expression)
  end
end
