# frozen_string_literal: true

module Bearings::Documents
  CodeBlock = Data.define(
    :language, #: String?
    :code, #: String
    :line #: Integer
  )
end
