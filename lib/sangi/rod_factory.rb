module Sangi
  class RodFactory
    def initialize
      @next_id = 1
    end

    def build(kind)
      rod = Rod.new(id: @next_id, kind: kind)
      @next_id += 1
      rod
    end
  end
end
