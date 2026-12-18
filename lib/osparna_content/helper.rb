# frozen_string_literal: true

module OsparnaContent
  # View helpers every site gets. Same names, same output, on every site.
  module Helper
    # intro: false leaves the reviewer's introduction out, for pages that show it above the cover
    # with osparna_intro.
    def osparna_body(post_or_html, intro: true)
      source = post_or_html.is_a?(String) ? post_or_html : OsparnaContent.field(post_or_html, :body)
      source = OsparnaContent::Body.split_intro(source).last unless intro
      html = OsparnaContent::Body.render(source)
      html.respond_to?(:html_safe) ? html.html_safe : html
    end

    # The reviewer's introduction (italic, reviewer's name at the end), or "" when the post has none.
    # Put it after the title and before the cover image, on every site.
    def osparna_intro(post_or_html)
      source = post_or_html.is_a?(String) ? post_or_html : OsparnaContent.field(post_or_html, :body)
      intro = OsparnaContent::Body.split_intro(source).first
      return "" unless intro
      html = OsparnaContent::Citations.link(intro)
      html.respond_to?(:html_safe) ? html.html_safe : html
    end

    def osparna_byline(post)
      OsparnaContent::Byline.for(OsparnaContent.field(post, :author))
    end

    def osparna_reading_time(post)
      OsparnaContent::ReadingTime.label(OsparnaContent.field(post, :body))
    end
  end

  # Read a field from an ActiveRecord-style object or a hash with string or symbol keys.
  def self.field(post, name)
    if post.respond_to?(:has_attribute?)
      post.has_attribute?(name) ? post.public_send(name) : nil
    elsif post.respond_to?(name)
      post.public_send(name)
    elsif post.respond_to?(:[])
      post[name.to_s] || post[name.to_sym]
    end
  end
end
