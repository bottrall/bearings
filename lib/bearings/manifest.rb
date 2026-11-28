# frozen_string_literal: true

module Bearings
  Manifest = Data.define(
    :site, #: Bearings::Manifest::Site
    :groups, #: Array[Bearings::Manifest::Group]
    :watch, #: Array[String]
    :redirects, #: Array[Bearings::Manifest::Redirect]
    :outputs, #: Bearings::Manifest::Outputs
    :checks #: Bearings::Manifest::Checks
  )
end

# Steep expects this reopening to define the members `Data.define` gave Bearings::Manifest.
# rubocop:disable-next Style/OneClassPerFile -- the record and its nested records share one constant
class Bearings::Manifest # steep:ignore MethodDefinitionMissing
  Checks = Data.define(
    :image_limit_kb #: Integer
  )

  Group = Data.define(
    :label, #: String
    :pages, #: Array[Bearings::Manifest::Page]
    :extras #: Hash[String, untyped]
  )

  Outputs = Data.define(
    :llms_full #: bool
  )

  Page = Data.define(
    :source, #: String
    :slug, #: String
    :description, #: String?
    :featured, #: bool
    :extras #: Hash[String, untyped]
  )

  Redirect = Data.define(
    :from, #: String
    :to, #: String
    :line #: Integer
  )

  Site = Data.define(
    :name, #: String
    :summary, #: String?
    :url, #: String?
    :repo, #: String?
    :version, #: String?
    :namespaces #: Array[String]
  )
end
