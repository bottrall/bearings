# frozen_string_literal: true

module Bearings
  Document = Data.define(
    :title, #: String
    :headings, #: Array[Bearings::Document::Heading]
    :links, #: Array[Bearings::Document::Link]
    :code_blocks, #: Array[Bearings::Document::CodeBlock]
    :code_spans, #: Array[Bearings::Document::CodeSpan]
    :images, #: Array[Bearings::Document::Image]
    :diagrams, #: Array[Bearings::Document::Diagram]
    :body #: String
  )
end
