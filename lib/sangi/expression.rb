module Sangi
  class Expression
    attr_reader :left, :operator, :right, :source

    def initialize(left:, operator:, right:, source:)
      @left = left
      @operator = operator
      @right = right
      @source = source
    end

    def effective_right
      operator == :- ? -right : right
    end

    def normalized_source
      "#{left} + #{effective_right}"
    end
  end
end
