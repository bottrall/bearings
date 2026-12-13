# frozen_string_literal: true

module Bearings::Documents
  Image = Data.define(
    :src, #: String
    :alt, #: String?
    :line #: Integer
  )
end
