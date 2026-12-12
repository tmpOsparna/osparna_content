# frozen_string_literal: true

require "erb"

module OsparnaContent
  # The body of a post is HTML. Markdown is not a website format and is never rendered.
  module Body
    module_function

    BLOCK_TAG = /<(p|div|h[1-6]|ul|ol|table|figure|blockquote|section|iframe)\b/i

    # What to put on the page. HTML passes through; a body with no tags at all (the oldest posts)
    # becomes paragraphs. Citations are linked.
    def render(body)
      html = body.to_s
      html = paragraphs(html) unless html =~ BLOCK_TAG
      Citations.link(html)
    end

    def paragraphs(text)
      text.strip.split(/\n{2,}/).map { |blk| "<p>#{ERB::Util.html_escape(blk.strip).gsub("\n", "<br>")}</p>" }.join("\n\n")
    end

    # Reasons a body must not be published, as short strings. Empty means it is fine.
    def problems(body)
      b = body.to_s
      found = []
      found << "markdown heading (## ...)" if b =~ /(\A|\n)\#{2,3} \S/
      found << "markdown bold (**...**)" if b =~ /\*\*[^*\n]+\*\*/
      found << "markdown link ([text](url))" if b =~ %r{\]\(https?://}
      found << "markdown table (| --- |)" if b =~ /\n\|[-| :]+\|\n/
      found << "literal backslash-n in text" if b.include?("\\n")
      found << "bare video link (use the embed block)" if b =~ %r{(\A|\n)\s*https?://(www\.)?(youtu\.be/|youtube\.com/watch)}
      found << "empty body" if b.strip.empty?
      found
    end
  end
end
