# frozen_string_literal: true

require 'cgi/escape'
require 'kramdown'

module Bearings::Kramdown
  extend self

  # @rbs!
  #   type located = [::Kramdown::Element, Integer]
  #   type lexers = Hash[String, singleton(::Rouge::Lexer)]

  OPTIONS = { input: 'GFM', syntax_highlighter: :rouge, hard_wrap: false }.freeze #: Hash[Symbol, untyped]
  TITLE = /^# .+\n?/ #: Regexp
  ITEM_TYPES = %i[header a img codeblock codespan].freeze #: Array[Symbol]
  ALERT = /\A\[!(note|tip|important|warning|caution)\][ \t]*\z/i #: Regexp
  LANGUAGE = /\blanguage-(\S+)/ #: Regexp

  # @rbs source: String
  # @rbs lexers: lexers
  # @rbs return: Bearings::Documents::Document?
  def document(source, lexers: {})
    before, heading, after = source.partition(TITLE)
    return if heading.empty?

    parse(before + after, heading.delete_prefix('# ').chomp, before.count("\n") + 1, lexers)
  end

  # @rbs source: String
  # @rbs return: Bearings::Documents::Document
  def whole(source)
    parse(source, '', nil, {})
  end

  private

  # @rbs source: String
  # @rbs title: String
  # @rbs title_line: Integer?
  # @rbs lexers: lexers
  # @rbs return: Bearings::Documents::Document
  def parse(source, title, title_line, lexers)
    parsed = ::Kramdown::Document.new(source, OPTIONS)
    notes = footnotes(parsed.root).flat_map { |definition| located(definition) }
    # GFM gives ids only to headings in the main tree, so one in a footnote would have none.
    found = located(parsed.root) + notes.reject { |element, _| element.type == :header }
    elements = title_line ? in_source(found, title_line) : found
    Bearings::Documents::Document.new(
      title:,
      headings: headings(elements),
      links: links(elements),
      code_blocks: code_blocks(elements),
      code_spans: code_spans(elements),
      images: images(elements),
      diagrams: diagrams(elements),
      body: html(parsed, lexers)
    )
  end

  # @rbs parsed: ::Kramdown::Document
  # @rbs lexers: lexers
  # @rbs return: String
  def html(parsed, lexers)
    # GitHub renders an alert only at the top level, never nested in another block.
    root = with_children(parsed.root, parsed.root.children.map { |child| alert(child) })
    Bearings::Kramdown::Html.convert(mark_code(root), { **parsed.options, lexers: }).first
  end

  # @rbs element: ::Kramdown::Element
  # @rbs return: ::Kramdown::Element
  def alert(element)
    paragraph, *rest = element.children
    return element unless element.type == :blockquote && paragraph && paragraph.type == :p

    text, *spans = paragraph.children
    return element unless text && text.type == :text

    first_line, newline, remainder = text.value.partition("\n")
    kind = first_line[ALERT, 1]
    whole_line = newline == "\n" || spans.empty?
    return element unless kind && whole_line

    lead = [::Kramdown::Element.new(:text, remainder, nil, text.options), *spans]
    body = remainder.empty? && spans.empty? ? rest : [with_children(paragraph, lead), *rest]
    div = ::Kramdown::Element.new(
      :html_element, 'div', { 'class' => "alert alert-#{kind.downcase}" }, { category: :block, content_model: :block }
    )
    with_children(div, [title(kind.capitalize), *body])
  end

  # @rbs label: String
  # @rbs return: ::Kramdown::Element
  def title(label)
    paragraph = ::Kramdown::Element.new(:p, nil, { 'class' => 'alert-title' })
    with_children(paragraph, [::Kramdown::Element.new(:text, label)])
  end

  # @rbs element: ::Kramdown::Element
  # @rbs chain: Array[String]
  # @rbs return: ::Kramdown::Element
  def mark_code(element, chain = [])
    return mermaid(element.value) if diagram?(element)
    return code_block(element) if element.type == :codeblock
    return mark_footnote(element, chain) if element.type == :footnote

    with_children(element, element.children.map { |child| mark_code(child, chain) })
  end

  # @rbs reference: ::Kramdown::Element
  # @rbs chain: Array[String]
  # @rbs return: ::Kramdown::Element
  def mark_footnote(reference, chain)
    name = reference.options[:name]
    # kramdown reads a footnote's definition only through the first reference to it that it converts. For a
    # footnote already on this chain that is the outer reference, so the definition behind this one is never read.
    return reference if chain.include?(name)

    reference.dup.tap { |copy| copy.value = mark_code(reference.value, [*chain, name]) }
  end

  # @rbs code: String
  # @rbs return: ::Kramdown::Element
  def mermaid(code)
    pre = ::Kramdown::Element.new(
      :html_element, 'pre', { 'class' => 'mermaid' }, { category: :block, content_model: :span }
    )
    with_children(pre, [::Kramdown::Element.new(:raw, CGI.escapeHTML(code))])
  end

  # @rbs block: ::Kramdown::Element
  # @rbs return: ::Kramdown::Element
  def code_block(block)
    # The class is the one kramdown's converter reads the language from, so the two always agree.
    language = block.attr['class'].to_s[LANGUAGE, 1]
    div = ::Kramdown::Element.new(
      :html_element,
      'div',
      { 'class' => 'code-block', 'data-language' => language }.compact,
      { category: :block, content_model: :block }
    )
    with_children(div, [block])
  end

  # @rbs element: ::Kramdown::Element
  # @rbs children: Array[::Kramdown::Element]
  # @rbs return: ::Kramdown::Element
  def with_children(element, children)
    element.dup.tap { |copy| copy.children = children }
  end

  # @rbs element: ::Kramdown::Element
  # @rbs return: Array[located]
  def located(element)
    inside = element.type == :table ? table_rows(element) : element.children.flat_map { |child| located(child) }
    item?(element) ? [[element, element.options[:location]], *inside] : inside
  end

  # @rbs element: ::Kramdown::Element
  # @rbs return: bool
  def item?(element)
    ITEM_TYPES.include?(element.type) || (element.type == :html_element && Bearings::Images::TAGS.include?(element.value))
  end

  # @rbs element: ::Kramdown::Element
  # @rbs seen: Array[::Kramdown::Element]
  # @rbs return: Array[::Kramdown::Element]
  def footnotes(element, seen = [])
    element.children.reduce(seen) do |found, child|
      next footnotes(child, found) unless child.type == :footnote
      next found if found.include?(child.value)

      footnotes(child.value, [*found, child.value])
    end
  end

  # @rbs table: ::Kramdown::Element
  # @rbs return: Array[located]
  def table_rows(table)
    # a separator line comes before each section after the first
    lines = table.children.flat_map { |section| [nil, *section.children] }.drop(1)
    lines.each_with_index.flat_map do |row, offset|
      # kramdown parses each cell on its own, so cells report line 1
      row ? located(row).map { |element, _| [element, table.options[:location] + offset] } : []
    end
  end

  # @rbs elements: Array[located]
  # @rbs title_line: Integer
  # @rbs return: Array[located]
  def in_source(elements, title_line)
    elements.map { |element, line| [element, line < title_line ? line : line + 1] }
  end

  # @rbs elements: Array[located]
  # @rbs return: Array[Bearings::Documents::Heading]
  def headings(elements)
    elements.filter_map do |element, line|
      if element.type == :header
        Bearings::Documents::Heading.new(level: element.options[:level], id: element.attr['id'], line:)
      end
    end
  end

  # @rbs elements: Array[located]
  # @rbs return: Array[Bearings::Documents::Link]
  def links(elements)
    elements.filter_map do |element, line|
      Bearings::Documents::Link.new(href: element.attr['href'], line:) if element.type == :a
    end
  end

  # @rbs elements: Array[located]
  # @rbs return: Array[Bearings::Documents::CodeBlock]
  def code_blocks(elements)
    elements.filter_map do |element, line|
      next unless fence?(element) && !diagram?(element)

      Bearings::Documents::CodeBlock.new(language: element.options[:lang], code: element.value, line:)
    end
  end

  # @rbs elements: Array[located]
  # @rbs return: Array[Bearings::Documents::CodeSpan]
  def code_spans(elements)
    elements.filter_map do |element, line|
      Bearings::Documents::CodeSpan.new(code: element.value, line:) if element.type == :codespan
    end
  end

  # @rbs elements: Array[located]
  # @rbs return: Array[Bearings::Documents::Image]
  def images(elements)
    elements.flat_map do |element, line|
      case element.type
      when :img then [Bearings::Documents::Image.new(src: element.attr['src'], alt: element.attr['alt'], line:)]
      when :html_element then html_images(element, line)
      else []
      end
    end
  end

  # @rbs element: ::Kramdown::Element
  # @rbs line: Integer
  # @rbs return: Array[Bearings::Documents::Image]
  def html_images(element, line)
    # A <source> takes no alt text: the <img> in its <picture> describes it.
    alt = element.attr['alt'].to_s if element.value == 'img'
    urls = Bearings::Images::SOURCE_URLS.flat_map do |name, pattern|
      element.attr.fetch(name, '').scan(pattern) #: Array[String]
    end
    urls.map { |src| Bearings::Documents::Image.new(src:, alt:, line:) }
  end

  # @rbs elements: Array[located]
  # @rbs return: Array[Bearings::Documents::Diagram]
  def diagrams(elements)
    elements.filter_map do |element, line|
      Bearings::Documents::Diagram.new(code: element.value, line:) if diagram?(element)
    end
  end

  # @rbs element: ::Kramdown::Element
  # @rbs return: bool
  def fence?(element)
    element.type == :codeblock && element.options[:fenced] == true
  end

  # @rbs element: ::Kramdown::Element
  # @rbs return: bool
  def diagram?(element)
    fence?(element) && element.options[:lang] == 'mermaid'
  end
end
