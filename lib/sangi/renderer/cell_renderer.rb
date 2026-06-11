module Sangi
  module Renderer
    class CellRenderer
      CELL_WIDTH = 11
      CELL_HEIGHT = 5

      def initialize(config)
        @config = config
      end

      def render(cell, row_sign: 1, slash: false)
        lines = blank_lines
        if cell.value.zero?
          render_zero(lines)
        elsif cell.orientation == :vertical
          render_vertical(lines, cell)
        else
          render_horizontal(lines, cell)
        end
        put_char(lines, 0, 9, "/") if slash && row_sign.negative?
        lines
      end

      private

      def blank_lines
        Array.new(CELL_HEIGHT) { " " * CELL_WIDTH }
      end

      def render_zero(lines)
        case @config.zero_mode
        when :digit
          put_text(lines, 1, 5, "0")
        when :circle
          put_text(lines, 1, 5, "o")
        end
      end

      def render_vertical(lines, cell)
        cell.five_rods.size.times do |index|
          put_text(lines, [index, CELL_HEIGHT - 1].min, 3, "-----")
        end

        unit_row = cell.five_rods.empty? ? 2 : [cell.five_rods.size, CELL_HEIGHT - 1].min
        unit_positions(cell.unit_rods.size).each do |column|
          put_char(lines, unit_row, column, "|")
        end
      end

      def render_horizontal(lines, cell)
        five_positions(cell.five_rods.size).each do |column|
          CELL_HEIGHT.times { |row| put_char(lines, row, column, "|") }
        end

        start_row = cell.five_rods.empty? ? 0 : 1
        cell.unit_rods.size.times do |index|
          row = [start_row + index, CELL_HEIGHT - 1].min
          put_text(lines, row, 3, "-----")
        end
      end

      def unit_positions(count)
        positions = {
          1 => [5],
          2 => [4, 6],
          3 => [3, 5, 7],
          4 => [2, 4, 6, 8],
          5 => [1, 3, 5, 7, 9]
        }
        positions.fetch([count, 5].min, [])
      end

      def five_positions(count)
        positions = {
          1 => [5],
          2 => [4, 6]
        }
        positions.fetch([count, 2].min, [])
      end

      def put_text(lines, row, column, text)
        text.chars.each_with_index do |char, offset|
          put_char(lines, row, column + offset, char)
        end
      end

      def put_char(lines, row, column, char)
        return if row.negative? || row >= CELL_HEIGHT
        return if column.negative? || column >= CELL_WIDTH

        chars = lines[row].chars
        chars[column] = char
        lines[row] = chars.join
      end
    end
  end
end
