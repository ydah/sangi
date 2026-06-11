Gem::Specification.new do |spec|
  spec.name = "sangi"
  spec.version = "0.1.0"
  spec.authors = ["Yudai Takada"]
  spec.email = ["t.yudai92@gmail.com"]
  spec.summary = "ASCII sangi calculator"
  spec.description = "A terminal calculator that visualizes rod numeral calculation step by step."
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.1.0"

  spec.files = Dir[
    "lib/**/*.rb",
    "exe/*",
    "README.md",
    "LICENSE"
  ]

  spec.bindir = "exe"
  spec.executables = ["sangi"]
  spec.require_paths = ["lib"]
end
