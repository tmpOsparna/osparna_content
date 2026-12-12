# frozen_string_literal: true

require_relative "lib/osparna_content/version"

Gem::Specification.new do |s|
  s.name        = "osparna_content"
  s.version     = OsparnaContent::VERSION
  s.summary     = "One content format for DoAyni, Oluwadi and Osparna posts."
  s.description = "Shared body rules, citations, reading time, byline and base styles. " \
                  "Sites supply a theme (CSS variables); the content format never changes."
  s.authors     = ["Osparna"]
  s.license     = "Nonstandard"
  s.required_ruby_version = ">= 3.0"
  s.files       = Dir["lib/**/*", "app/**/*", "README.md"]
end
