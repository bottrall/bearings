# frozen_string_literal: true

module Bearings::Manifests
  Manifest = Data.define(
    :site, #: Bearings::Manifests::Site
    :groups, #: Array[Bearings::Manifests::Group]
    :watch, #: Array[String]
    :redirects, #: Array[Bearings::Manifests::Redirect]
    :outputs, #: Bearings::Manifests::Outputs
    :checks #: Bearings::Manifests::Checks
  )
end
