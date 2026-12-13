# frozen_string_literal: true

module Bearings::Manifests
  Group = Data.define(
    :label, #: String
    :pages, #: Array[Bearings::Manifests::Page]
    :extras #: Hash[String, untyped]
  )
end
