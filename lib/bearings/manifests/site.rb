# frozen_string_literal: true

module Bearings::Manifests
  Site = Data.define(
    :name, #: String
    :summary, #: String?
    :url, #: String?
    :repo, #: String?
    :version, #: String?
    :namespaces #: Array[String]
  )
end
