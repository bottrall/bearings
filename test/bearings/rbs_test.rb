# frozen_string_literal: true

require 'test_helper'
require 'bearings/rbs'

describe Bearings::Rbs do
  def declared = Bearings::Rbs.declared(File.join(__dir__, '..', 'fixtures', 'rbs'))

  describe 'requiring bearings/rbs' do
    it 'loads the gem on its own' do
      lib = File.expand_path('../../lib', __dir__)
      script = 'require "bearings/rbs"; print Bearings::Rbs.method(:declared).owner'

      loaded = Bundler.with_unbundled_env { IO.popen([RbConfig.ruby, '-I', lib, '-e', script], &:read) }

      assert_equal 'Bearings::Rbs', loaded
    end
  end

  describe '.declared' do
    it 'names a declared class' do
      assert_includes declared, 'Riffer::Agent'
    end

    it 'names a declared module' do
      assert_includes declared, 'Riffer::Providers'
    end

    it 'names a declared class alias' do
      assert_includes declared, 'Riffer::Model'
    end

    it 'names a declared constant' do
      assert_includes declared, 'Riffer::Agent::LIMIT'
    end

    it 'leaves out an interface' do
      refute_includes declared, 'Riffer::_Tool'
    end
  end
end
