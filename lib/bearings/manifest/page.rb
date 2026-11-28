# frozen_string_literal: true

class Bearings::Manifest # steep:ignore MethodDefinitionMissing
  Page = Data.define(
    :source, #: String
    :slug, #: String
    :description, #: String?
    :featured, #: bool
    :extras #: Hash[String, untyped]
  )
end
