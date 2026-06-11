module Sangi
  class Error < StandardError; end
  class ParseError < Error; end
  class ValidationError < Error; end
  class StepLimitError < Error; end
  class ExportError < Error; end
  class InternalError < Error; end
end
