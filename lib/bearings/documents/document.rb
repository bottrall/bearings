# frozen_string_literal: true

module Bearings::Documents
  Document = Data.define(
    :title, #: String
    :headings, #: Array[Bearings::Documents::Heading]
    :links, #: Array[Bearings::Documents::Link]
    :code_blocks, #: Array[Bearings::Documents::CodeBlock]
    :code_spans, #: Array[Bearings::Documents::CodeSpan]
    :images, #: Array[Bearings::Documents::Image]
    :diagrams, #: Array[Bearings::Documents::Diagram]
    :body #: String
  )
end
