# frozen_string_literal: true

class Bearings::Document # steep:ignore MethodDefinitionMissing
  Image = Data.define(
    :src, #: String
    :alt, #: String?
    :line #: Integer
  )
end
