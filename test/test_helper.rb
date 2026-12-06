# frozen_string_literal: true

require 'minitest/autorun'
require 'minitest/spec'
require 'bearings'
require 'support/assert_raises_with_message'
require 'support/test_order'
require 'support/test_order_reporter'

# bin/ci sets TEST_ORDER_REPORT. The report prints and never fails, so CI's own
# runs leave it off.
Minitest.register_plugin(TestOrder) if ENV.key?('TEST_ORDER_REPORT')
