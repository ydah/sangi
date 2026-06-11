module Sangi
  module Exporter
    class TextExporter
      SEPARATOR = "=" * 60

      def initialize(config, renderer)
        @config = config
        @renderer = renderer
      end

      def export(path, steps)
        File.write(path, build_text(steps), mode: "w:UTF-8")
      rescue SystemCallError
        raise ExportError, "ログファイルを書き込めません: #{path}"
      end

      def build_text(steps)
        first = steps.first
        state = first&.numeric_state || {}
        lines = [
          "sangi calculation log",
          "version: #{VERSION}",
          "expr: #{state[:source]}",
          "normalized: #{state[:normalized]}",
          "mode: #{@config.mode}",
          "zero: #{@config.zero_mode}",
          "sign: #{@config.sign_mode}",
          "explain: #{@config.explain_mode}",
          ""
        ]
        steps.each do |step|
          lines << SEPARATOR
          lines << "step #{step.index}/#{steps.size}"
          lines << @renderer.render(step, total_steps: steps.size).chomp
        end
        lines << SEPARATOR unless steps.empty?
        lines.join("\n") + "\n"
      end
    end
  end
end
