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

    # Reviewers' introductions are the first paragraphs of the body, class "reviewer-intro",
    # in italics with the reviewer's name at the end. Every site shows it right after the title and
    # before the cover image, so it is split off here, once, for all of them.
    INTRO = %r{\A\s*((?:<p\b[^>]*\bclass="[^"]*\breviewer-intro\b[^"]*"[^>]*>.*?</p>\s*)+)}mi

    # [intro_html_or_nil, rest_of_body]
    def split_intro(body)
      b = body.to_s
      m = INTRO.match(b)
      m ? [m[1].strip, m.post_match] : [nil, b]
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
