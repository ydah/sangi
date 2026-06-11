module Sangi
  class Row
    attr_reader :name
    attr_accessor :sign, :cells

    def self.from_integer(name:, value:, place_count:, rod_factory:)
      sign = value <=> 0
      digits = SignedNumber.from_integer(value.abs).digits
      cells = place_count.times.map do |place|
        Cell.from_digit(
          place_index: place,
          digit: digits.fetch(place, 0),
          rod_factory: rod_factory
        )
      end
      new(name: name, sign: sign, cells: cells)
    end

    def initialize(name:, sign:, cells:)
      @name = name
      @sign = sign
      @cells = cells
      normalize_zero_sign!
    end

    def magnitude
      cells.each_with_index.sum do |cell, place_index|
        cell.value * (10**place_index)
      end
    end

    def value
      current_magnitude = magnitude
      return 0 if current_magnitude.zero?

      sign * current_magnitude
    end

    def normalize_zero_sign!
      @sign = 0 if magnitude.zero?
    end

    def clone_deep
      Row.new(
        name: name,
        sign: sign,
        cells: cells.map(&:clone_deep)
      )
    end
  end
end
