# frozen_string_literal: true

require "minitest/autorun"
require_relative "../lib/osparna_content"

class OsparnaContentTest < Minitest::Test
  C = OsparnaContent

  def test_html_body_passes_through
    html = "<p>One.</p>\n\n<h2>Two</h2>\n\n<p>Three.</p>"
    assert_equal html, C::Body.render(html)
  end

  def test_plain_text_becomes_paragraphs_and_escapes
    out = C::Body.render("First line\nsecond line\n\nA & B <i>")
    assert_equal "<p>First line<br>second line</p>\n\n<p>A &amp; B &lt;i&gt;</p>", out
  end

  def test_citations_link_markers_and_number_the_last_list
    html = "<p>Claim.[1] Other.[2] Missing.[9]</p>\n<ol>\n<li>A</li>\n<li>B</li>\n</ol>"
    out = C::Body.render(html)
    assert_includes out, '<a href="#src-1">[1]</a>'
    assert_includes out, '<a href="#src-2">[2]</a>'
    assert_includes out, "[9]"
    refute_includes out, '<a href="#src-9">'
    assert_includes out, '<li id="src-1">'
    assert_includes out, '<li id="src-2">'
  end

  def test_markers_inside_links_and_the_list_are_left_alone
    html = '<p><a href="/x">see [1]</a> and [1]</p><ol><li>A [1]</li></ol>'
    out = C::Body.render(html)
    assert_equal 1, out.scan('<a href="#src-1">[1]</a>').size
    assert_includes out, '<a href="/x">see [1]</a>'
    assert_includes out, "<li id=\"src-1\">A [1]</li>"
  end

  def test_body_with_ids_is_left_as_is
    html = '<p>Claim <sup><a href="#src-1" class="cite">[1]</a></sup></p><ol><li id="src-1">A</li></ol>'
    assert_equal html, C::Body.render(html)
  end

  def test_only_the_last_list_is_the_source_list
    html = "<ol><li>question</li></ol><p>Claim.[1]</p><ol><li>Source</li></ol>"
    out = C::Body.render(html)
    assert_includes out, "<ol><li>question</li></ol>"
    assert_includes out, '<li id="src-1">Source</li>'
  end

  def test_problems_catches_markdown
    assert_empty C::Body.problems("<p>Fine.</p>\n\n<h2>Head</h2>")
    assert_includes C::Body.problems("Text\n\n## Head\n\nMore"), "markdown heading (## ...)"
    assert_includes C::Body.problems("<p>**bold**</p>"), "markdown bold (**...**)"
    assert_includes C::Body.problems("<p>[a](https://x.org)</p>"), "markdown link ([text](url))"
    assert_includes C::Body.problems("<p>a</p>\n|a|b|\n|---|---|\n|1|2|\n"), "markdown table (| --- |)"
    assert_includes C::Body.problems("<p>a</p>\\n\\n<p>b</p>"), "literal backslash-n in text"
    assert_includes C::Body.problems("Intro\n\nhttps://youtu.be/abc\n\nMore"), "bare video link (use the embed block)"
    assert_includes C::Body.problems("  "), "empty body"
  end

  def test_byline
    assert_nil C::Byline.for("The Author")
    assert_nil C::Byline.for("staff")
    assert_nil C::Byline.for(nil)
    assert_equal "Troy M. Pearsall", C::Byline.for("Troy M. Pearsall")
  end

  def test_reading_time
    body = "<p>#{(['word'] * 530).join(' ')}</p><h2>Sources</h2><p>#{(['skip'] * 5000).join(' ')}</p>"
    assert_equal 2, C::ReadingTime.minutes(body)
    assert_equal "1 min read", C::ReadingTime.label("<p>short</p>")
    assert_nil C::ReadingTime.label(nil)
  end

  def test_field_reads_hashes_and_objects
    assert_equal "x", C.field({ "author" => "x" }, :author)
    assert_equal "x", C.field({ author: "x" }, :author)
    obj = Struct.new(:author).new("y")
    assert_equal "y", C.field(obj, :author)
  end
end

class OsparnaContentIntroTest < Minitest::Test
  INTRO = '<p class="reviewer-intro"><em>Why it matters.</em> <strong>&mdash; A Reviewer</strong></p>'

  def test_split_intro_takes_the_leading_reviewer_paragraph
    intro, rest = OsparnaContent::Body.split_intro("#{INTRO}\n<p>Body.</p>")
    assert_equal INTRO, intro
    assert_equal "<p>Body.</p>", rest
  end

  def test_no_intro_leaves_the_body_alone
    intro, rest = OsparnaContent::Body.split_intro("<p>Body.</p>")
    assert_nil intro
    assert_equal "<p>Body.</p>", rest
  end

  def test_an_intro_later_in_the_body_is_not_moved
    body = "<p>First.</p>\n#{INTRO}"
    assert_nil OsparnaContent::Body.split_intro(body).first
  end

  def test_helper_splits_intro_and_body
    h = Object.new.extend(OsparnaContent::Helper)
    src = "#{INTRO}\n<p>Body.</p>"
    assert_includes h.osparna_intro(src), "A Reviewer"
    refute_includes h.osparna_body(src, intro: false), "reviewer-intro"
    assert_includes h.osparna_body(src), "reviewer-intro"
    assert_equal "", h.osparna_intro("<p>Body.</p>")
  end

  def test_two_introductions_are_both_taken
    two = INTRO + "\n" + INTRO.sub("A Reviewer", "B Reviewer")
    intro, rest = OsparnaContent::Body.split_intro(two + "\n<p>Body.</p>")
    assert_includes intro, "A Reviewer"
    assert_includes intro, "B Reviewer"
    assert_equal "<p>Body.</p>", rest
  end
end
