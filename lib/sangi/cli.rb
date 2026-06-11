require "optparse"

module Sangi
  class CLI
    SEPARATOR = "=" * 60

    def run(argv)
      args = argv.dup
      expression_source = extract_expression!(args)
      options, parser = parse_options(args)
      if options[:help]
        puts parser
        return 0
      end
      if options[:version]
        puts VERSION
        return 0
      end

      expression_source ||= args.shift
      raise ParseError, "式は1つだけ指定してください。" unless args.empty?

      config = build_config(options)
      return REPL.new(config: config).start if expression_source.nil?

      run_expression(expression_source, config)
      0
    rescue OptionParser::ParseError => e
      warn e.message
      1
    rescue Sangi::Error => e
      warn e.message
      warn e.full_message if ENV["SANGI_DEBUG"] == "1"
      1
    end

    private

    def extract_expression!(args)
      expression_index = args.index { |arg| expression_like?(arg) }
      return nil if expression_index.nil?

      args.delete_at(expression_index)
    end

    def expression_like?(arg)
      /\A\s*[+-]?\d+\s*[+-]\s*[+-]?\d+\s*\z/.match?(arg.to_s)
    end

    def parse_options(args)
      options = {
        mode: :edu,
        zero_mode: nil,
        sign_mode: nil,
        explain_mode: :brief,
        all: false,
        export_path: nil,
        max_digits: 8,
        max_steps: 10_000,
        color: true,
        version: false,
        help: false
      }

      parser = OptionParser.new do |opts|
        opts.banner = "Usage: sangi [EXPR] [options]"
        opts.separator ""
        opts.separator "Examples:"
        opts.separator "  sangi"
        opts.separator "  sangi \"128+47\""
        opts.separator "  sangi \"100-7\" --all"
        opts.separator "  sangi \"-12+7\" --learn"
        opts.separator "  sangi \"3--5\" --mode hist --all"
        opts.separator "  sangi \"128+47\" --export steps.txt"
        opts.separator ""
        opts.separator "Options:"

        opts.on("--mode MODE", "edu or hist") { |value| options[:mode] = value.to_sym }
        opts.on("--zero MODE", "blank, digit, circle") { |value| options[:zero_mode] = value.to_sym }
        opts.on("--sign MODE", "modern, slash, color, dual") { |value| options[:sign_mode] = value.to_sym }
        opts.on("--explain MODE", "none, brief, learn") { |value| options[:explain_mode] = value.to_sym }
        opts.on("--learn", "same as --explain learn") { options[:explain_mode] = :learn }
        opts.on("--all", "print all steps") { options[:all] = true }
        opts.on("--export PATH", "write all steps to PATH") { |value| options[:export_path] = value }
        opts.on("--max-digits N", Integer, "maximum input digits") { |value| options[:max_digits] = value }
        opts.on("--max-steps N", Integer, "maximum generated steps") { |value| options[:max_steps] = value }
        opts.on("--no-color", "disable ANSI color") { options[:color] = false }
        opts.on("--version", "print version") { options[:version] = true }
        opts.on("-h", "--help", "print help") { options[:help] = true }
      end

      parser.parse!(args)
      [options, parser]
    end

    def build_config(options)
      Config.new(
        mode: options[:mode],
        zero_mode: options[:zero_mode],
        sign_mode: options[:sign_mode],
        explain_mode: options[:explain_mode],
        all: options[:all],
        export_path: options[:export_path],
        max_digits: options[:max_digits],
        max_steps: options[:max_steps],
        color: color_output_enabled?(options)
      )
    end

    def color_output_enabled?(options)
      options[:color] && $stdout.respond_to?(:tty?) && $stdout.tty?
    end

    def run_expression(source, config)
      expression = Parser.new(config).parse(source)
      steps = Engine.new(config).build_steps(expression)
      renderer = Renderer::AsciiRenderer.new(config)

      export_steps(config, steps) if config.export_path
      print_all_steps(renderer, steps) if config.all
      return if config.all || config.export_path

      StepViewer.new(steps: steps, renderer: renderer).start
    end

    def print_all_steps(renderer, steps)
      TerminalWidthWarning.new(output: $stdout).warn_once(steps, error_output: $stderr)
      steps.each do |step|
        puts SEPARATOR
        puts "step #{step.index}/#{steps.size}"
        print renderer.render(step, total_steps: steps.size)
      end
      puts SEPARATOR
    end

    def export_steps(config, steps)
      export_config = config.with(color: false)
      export_renderer = Renderer::AsciiRenderer.new(export_config)
      Exporter::TextExporter.new(export_config, export_renderer).export(config.export_path, steps)
    end
  end
end
