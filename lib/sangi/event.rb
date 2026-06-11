module Sangi
  class Event
    attr_reader :type, :row, :place_index, :kind, :from, :to

    def initialize(type:, row: nil, place_index: nil, kind: nil, from: nil, to: nil)
      @type = type
      @row = row
      @place_index = place_index
      @kind = kind
      @from = from
      @to = to
    end
  end
end
