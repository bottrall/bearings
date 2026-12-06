# frozen_string_literal: true

require 'bundler/setup'
require 'simplecov'

SimpleCov.start do
  enable_coverage :branch
  # Zeitwerk loads a file only when a test reaches it, so a file no test
  # loads would otherwise be left out of the total rather than fail it.
  cover 'lib/**/*.rb'
  minimum_coverage branch: 100
end
