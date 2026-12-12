# frozen_string_literal: true

module OsparnaContent
  # Medium's way: 265 words a minute plus a few seconds per image (12s for the first, one less for
  # each after, never under 3s), rounded up to whole minutes, minimum 1. Anything under an
  # <h2>Sources</h2> heading is left out because readers skim it.
  module ReadingTime
    module_function

    def minutes(body)
      main = body.to_s.split(%r{<h2[^>]*>\s*Sources\s*</h2>}i).first.to_s
      images = main.scan(/<img\b/i).size
      words = main.gsub(/<[^>]+>/, " ").gsub(/&[a-z#0-9]+;/i, " ").scan(/\S+/).size
      secs = words * 60.0 / 265
      images.times { |i| secs += [12 - i, 3].max }
      [(secs / 60.0).ceil, 1].max
    end

    # "10 min read", or nil when the body was not loaded (so a list never shows a wrong "1 min read").
    def label(body)
      return nil if body.nil? || body.to_s.strip.empty?
      "#{minutes(body)} min read"
    end
  end
end
