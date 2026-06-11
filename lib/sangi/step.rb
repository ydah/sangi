module Sangi
  class Step
    attr_reader :index, :title, :brief_message, :learn_message
    attr_reader :event, :board, :numeric_state

    def initialize(index:, title:, brief_message:, learn_message:, event:, board:, numeric_state:)
      @index = index
      @title = title
      @brief_message = brief_message
      @learn_message = learn_message
      @event = event
      @board = board
      @numeric_state = numeric_state
    end
  end
end
