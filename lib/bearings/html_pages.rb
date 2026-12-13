# frozen_string_literal: true

require 'cgi/escape'
require 'erb'
require 'pathname'

module Bearings::HtmlPages
  extend self

  # @rbs!
  #   type toc_entry = { id: String, title: String }
  #   type drawing = String | Bearings::HtmlPages::DiagramFailure

  GUIDE_LINK = /(?<path>[^":]+\.md)(?<fragment>#[^"]*)?/ #: Regexp
  GUIDE_HREF = /href="#{GUIDE_LINK}"/ #: Regexp
  WHOLE_GUIDE_LINK = /\A#{GUIDE_LINK}\z/ #: Regexp
  H2 = %r{<h2 id="([^"]+)"[^>]*>(.*?)</h2>}m #: Regexp
  DIAGRAM = %r{<pre class="mermaid">(.*?)</pre>}m #: Regexp

  # @rbs site: Bearings::Site
  # @rbs layout: String
  # @rbs landing: String
  # @rbs not_found: String?
  # @rbs partials: Hash[String, String]
  # @rbs assets: Hash[String, Pathname]
  # @rbs images: Hash[String, String]
  # @rbs diagram_renderer: Bearings::_DiagramRenderer?
  # @rbs return: [Array[Bearings::OutputFile], Array[Bearings::Problem]]
  def call(site, layout:, landing:, not_found:, partials:, assets:, images:, diagram_renderer: nil)
    by_source = site.pages.to_h { |page| [page.source_path, page] }
    by_slug = site.pages.to_h { |page| [page.slug, page] }
    template = compile(layout)
    compiled = partials.transform_values { |partial| compile(partial) }
    drawn = draw(site.pages, diagram_renderer)
    not_found_page = not_found ? [site_file(site, not_found, '404.html', compiled)] : [] #: Array[Bearings::OutputFile]
    files = [
      site_file(site, landing, 'index.html', compiled),
      *not_found_page,
      *site.pages.map do |page|
        html = render(template, page_values(page, site, by_source, by_slug, images, drawn), compiled)
        Bearings::OutputFile.new(path: path(page), content: html)
      end,
      *assets.map { |path, source| Bearings::OutputFile.new(path:, content: source) }
    ]
    [files, site.pages.flat_map { |page| unknown_links(page, by_source) + undrawn(page, drawn) }]
  end

  # @rbs page: Bearings::Site::Page
  # @rbs return: String
  def path(page)
    "#{page.url.delete_prefix('/')}index.html"
  end

  private

  # @rbs pages: Array[Bearings::Site::Page]
  # @rbs renderer: Bearings::_DiagramRenderer?
  # @rbs return: Hash[String, drawing]
  def draw(pages, renderer)
    return {} unless renderer

    pages.flat_map { |page| page.document.diagrams.map(&:code) }.uniq.to_h { |code| [code, renderer.render(code)] }
  end

  # @rbs site: Bearings::Site
  # @rbs return: Hash[Symbol, untyped]
  def shared(site)
    {
      groups: site.groups,
      pages: site.pages,
      version: site.version,
      site: site.details,
      search_index_url: Bearings::SearchIndex::URL
    }
  end

  # @rbs site: Bearings::Site
  # @rbs template: String
  # @rbs path: String
  # @rbs partials: Hash[String, ERB]
  # @rbs return: Bearings::OutputFile
  def site_file(site, template, path, partials)
    Bearings::OutputFile.new(path:, content: render(compile(template), shared(site), partials))
  end

  # @rbs page: Bearings::Site::Page
  # @rbs site: Bearings::Site
  # @rbs by_source: Hash[String, Bearings::Site::Page]
  # @rbs by_slug: Hash[String, Bearings::Site::Page]
  # @rbs images: Hash[String, String]
  # @rbs drawn: Hash[String, drawing]
  # @rbs return: Hash[Symbol, untyped]
  def page_values(page, site, by_source, by_slug, images, drawn)
    body = with_drawings(Bearings::Images.html(rewrite_links(page, by_source), page.source_path, images), drawn)
    {
      **shared(site),
      page:,
      body:,
      toc: toc(body),
      prev_page: neighbour(page.previous_slug, by_slug),
      next_page: neighbour(page.next_slug, by_slug)
    }
  end

  # @rbs template: String
  # @rbs return: ERB
  def compile(template)
    ERB.new(template, trim_mode: '-')
  end

  # @rbs template: ERB
  # @rbs values: Hash[Symbol, untyped]
  # @rbs partials: Hash[String, ERB]
  # @rbs return: String
  def render(template, values, partials)
    partial = lambda do |name, **given|
      # @type var given: Hash[Symbol, untyped]
      render(partials.fetch("_#{name}.html.erb"), values.merge(given), partials)
    end #: ^(String, **untyped) -> String
    template.result_with_hash(**values, render: partial)
  end

  # @rbs page: Bearings::Site::Page
  # @rbs by_source: Hash[String, Bearings::Site::Page]
  # @rbs return: String
  def rewrite_links(page, by_source)
    page.document.body.gsub(GUIDE_HREF) do |href|
      match = Regexp.last_match #: MatchData
      path = match['path'] #: String
      target = by_source.fetch(resolve(page.source_path, path), nil)
      target ? %(href="#{target.url}#{match['fragment']}") : href
    end
  end

  # @rbs body: String
  # @rbs drawn: Hash[String, drawing]
  # @rbs return: String
  def with_drawings(body, drawn)
    body.gsub(DIAGRAM) do |pre|
      source = Regexp.last_match(1) #: String
      drawing = drawn[CGI.unescapeHTML(source)]
      drawing.is_a?(String) ? drawing : pre
    end
  end

  # @rbs body: String
  # @rbs return: Array[toc_entry]
  def toc(body)
    headings = body.scan(H2) #: Array[[String, String]]
    headings.map { |id, title| { id:, title: title.gsub(Bearings::SearchIndex::TAG, '') } }
  end

  # @rbs slug: String?
  # @rbs by_slug: Hash[String, Bearings::Site::Page]
  # @rbs return: Bearings::Site::Page?
  def neighbour(slug, by_slug)
    by_slug[slug] if slug
  end

  # @rbs page: Bearings::Site::Page
  # @rbs by_source: Hash[String, Bearings::Site::Page]
  # @rbs return: Array[Bearings::Problem]
  def unknown_links(page, by_source)
    page.document.links.filter_map do |link|
      path = link.href[WHOLE_GUIDE_LINK, 'path']
      next unless path && !by_source.key?(resolve(page.source_path, path))

      Bearings::Problem.new(
        check: 'link',
        level: :error,
        file: page.source_path,
        line: link.line,
        message: "links to `#{link.href}`, which is not a page",
        hint: 'point the link at a guide the manifest lists, or add that guide to the manifest'
      )
    end
  end

  # @rbs page: Bearings::Site::Page
  # @rbs drawn: Hash[String, drawing]
  # @rbs return: Array[Bearings::Problem]
  def undrawn(page, drawn)
    page.document.diagrams.filter_map do |diagram|
      failure = drawn[diagram.code]
      next unless failure.is_a?(Bearings::HtmlPages::DiagramFailure)

      Bearings::Problem.new(
        check: 'diagram',
        level: :error,
        file: page.source_path,
        line: diagram.line,
        message: "has a diagram the renderer could not draw: #{failure.reason}",
        hint: 'fix the Mermaid source, or remove the diagram'
      )
    end
  end

  # @rbs source: String
  # @rbs path: String
  # @rbs return: String
  def resolve(source, path)
    Pathname(source).dirname.join(path).cleanpath.to_s
  end
end
