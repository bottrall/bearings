# frozen_string_literal: true

require 'minitest'

module Minitest::Assertions
  def assert_raises_with_message(klass, message, &)
    # One assertion, where `error = assert_raises(...)` followed by an assertion
    # on `error` counts as two.
    assert_equal(message, assert_raises(klass, &).message)
  end
end
