# frozen_string_literal: true

module OsparnaContent
  # Pieces signed with a person's name show "By <name>". Impersonal pieces ("The Author",
  # "The Editor", "Staff", blank) stay unsigned. (Troy, 2026-10-17.)
  module Byline
    IMPERSONAL = ["the author", "the editor", "staff", ""].freeze

    module_function

    def for(author)
      name = author.to_s.strip
      IMPERSONAL.include?(name.downcase) ? nil : name
    end
  end
end
