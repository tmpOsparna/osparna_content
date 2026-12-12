# frozen_string_literal: true

require_relative "osparna_content/version"
require_relative "osparna_content/reading_time"
require_relative "osparna_content/citations"
require_relative "osparna_content/body"
require_relative "osparna_content/byline"
require_relative "osparna_content/helper"
require_relative "osparna_content/engine" if defined?(Rails)

# The posts table feeds three sites. This gem is the one place that decides how a post's
# content is read: the body is HTML, never markdown; citations, byline and reading time follow
# one rule. Colors, fonts and layout stay with each site.
module OsparnaContent
end
