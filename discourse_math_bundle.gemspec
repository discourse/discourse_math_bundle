# frozen_string_literal: true

lib = File.expand_path("lib", __dir__)
$LOAD_PATH.unshift(lib) unless $LOAD_PATH.include?(lib)

require "discourse_math_bundle/version"

Gem::Specification.new do |spec|
  spec.name = "discourse_math_bundle"
  spec.version = DiscourseMathBundle::VERSION
  spec.authors = ["Discourse"]
  spec.email = ["team@discourse.org"]

  spec.summary = "Bundle of MathJax and KaTeX libraries for Discourse"
  spec.description = "Provides MathJax #{DiscourseMathBundle::MATHJAX_VERSION} and KaTeX #{DiscourseMathBundle::KATEX_VERSION} assets for the discourse-math plugin"
  spec.homepage = "https://github.com/discourse/discourse_math_bundle"
  spec.license = "MIT"

  spec.required_ruby_version = ">= 3.2.0"

  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = spec.homepage
  spec.metadata["changelog_uri"] = "#{spec.homepage}/blob/main/CHANGELOG.md"

  # Include lib files
  spec.files = Dir["lib/**/*.rb"]

  # Include vendored assets explicitly to keep the gem payload intentional.
  spec.files += Dir["vendor/assets/mathjax/**/*.{js,mjs,mts,json,woff2}"]
  spec.files += Dir["vendor/assets/katex/**/*.{js,css,woff,woff2}"]

  spec.require_paths = ["lib"]

  spec.add_development_dependency "rake", "~> 13.0"
end
