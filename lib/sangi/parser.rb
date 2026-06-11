module Sangi
  class Parser
    PATTERN = /\A\s*([+-]?\d+)\s*([+-])\s*([+-]?\d+)\s*\z/

    def initialize(config)
      @config = config
    end

    def parse(source)
      match = PATTERN.match(source.to_s)
      raise ParseError, parse_error_message unless match

      operator_text = match[2]
      right_text = match[3]
      raise ParseError, parse_error_message if operator_text == "+" && right_text.start_with?("+")

      left = normalize_zero(match[1].to_i)
      operator = operator_text.to_sym
      right = normalize_zero(right_text.to_i)

      validate_digits!(left)
      validate_digits!(right)

      Expression.new(
        left: left,
        operator: operator,
        right: right,
        source: source.to_s
      )
    end

    private

    def normalize_zero(value)
      value.zero? ? 0 : value
    end

    def validate_digits!(value)
      return if value.abs.to_s.length <= @config.max_digits

      raise ValidationError,
            "桁数が上限を超えています。現在の上限: #{@config.max_digits}桁。上限を変更するには --max-digits N を指定してください。"
    end

    def parse_error_message
      "入力式を解釈できません。例: 123+45, 100-7, -12+7, 3--5"
    end
  end
end
