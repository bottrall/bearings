# frozen_string_literal: true

module Bearings::Manifests
  Redirect = Data.define(
    :from, #: String
    :to, #: String
    :line #: Integer
  )
end
