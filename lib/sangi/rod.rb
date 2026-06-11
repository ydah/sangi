module Sangi
  class Rod
    attr_reader :id, :kind

    def initialize(id:, kind:)
      raise ValidationError, "invalid rod kind" unless %i[unit five].include?(kind)

      @id = id
      @kind = kind
    end

    def value
      kind == :five ? 5 : 1
    end
  end
end
