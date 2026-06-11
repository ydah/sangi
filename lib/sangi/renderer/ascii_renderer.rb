module Sangi
  module Renderer
    class AsciiRenderer
      LABEL_WIDTH = 7
      CELL_WIDTH = CellRenderer::CELL_WIDTH

      def initialize(config)
        @config = config
        @cell_renderer = CellRenderer.new(config)
      end

      def render(step, total_steps:)
        lines = []
        lines.concat(header_lines(step, total_steps))
        lines << ""
        lines.concat(message_lines(step))
        lines << ""
        lines.concat(board_lines(step.board))
        lines << ""
        lines.concat(value_lines(step.board))
        lines << ""
        lines << "keys: n next / p prev / r reset / e end / a auto / q quit / ? help"
        lines.join("\n") + "\n"
      end

      private

      def header_lines(step, total_steps)
        state = step.numeric_state
        [
          "expr: #{state[:source]}",
          "normalized: #{state[:normalized]}",
          "result: #{state[:result_value]}",
          "step: #{step.index}/#{total_steps}",
          "mode: #{@config.mode}  zero: #{@config.zero_mode}  sign: #{@config.sign_mode}"
        ]
      end

      def message_lines(step)
        message = selected_message(step)
        lines = ["Step #{step.index}: #{step.title}"]
        lines << message if message && !message.empty?
        lines
      end

      def selected_message(step)
        case @config.explain_mode
        when :none then nil
        when :learn then step.learn_message || step.brief_message
        else step.brief_message
        end
      end

      def board_lines(board)
        places = (0...board.place_count).to_a.reverse
        lines = [place_header(places), border(places.size)]
        %i[a b work].each do |row_name|
          row = board.row(row_name)
          row_cells = render_row_cells(row, places)
          row_cells.each_with_index do |cell_line_parts, index|
            label = index.zero? ? row_label(row, board.highlight) : ""
            lines << format("%-#{LABEL_WIDTH}s", label) + "|" + cell_line_parts.join("|") + "|"
          end
          lines << border(places.size)
        end
        lines
      end

      def render_row_cells(row, places)
        slash_place = slash_place_for(row)
        rendered = places.map do |place|
          @cell_renderer.render(
            row.cells.fetch(place),
            row_sign: row.sign,
            slash: slash_place == place
          )
        end
        CellRenderer::CELL_HEIGHT.times.map do |line_index|
          parts = rendered.map { |cell_lines| cell_lines[line_index] }
          color_negative_row?(row) ? parts.map { |part| colorize(part) } : parts
        end
      end

      def place_header(places)
        format("%-#{LABEL_WIDTH}s", "") +
          places.map { |place| center(place_label(place), CELL_WIDTH) }.join(" ")
      end

      def border(place_count)
        format("%-#{LABEL_WIDTH}s", "") + "+" + (("-" * CELL_WIDTH) + "+") * place_count
      end

      def row_label(row, highlight)
        label = case row.name
                when :a then "A"
                when :b then "B"
                else "Work"
                end
        label += "-" if show_modern_negative_marker?(row)
        label += " *" if highlight && highlight[:row] == row.name
        label
      end

      def value_lines(board)
        [
          "values:",
          format("  A:     %s", board.row(:a).value),
          format("  B:     %s", board.row(:b).value),
          format("  Work:  %s", board.row(:work).value)
        ]
      end

      def place_label(place)
        labels = %w[ones tens hundreds thousands]
        labels.fetch(place, "10^#{place}")
      end

      def center(text, width)
        text = text[0, width]
        left = (width - text.length) / 2
        right = width - text.length - left
        (" " * left) + text + (" " * right)
      end

      def slash_place_for(row)
        return nil unless row.sign.negative?
        return nil unless %i[slash dual].include?(effective_sign_mode)

        row.cells.index { |cell| cell.value.positive? }
      end

      def show_modern_negative_marker?(row)
        return false unless row.sign.negative? && row.magnitude.positive?

        %i[modern dual].include?(effective_sign_mode)
      end

      def color_negative_row?(row)
        row.sign.negative? && row.magnitude.positive? && effective_sign_mode == :color && @config.color
      end

      def effective_sign_mode
        @config.sign_mode == :color && !@config.color ? :modern : @config.sign_mode
      end

      def colorize(text)
        "\e[31m#{text}\e[0m"
      end
    end
  end
end
