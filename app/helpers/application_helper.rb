module ApplicationHelper
  def markdown(content)
    renderer = Redcarpet::Render::HTML.new(
      filter_html: true,
      safe_links_only: true,
      hard_wrap: true
    )

    parser = Redcarpet::Markdown.new(renderer)

    sanitize(parser.render(content.to_s))
  end
end
