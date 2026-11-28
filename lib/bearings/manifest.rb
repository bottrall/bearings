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
