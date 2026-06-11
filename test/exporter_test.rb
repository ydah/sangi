require_relative "test_helper"

class ExporterTest < Minitest::Test
  def test_export_writes_file
    Dir.mktmpdir do |dir|
      path = File.join(dir, "steps.txt")
      config = Sangi::Config.new
      steps = steps_for("1+2", config)
      renderer = Sangi::Renderer::AsciiRenderer.new(config)

      Sangi::Exporter::TextExporter.new(config, renderer).export(path, steps)

      text = File.read(path, encoding: "UTF-8")
      assert_includes text, "sangi calculation log"
      assert_includes text, "expr: 1+2"
      assert_includes text, "step 1/"
    end
  end

  def test_export_error
    config = Sangi::Config.new
    steps = steps_for("1+2", config)
    renderer = Sangi::Renderer::AsciiRenderer.new(config)

    assert_raises(Sangi::ExportError) do
      Sangi::Exporter::TextExporter.new(config, renderer).export("/no/such/directory/steps.txt", steps)
    end
  end

  private

  def steps_for(source, config)
    expression = Sangi::Parser.new(config).parse(source)
    Sangi::Engine.new(config).build_steps(expression)
  end
end
