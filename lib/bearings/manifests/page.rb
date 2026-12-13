# frozen_string_literal: true

module Bearings::Manifests
  Page = Data.define(
    :source, #: String
    :slug, #: String
    :description, #: String?
    :featured, #: bool
    :extras #: Hash[String, untyped]
  )
end
