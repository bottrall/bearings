# frozen_string_literal: true

module Bearings
  OutputFile = Data.define(
    :path, #: String
    :content #: String | Pathname
  )
end
