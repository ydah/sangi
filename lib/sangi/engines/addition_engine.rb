module Sangi
  class AdditionEngine
    def initialize(config)
      @config = config
    end

    def build(abs_a:, abs_b:, result_sign:, display_a:, display_b:, expression:)
      @rod_factory = RodFactory.new
      @result_value = result_sign * (abs_a + abs_b)
      place_count = [
        digit_count(abs_a),
        digit_count(abs_b),
        digit_count(@result_value.abs),
        1
      ].max
      @board = Board.from_numbers(
        a: display_a,
        b: display_b,
        work: 0,
        place_count: place_count,
        rod_factory: @rod_factory
      )
      @board.row(:work).sign = result_sign
      @builder = StepBuilder.new(
        config: @config,
        expression: expression,
        board: @board,
        result_value: @result_value,
        rod_factory: @rod_factory
      )

      push_setup_step
      max_operand_places(abs_a, abs_b).times do |place|
        add_digit_to_work(source: :a, place: place, digit: digit_of(abs_a, place))
        add_digit_to_work(source: :b, place: place, digit: digit_of(abs_b, place))
      end
      normalize_all_places
      push_finish_step
      @builder.steps
    end

    private

    def push_setup_step
      @builder.push(
        title: "準備",
        brief_message: "A行とB行を表示し、Work行を空にします。",
        learn_message: "A行とB行は参照用に残し、棒をWork行へ1本ずつ置いて合計を作ります。",
        event: Event.new(type: :setup)
      )
    end

    def push_finish_step
      @board.row(:work).normalize_zero_sign!
      @builder.push(
        title: "完了",
        brief_message: "計算結果は#{@result_value}です。",
        learn_message: "Work行の棒を正規化したので、各位が読みやすい算木風表示になりました。結果は#{@result_value}です。",
        event: Event.new(type: :finish)
      )
    end

    def add_digit_to_work(source:, place:, digit:)
      return if digit.zero?

      source_label = source == :a ? "A" : "B"
      (digit / 5).times do
        @builder.place_rod(
          row: :work,
          place: place,
          kind: :five,
          title: "#{source_label}を加える",
          brief_message: "#{source_label}行を参照し、Workの#{@builder.place_name(place)}にfive棒を1本置きます。",
          learn_message: "#{source_label}行の#{@builder.place_name(place)}にある5を表す棒を、Work行へ1本追加します。"
        )
        normalize_from_place(place)
      end

      (digit % 5).times do
        @builder.place_rod(
          row: :work,
          place: place,
          kind: :unit,
          title: "#{source_label}を加える",
          brief_message: "#{source_label}行を参照し、Workの#{@builder.place_name(place)}にunit棒を1本置きます。",
          learn_message: "#{source_label}行の#{@builder.place_name(place)}にある1を表す棒を、Work行へ1本追加します。"
        )
        normalize_from_place(place)
      end
    end

    def normalize_all_places
      @board.place_count.times { |place| normalize_from_place(place) }
    end

    def normalize_from_place(start_place)
      current = start_place
      while current < @board.place_count
        changed = false
        cell = work_cell(current)

        while cell.unit_rods.size >= 5
          normalize_units_to_five(current)
          changed = true
        end

        while cell.five_rods.size >= 2
          carry_five_pair(current)
          changed = true
        end

        break unless changed

        current += 1
      end
    end

    def normalize_units_to_five(place)
      5.times do
        @builder.remove_rod(
          row: :work,
          place: place,
          kind: :unit,
          title: "5本をまとめる",
          brief_message: "Workの#{@builder.place_name(place)}でunit棒5本をfive棒1本にまとめるため、unit棒を1本取り除きます。",
          learn_message: "同じ位の1の棒が5本になったので、5を表す棒へ変換します。",
          event_type: :convert_unit_to_five
        )
      end
      @builder.place_rod(
        row: :work,
        place: place,
        kind: :five,
        title: "5本をまとめる",
        brief_message: "Workの#{@builder.place_name(place)}にfive棒を1本置きます。",
        learn_message: "unit棒5本を取り除いた代わりに、同じ位へ5を表す棒を1本置きます。",
        event_type: :convert_unit_to_five
      )
    end

    def carry_five_pair(place)
      2.times do
        @builder.remove_rod(
          row: :work,
          place: place,
          kind: :five,
          title: "繰り上げ",
          brief_message: "Workの#{@builder.place_name(place)}でfive棒2本を次の位へ繰り上げるため、five棒を1本取り除きます。",
          learn_message: "同じ位の5の棒が2本で10になるため、次の位の1本へ置き換えます。",
          event_type: :carry_to_next_place
        )
      end
      @builder.place_rod(
        row: :work,
        place: place + 1,
        kind: :unit,
        title: "繰り上げ",
        brief_message: "Workの#{@builder.place_name(place + 1)}にunit棒を1本置きます。",
        learn_message: "下の位の10は、1つ上の位では1として表します。",
        event_type: :carry_to_next_place
      )
    end

    def work_cell(place)
      @board.row(:work).cells.fetch(place)
    end

    def digit_of(value, place)
      digits_of(value).fetch(place, 0)
    end

    def digits_of(value)
      SignedNumber.from_integer(value).digits
    end

    def digit_count(value)
      value.to_s.length
    end

    def max_operand_places(abs_a, abs_b)
      [digit_count(abs_a), digit_count(abs_b)].max
    end
  end
end
