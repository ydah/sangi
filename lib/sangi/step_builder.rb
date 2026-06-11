module Sangi
  class StepBuilder
    attr_reader :config, :expression, :board, :result_value, :rod_factory, :steps

    def initialize(config:, expression:, board:, result_value:, rod_factory:)
      @config = config
      @expression = expression
      @board = board
      @result_value = result_value
      @rod_factory = rod_factory
      @steps = []
    end

    def push(title:, brief_message:, event:, learn_message: nil)
      steps << Step.new(
        index: steps.size + 1,
        title: title,
        brief_message: brief_message,
        learn_message: learn_message || brief_message,
        event: event,
        board: board.clone_deep,
        numeric_state: numeric_state
      )
    end

    def place_rod(row:, place:, kind:, title: "棒を置く", brief_message: nil, learn_message: nil, event_type: :place_rod)
      cell = work_cell(row, place)
      cell.add_rod(rod_factory.build(kind))
      board.highlight = { row: row, place_index: place }
      push(
        title: title,
        brief_message: brief_message || "#{row_label(row)}の#{place_name(place)}に#{rod_name(kind)}棒を1本置きます。",
        learn_message: learn_message || "#{place_name(place)}に#{rod_value_name(kind)}を表す棒を1本追加します。",
        event: Event.new(type: event_type, row: row, place_index: place, kind: kind)
      )
    end

    def remove_rod(row:, place:, kind:, title: "棒を取り除く", brief_message: nil, learn_message: nil, event_type: :remove_rod)
      cell = work_cell(row, place)
      removed = cell.remove_rod(kind)
      raise InternalError, "#{row_label(row)}の#{place_name(place)}に#{rod_name(kind)}棒がありません。" if removed.nil?

      board.highlight = { row: row, place_index: place }
      push(
        title: title,
        brief_message: brief_message || "#{row_label(row)}の#{place_name(place)}から#{rod_name(kind)}棒を1本取り除きます。",
        learn_message: learn_message || "#{place_name(place)}から#{rod_value_name(kind)}を表す棒を1本取り除きます。",
        event: Event.new(type: event_type, row: row, place_index: place, kind: kind)
      )
    end

    def row_label(row)
      row == :work ? "Work" : row.to_s.upcase
    end

    def rod_name(kind)
      kind == :five ? "five" : "unit"
    end

    def rod_value_name(kind)
      kind == :five ? "5" : "1"
    end

    def place_name(place)
      names = %w[一の位 十の位 百の位 千の位 万の位 十万の位 百万の位 千万の位 一億の位 十億の位]
      names.fetch(place, "10^#{place}の位")
    end

    private

    def work_cell(row, place)
      board.row(row).cells.fetch(place)
    end

    def numeric_state
      {
        source: expression.source,
        normalized: expression.normalized_source,
        result_value: result_value,
        left: expression.left,
        right: expression.right,
        effective_right: expression.effective_right,
        work_value: board.row(:work).value
      }
    end
  end
end
