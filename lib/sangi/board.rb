module Sangi
  class Board
    attr_accessor :rows, :highlight

    def self.from_numbers(a:, b:, work:, place_count:, rod_factory:)
      new(
        rows: {
          a: Row.from_integer(name: :a, value: a, place_count: place_count, rod_factory: rod_factory),
          b: Row.from_integer(name: :b, value: b, place_count: place_count, rod_factory: rod_factory),
          work: Row.from_integer(name: :work, value: work, place_count: place_count, rod_factory: rod_factory)
        }
      )
    end

    def initialize(rows:, highlight: nil)
      @rows = rows
      @highlight = highlight
    end

    def row(name)
      rows.fetch(name)
    end

    def place_count
      rows.values.map { |row| row.cells.size }.max || 0
    end

    def clone_deep
      Board.new(
        rows: rows.transform_values(&:clone_deep),
        highlight: highlight&.dup
      )
    end
  end
end
