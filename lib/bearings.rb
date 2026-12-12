# frozen_string_literal: true

require 'zeitwerk'
require_relative 'bearings/version'

module Bearings
  OPTIONAL_GEM_FEATURES = %w[bearings/rbs bearings/rake].freeze #: Array[String]
end

loader = Zeitwerk::Loader.for_gem
loader.ignore(*Bearings::OPTIONAL_GEM_FEATURES.map { |feature| "#{__dir__}/#{feature}.rb" })
loader.setup
