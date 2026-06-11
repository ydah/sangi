module Sangi
  class REPL
    def initialize(config:, input: STDIN, output: STDOUT)
      @config = config
      @input = input
      @output = output
    end

    def start
      loop do
        @output.print "sangi> "
        line = @input.gets
        break if line.nil?

        line = line.strip
        next if line.empty?
        break if %w[:q :quit].include?(line)

        if line == ":help"
          show_help
          next
        end

        run_expression(line)
      end
      0
    end

    private

    def run_expression(source)
      expression = Parser.new(@config).parse(source)
      steps = Engine.new(@config).build_steps(expression)
      renderer = Renderer::AsciiRenderer.new(@config)
      StepViewer.new(steps: steps, renderer: renderer, input: @input, output: @output).start
    rescue Sangi::Error => e
      @output.puts e.message
    end

    def show_help
      @output.puts "式を入力すると計算を開始します。例: 128+47, 100-7, -12+7, 3--5"
      @output.puts ":help ヘルプ / :q 終了 / :quit 終了"
    end
  end
end
