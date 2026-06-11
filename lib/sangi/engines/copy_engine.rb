module Sangi
  class CopyEngine
    def initialize(config)
      @config = config
    end

    def build(display_a:, display_b:, result:, expression:)
      rod_factory = RodFactory.new
      place_count = [
        digit_count(display_a.abs),
        digit_count(display_b.abs),
        digit_count(result.abs),
        1
      ].max
      board = Board.from_numbers(
        a: display_a,
        b: display_b,
        work: 0,
        place_count: place_count,
        rod_factory: rod_factory
      )
      board.row(:work).sign = result <=> 0
      builder = StepBuilder.new(
        config: @config,
        expression: expression,
        board: board,
        result_value: result,
        rod_factory: rod_factory
      )

      builder.push(
        title: "準備",
        brief_message: "A行とB行を表示し、Work行を空にします。",
        learn_message: "0を含む計算なので、必要な棒だけをWork行へ写して結果を確認します。",
        event: Event.new(type: :setup)
      )
      copy_result_to_work(builder, result.abs)
      board.row(:work).normalize_zero_sign!
      builder.push(
        title: "完了",
        brief_message: "計算結果は#{result}です。",
        learn_message: "Work行の棒が表す値が計算結果です。結果は#{result}です。",
        event: Event.new(type: :finish)
      )
      builder.steps
    end

    private

    def copy_result_to_work(builder, value)
      digits_of(value).each_with_index do |digit, place|
        add_digit_rods(builder, place, digit)
      end
    end

    def add_digit_rods(builder, place, digit)
      (digit / 5).times do
        builder.place_rod(
          row: :work,
          place: place,
          kind: :five,
          title: "結果を写す",
          brief_message: "結果を表すため、Workの#{builder.place_name(place)}にfive棒を1本置きます。"
        )
      end
      (digit % 5).times do
        builder.place_rod(
          row: :work,
          place: place,
          kind: :unit,
          title: "結果を写す",
          brief_message: "結果を表すため、Workの#{builder.place_name(place)}にunit棒を1本置きます。"
        )
      end
    end

    def digits_of(value)
      SignedNumber.from_integer(value).digits
    end

    def digit_count(value)
      value.to_s.length
    end
  end
end
