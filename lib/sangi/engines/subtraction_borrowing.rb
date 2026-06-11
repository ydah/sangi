module Sangi
  module SubtractionBorrowing
    private

    def ensure_unit_available(place)
      cell = work_cell(place)
      return if cell.unit_rods.any?

      if cell.five_rods.any?
        split_five_to_units(place)
      else
        borrow_to_place(place)
        ensure_unit_available(place)
      end
    end

    def ensure_five_available(place)
      cell = work_cell(place)
      return if cell.five_rods.any?

      if cell.unit_rods.size >= 5
        normalize_units_to_five(place)
        return
      end

      borrow_to_place(place)
      normalize_units_to_five(place) if work_cell(place).unit_rods.size >= 5
      return if work_cell(place).five_rods.any?

      raise InternalError, "#{@builder.place_name(place)}でfive棒を用意できません。"
    end

    def split_five_to_units(place)
      @builder.remove_rod(
        row: :work,
        place: place,
        kind: :five,
        title: "fiveを分解",
        brief_message: "Workの#{@builder.place_name(place)}でfive棒をunit棒5本へ分解するため、five棒を1本取り除きます。",
        learn_message: "5を表す棒を、1を表す棒5本へ戻します。",
        event_type: :convert_five_to_units
      )
      5.times do
        @builder.place_rod(
          row: :work,
          place: place,
          kind: :unit,
          title: "fiveを分解",
          brief_message: "Workの#{@builder.place_name(place)}にunit棒を1本置きます。",
          learn_message: "5を表す棒の代わりに、1を表す棒を1本ずつ置きます。",
          event_type: :convert_five_to_units
        )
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
          event_type: :convert_unit_to_five
        )
      end
      @builder.place_rod(
        row: :work,
        place: place,
        kind: :five,
        title: "5本をまとめる",
        brief_message: "Workの#{@builder.place_name(place)}にfive棒を1本置きます。",
        event_type: :convert_unit_to_five
      )
    end

    def borrow_to_place(target_place)
      source_place = find_upper_nonzero_place(target_place)
      raise InternalError, "繰り下げ元の位が見つかりません。" if source_place.nil?

      source_place.downto(target_place + 1) do |place|
        decrement_one_at_place(place)
        add_ten_to_lower_place(place - 1)
      end
    end

    def find_upper_nonzero_place(target_place)
      (target_place + 1...@board.place_count).find do |place|
        work_cell(place).value.positive?
      end
    end

    def decrement_one_at_place(place)
      ensure_unit_available(place)
      @builder.remove_rod(
        row: :work,
        place: place,
        kind: :unit,
        title: "繰り下げ",
        brief_message: "Workの#{@builder.place_name(place)}から1を借りるため、unit棒を1本取り除きます。",
        learn_message: "上の位から1を借りると、1つ下の位では10として扱えます。",
        event_type: :borrow_from_upper_place
      )
    end

    def add_ten_to_lower_place(lower_place)
      2.times do
        @builder.place_rod(
          row: :work,
          place: lower_place,
          kind: :five,
          title: "繰り下げ",
          brief_message: "Workの#{@builder.place_name(lower_place)}に10を作るため、five棒を1本置きます。",
          learn_message: "上の位から借りた1は、下の位では10です。five棒2本で10を表します。",
          event_type: :borrow_from_upper_place
        )
      end
    end

    def work_cell(place)
      @board.row(:work).cells.fetch(place)
    end
  end
end
