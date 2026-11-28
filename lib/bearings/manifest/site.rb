# frozen_string_literal: true

class Bearings::Manifest # steep:ignore MethodDefinitionMissing
  Site = Data.define(
    :name, #: String
    :summary, #: String?
    :url, #: String?
    :repo, #: String?
    :version, #: String?
    :namespaces #: Array[String]
  )
end
