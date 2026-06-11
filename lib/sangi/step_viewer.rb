require "io/console"
require "io/wait"

module Sangi
  class StepViewer
    AUTOPLAY_INTERVAL = 0.35

    def initialize(steps:, renderer:, input: STDIN, output: STDOUT, clear_screen: true)
      @steps = steps
      @renderer = renderer
      @input = input
      @output = output
      @clear_screen = clear_screen
      @current_index = 0
      @width_warning = TerminalWidthWarning.new(output: output)
    end

    def start
      return if @steps.empty?

      @exit_requested = false
      loop do
        render_current
        handle_key(read_key)
        break if @exit_requested
      end
    end

    private

    def render_current
      clear
      warning = @width_warning.message(@steps)
      @output.puts warning if warning
      @output.print @renderer.render(@steps[@current_index], total_steps: @steps.size)
    end

    def next_step
      @current_index = [@current_index + 1, @steps.size - 1].min
    end

    def previous_step
      @current_index = [@current_index - 1, 0].max
    end

    def handle_key(key)
      case key
      when "n", "\r", "\n"
        next_step
      when "p"
        previous_step
      when "r"
        @current_index = 0
      when "e"
        @current_index = @steps.size - 1
      when "a"
        autoplay
      when "?"
        show_key_help
      when "q", "\u0003"
        @exit_requested = true
      end
    end

    def autoplay
      loop do
        key = read_key_with_timeout(AUTOPLAY_INTERVAL)
        break if handle_autoplay_key(key)
        break if @current_index >= @steps.size - 1

        @current_index += 1
        render_current
      end
    end

    def handle_autoplay_key(key)
      case key
      when nil
        false
      when "a"
        true
      when "q", "\u0003"
        @exit_requested = true
        true
      else
        handle_key(key)
        true
      end
    end

    def show_key_help
      @output.puts
      @output.puts "n/Enter: next, p: previous, r: reset, e: end, a: auto, q: quit"
      @output.puts "press any key to continue"
      read_key
    end

    def read_key
      return @input.getch if @input.is_a?(IO) && @input.respond_to?(:getch)

      @input.gets&.chars&.first || "q"
    end

    def read_key_with_timeout(timeout)
      return read_key if buffered_input_available?
      return nil unless @input.is_a?(IO) && @input.respond_to?(:wait_readable)
      return nil unless @input.wait_readable(timeout)

      read_key
    end

    def buffered_input_available?
      @input.respond_to?(:pos) &&
        @input.respond_to?(:string) &&
        @input.pos < @input.string.length
    end

    def clear
      return unless @clear_screen

      @output.print "\e[2J\e[H"
    end
  end
end
