require "io/console"

module Sangi
  class TerminalWidthWarning
    def initialize(output:)
      @output = output
    end

    def message(steps)
      width = terminal_width
      return nil if width.nil? || steps.empty?

      required = required_width(steps)
      return nil if required <= width

      "warning: terminal width is #{width}, but this board needs about #{required} columns; output may wrap."
    end

    def warn_once(steps, error_output:)
      warning = message(steps)
      error_output.puts warning if warning
    end

    private

    def terminal_width
      return nil unless @output.respond_to?(:tty?) && @output.tty?

      width_from_output || width_from_console
    end

    def width_from_output
      return nil unless @output.respond_to?(:winsize)

      @output.winsize[1]
    rescue SystemCallError
      nil
    end

    def width_from_console
      console = IO.console
      return nil unless console

      console.winsize[1]
    rescue SystemCallError
      nil
    end

    def required_width(steps)
      max_places = steps.map { |step| step.board.place_count }.max || 0
      Renderer::AsciiRenderer::LABEL_WIDTH +
        (Renderer::CellRenderer::CELL_WIDTH + 1) * max_places +
        1
    end
  end
end
