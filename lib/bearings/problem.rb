# frozen_string_literal: true

module Bearings
  Problem = Data.define(
    :check, #: String
    :level, #: :error | :warning
    :file, #: String
    :line, #: Integer
    :message, #: String
    :hint #: String?
  )
end
