# frozen_string_literal: true

module OsparnaContent
  # A body may end with an <ol> source list. Number its items (id="src-N") and turn [N] markers in
  # the text into links to them. Markers inside links or inside the list itself are left alone.
  # No HTML parser needed, so the gem has no dependencies.
  module Citations
    module_function

    OL = %r{<ol\b[^>]*>.*?</ol>}mi

    def link(html)
      html = html.to_s
      return html if html.strip.empty? || html.include?('id="src-')
      list = html.scan(OL).last
      return html unless list
      count = list.scan(/<li\b/i).size
      return html if count.zero?

      n = 0
      numbered = list.gsub(/<li\b([^>]*)>/i) do
        attrs = Regexp.last_match(1)
        n += 1
        attrs =~ /\bid=/i ? "<li#{attrs}>" : %(<li id="src-#{n}"#{attrs}>)
      end
      head, tail = html.rpartition(list).then { |before, _, after| [before, after] }
      head = link_markers(head, count)
      tail = link_markers(tail, count)
      head + numbered + tail
    end

    def link_markers(html, count)
      depth_a = 0
      html.split(/(<[^>]+>)/).map do |tok|
        if tok.start_with?("<")
          depth_a += 1 if tok =~ /\A<a\b/i
          depth_a -= 1 if tok =~ %r{\A</a>}i && depth_a.positive?
          tok
        elsif depth_a.positive?
          tok
        else
          tok.gsub(/\[(\d+)\]/) do
            k = Regexp.last_match(1).to_i
            k.between?(1, count) ? %(<a href="#src-#{k}">[#{k}]</a>) : "[#{k}]"
          end
        end
      end.join
    end
  end
end
