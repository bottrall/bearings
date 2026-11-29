# frozen_string_literal: true

module Bearings::Checks::ExternalLinks
  Failure = Data.define(
    :reason, #: String
    :timed_out #: bool
  )
end
