module Sangi
  class SubtractionEngine
    include SubtractionBorrowing

    def initialize(config)
      @config = config
    end

    def build(minuend_abs:, subtrahend_abs:, result_sign:, expression:)
      @rod_factory = RodFactory.new
      @result_value = result_sign * (minuend_abs - subtrahend_abs)
      place_count = [
        digit_count(minuend_abs),
        digit_count(subtrahend_abs),
        digit_count(@result_value.abs),
        1
      ].max
      @board = Board.from_numbers(
        a: minuend_abs,
        b: subtrahend_abs,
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
      copy_minuend_to_work(minuend_abs)
      digit_count(subtrahend_abs).times do |place|
        subtract_digit_from_work(place, digit_of(subtrahend_abs, place))
      end
      push_finish_step
      @builder.steps
    end

    private

    def push_setup_step
      @builder.push(
        title: "準備",
        brief_message: "絶対値の大きい数をA行、小さい数をB行に置き、Work行で減算します。",
        learn_message: "異符号の加算や結果が負になる減算は、絶対値の大きい方から小さい方を引き、最後に符号を付けます。",
        event: Event.new(type: :setup)
      )
    end

    def push_finish_step
      @board.row(:work).normalize_zero_sign!
      @builder.push(
        title: "完了",
        brief_message: "計算結果は#{@result_value}です。",
        learn_message: "Work行に残った棒が差を表します。結果の符号を反映すると#{@result_value}です。",
        event: Event.new(type: :finish)
      )
    end

    def copy_minuend_to_work(value)
      digits_of(value).each_with_index do |digit, place|
        add_digit_rods_to_work(place, digit)
      end
    end

    def add_digit_rods_to_work(place, digit)
      (digit / 5).times do
        @builder.place_rod(
          row: :work,
          place: place,
          kind: :five,
          title: "被減数を写す",
          brief_message: "被減数を表すため、Workの#{@builder.place_name(place)}にfive棒を1本置きます。"
        )
      end
      (digit % 5).times do
        @builder.place_rod(
          row: :work,
          place: place,
          kind: :unit,
          title: "被減数を写す",
          brief_message: "被減数を表すため、Workの#{@builder.place_name(place)}にunit棒を1本置きます。"
        )
      end
    end

    def subtract_digit_from_work(place, digit)
      return if digit.zero?

      unit_count = digit % 5
      five_count = digit / 5

      unit_count.times do
        ensure_unit_available(place)
        @builder.remove_rod(
          row: :work,
          place: place,
          kind: :unit,
          title: "減算",
          brief_message: "Workの#{@builder.place_name(place)}からunit棒を1本取り除きます。",
          learn_message: "減数の1に対応する棒を、Work行から1本取り除きます。"
        )
      end

      five_count.times do
        ensure_five_available(place)
        @builder.remove_rod(
          row: :work,
          place: place,
          kind: :five,
          title: "減算",
          brief_message: "Workの#{@builder.place_name(place)}からfive棒を1本取り除きます。",
          learn_message: "減数の5に対応する棒を、Work行から1本取り除きます。"
        )
      end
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
  end
end
