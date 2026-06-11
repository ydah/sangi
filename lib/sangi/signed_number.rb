module Sangi
  class SignedNumber
    attr_reader :sign, :digits

    def self.from_integer(value)
      sign = value <=> 0
      digits = value.abs.to_s.chars.reverse.map(&:to_i)
      digits = [0] if digits.empty?
      new(sign: sign, digits: digits)
    end

    def initialize(sign:, digits:)
      @digits = digits.empty? ? [0] : digits
      @sign = @digits.all?(&:zero?) ? 0 : sign
    end

    def to_i
      return 0 if sign.zero?

      sign * digits.reverse.join.to_i
    end
  end
end
