# frozen_string_literal: true

class Bearings::Manifest # steep:ignore MethodDefinitionMissing
  Group = Data.define(
    :label, #: String
    :pages, #: Array[Bearings::Manifest::Page]
    :extras #: Hash[String, untyped]
  )
end
