# frozen_string_literal: true

class Bearings::Manifest # steep:ignore MethodDefinitionMissing
  Redirect = Data.define(
    :from, #: String
    :to, #: String
    :line #: Integer
  )
end
