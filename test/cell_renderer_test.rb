require_relative "test_helper"

class CellRendererTest < Minitest::Test
  def setup
    @factory = Sangi::RodFactory.new
  end

  def test_zero_digit_mode
    renderer = Sangi::Renderer::CellRenderer.new(Sangi::Config.new(zero_mode: :digit))
    text = renderer.render(Sangi::Cell.empty(place_index: 0)).join("\n")
    assert_includes text, "0"
  end

  def test_zero_circle_mode
    renderer = Sangi::Renderer::CellRenderer.new(Sangi::Config.new(zero_mode: :circle))
    text = renderer.render(Sangi::Cell.empty(place_index: 0)).join("\n")
    assert_includes text, "o"
  end

  def test_zero_blank_mode
    renderer = Sangi::Renderer::CellRenderer.new(Sangi::Config.new(zero_mode: :blank))
    text = renderer.render(Sangi::Cell.empty(place_index: 0)).join("\n")
    refute_includes text, "0"
    refute_includes text, "o"
  end

  def test_vertical_seven
    cell = Sangi::Cell.from_digit(place_index: 0, digit: 7, rod_factory: @factory)
    text = Sangi::Renderer::CellRenderer.new(Sangi::Config.new).render(cell).join("\n")
    assert_includes text, "-----"
    assert_includes text, "| |"
  end

  def test_horizontal_seven
    cell = Sangi::Cell.from_digit(place_index: 1, digit: 7, rod_factory: @factory)
    text = Sangi::Renderer::CellRenderer.new(Sangi::Config.new).render(cell).join("\n")
    assert_includes text, "-----"
    assert_includes text, "|"
  end

  def test_slash_marker
    cell = Sangi::Cell.from_digit(place_index: 0, digit: 1, rod_factory: @factory)
    text = Sangi::Renderer::CellRenderer.new(Sangi::Config.new).render(cell, row_sign: -1, slash: true).join("\n")
    assert_includes text, "/"
  end
end
