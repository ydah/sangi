module Sangi
  class Engine
    def initialize(config)
      @config = config
    end

    def build_steps(expression)
      left = expression.left
      right = expression.effective_right

      steps = build_steps_for_normalized(left, right, expression)
      validate_step_count!(steps)
      steps
    end

    private

    def build_steps_for_normalized(left, right, expression)
      return copy_steps(left, right, 0, expression) if left.zero? && right.zero?
      return copy_steps(left, right, left, expression) if right.zero?
      return copy_steps(left, right, right, expression) if left.zero?

      if same_sign?(left, right)
        result_sign = left.negative? ? -1 : 1
        return AdditionEngine.new(@config).build(
          abs_a: left.abs,
          abs_b: right.abs,
          result_sign: result_sign,
          display_a: left,
          display_b: right,
          expression: expression
        )
      end

      comparison = left.abs <=> right.abs
      return copy_steps(left, right, 0, expression) if comparison.zero?

      if comparison.positive?
        SubtractionEngine.new(@config).build(
          minuend_abs: left.abs,
          subtrahend_abs: right.abs,
          result_sign: left.negative? ? -1 : 1,
          expression: expression
        )
      else
        SubtractionEngine.new(@config).build(
          minuend_abs: right.abs,
          subtrahend_abs: left.abs,
          result_sign: right.negative? ? -1 : 1,
          expression: expression
        )
      end
    end

    def same_sign?(left, right)
      (left.negative? && right.negative?) || (left.positive? && right.positive?)
    end

    def copy_steps(left, right, result, expression)
      CopyEngine.new(@config).build(
        display_a: left,
        display_b: right,
        result: result,
        expression: expression
      )
    end

    def validate_step_count!(steps)
      return if steps.size <= @config.max_steps

      raise StepLimitError,
            "ステップ数が上限を超えました。現在の上限: #{@config.max_steps}。上限を変更するには --max-steps N を指定してください。"
    end
  end
end
