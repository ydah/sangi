module Sangi
  class Config
    VALID_MODES = %i[edu hist].freeze
    VALID_ZERO_MODES = %i[blank digit circle].freeze
    VALID_SIGN_MODES = %i[modern slash color dual].freeze
    VALID_EXPLAIN_MODES = %i[none brief learn].freeze

    attr_reader :mode, :zero_mode, :sign_mode, :explain_mode
    attr_reader :all, :export_path, :max_digits, :max_steps, :color

    def initialize(
      mode: :edu,
      zero_mode: nil,
      sign_mode: nil,
      explain_mode: :brief,
      all: false,
      export_path: nil,
      max_digits: 8,
      max_steps: 10_000,
      color: true
    )
      @mode = normalize_symbol(mode)
      @zero_mode = normalize_symbol(zero_mode) || default_zero_mode(@mode)
      @sign_mode = normalize_symbol(sign_mode) || default_sign_mode(@mode)
      @explain_mode = normalize_symbol(explain_mode)
      @all = all
      @export_path = export_path
      @max_digits = Integer(max_digits)
      @max_steps = Integer(max_steps)
      @color = color ? true : false
      validate!
    rescue ArgumentError
      raise ValidationError, "数値オプションには整数を指定してください。"
    end

    def with(**overrides)
      Config.new(
        mode: overrides.fetch(:mode, mode),
        zero_mode: overrides.fetch(:zero_mode, zero_mode),
        sign_mode: overrides.fetch(:sign_mode, sign_mode),
        explain_mode: overrides.fetch(:explain_mode, explain_mode),
        all: overrides.fetch(:all, all),
        export_path: overrides.fetch(:export_path, export_path),
        max_digits: overrides.fetch(:max_digits, max_digits),
        max_steps: overrides.fetch(:max_steps, max_steps),
        color: overrides.fetch(:color, color)
      )
    end

    private

    def normalize_symbol(value)
      return nil if value.nil?

      value.to_sym
    end

    def default_zero_mode(mode)
      mode == :hist ? :blank : :digit
    end

    def default_sign_mode(mode)
      mode == :hist ? :slash : :modern
    end

    def validate!
      raise ValidationError, "invalid mode" unless VALID_MODES.include?(mode)
      raise ValidationError, "invalid zero mode" unless VALID_ZERO_MODES.include?(zero_mode)
      raise ValidationError, "invalid sign mode" unless VALID_SIGN_MODES.include?(sign_mode)
      raise ValidationError, "invalid explain mode" unless VALID_EXPLAIN_MODES.include?(explain_mode)
      raise ValidationError, "max_digits must be positive" unless max_digits.positive?
      raise ValidationError, "max_steps must be positive" unless max_steps.positive?
    end
  end
end
