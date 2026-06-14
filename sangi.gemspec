require_relative "lib/sangi/version"

Gem::Specification.new do |spec|
  spec.name = "sangi"
  spec.version = Sangi::VERSION
  spec.authors = ["Yudai Takada"]
  spec.email = ["t.yudai92@gmail.com"]
  spec.summary = "ASCII sangi calculator"
  spec.description = "A terminal calculator that visualizes rod numeral calculation step by step."
  spec.homepage = "https://github.com/ydah/sangi"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.1.0"
  spec.metadata = {
    "allowed_push_host" => "https://rubygems.org",
    "homepage_uri" => spec.homepage,
    "source_code_uri" => "#{spec.homepage}/tree/main",
    "changelog_uri" => "#{spec.homepage}/releases"
  }

  spec.files = Dir[
    "lib/**/*.rb",
    "exe/*",
    "README.md",
    "LICENSE",
    "sangi.gemspec"
  ]

  spec.bindir = "exe"
  spec.executables = ["sangi"]
  spec.require_paths = ["lib"]
end
