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

# Steep expects this reopening to define the members `Data.define` gave Bearings::Document.
# rubocop:disable-next Style/OneClassPerFile -- the record and its nested records share one constant
class Bearings::Document # steep:ignore MethodDefinitionMissing
  Heading = Data.define(
    :level, #: Integer
    :id, #: String
    :line #: Integer
  )

  Link = Data.define(
    :href, #: String
    :line #: Integer
  )

  CodeBlock = Data.define(
    :language, #: String?
    :code, #: String
    :line #: Integer
  )

  CodeSpan = Data.define(
    :code, #: String
    :line #: Integer
  )

  Image = Data.define(
    :src, #: String
    :alt, #: String?
    :line #: Integer
  )

  Diagram = Data.define(
    :code, #: String
    :line #: Integer
  )
end
