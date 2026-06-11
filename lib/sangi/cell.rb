module Sangi
  class Cell
    attr_reader :place_index
    attr_accessor :unit_rods, :five_rods

    def self.from_digit(place_index:, digit:, rod_factory:)
      raise ValidationError, "digit must be between 0 and 9" unless (0..9).cover?(digit)

      five_count = digit / 5
      unit_count = digit % 5
      new(
        place_index: place_index,
        unit_rods: unit_count.times.map { rod_factory.build(:unit) },
        five_rods: five_count.times.map { rod_factory.build(:five) }
      )
    end

    def self.empty(place_index:)
      new(place_index: place_index)
    end

    def initialize(place_index:, unit_rods: [], five_rods: [])
      @place_index = place_index
      @unit_rods = unit_rods
      @five_rods = five_rods
    end

    def orientation
      place_index.even? ? :vertical : :horizontal
    end

    def value
      unit_rods.size + five_rods.size * 5
    end

    def add_rod(rod)
      case rod.kind
      when :unit then unit_rods << rod
      when :five then five_rods << rod
      else raise ValidationError, "invalid rod kind"
      end
    end

    def remove_rod(kind)
      case kind
      when :unit then unit_rods.pop
      when :five then five_rods.pop
      else raise ValidationError, "invalid rod kind"
      end
    end

    def clone_deep
      Cell.new(
        place_index: place_index,
        unit_rods: unit_rods.dup,
        five_rods: five_rods.dup
      )
    end
  end
end
