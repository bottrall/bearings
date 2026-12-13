# frozen_string_literal: true

require_relative 'lib/bearings/version'

Gem::Specification.new do |spec|
  spec.name = 'bearings'
  spec.version = Bearings::VERSION
  spec.authors = ['Jake Bottrall']
  spec.email = ['jakebottrall@gmail.com']

  spec.summary = 'A themeless docs engine: plain markdown guides in, a checked static site and llms.txt out.'
  spec.homepage = 'https://github.com/bottrall/bearings'
  spec.license = 'MIT'
  spec.required_ruby_version = '>= 3.3'

  spec.metadata['homepage_uri'] = spec.homepage
  spec.metadata['source_code_uri'] = "#{spec.homepage}/tree/main"
  spec.metadata['changelog_uri'] = "#{spec.homepage}/blob/main/CHANGELOG.md"
  spec.metadata['bug_tracker_uri'] = "#{spec.homepage}/issues"
  spec.metadata['rubygems_mfa_required'] = 'true'

  spec.files = Dir['lib/**/*.rb', 'sig/**/*.rbs', 'README.md', 'CHANGELOG.md', 'LICENSE']
  spec.require_paths = ['lib']

  spec.add_dependency 'kramdown', '~> 2.6'
  spec.add_dependency 'kramdown-parser-gfm', '~> 1.1'
  spec.add_dependency 'rouge', '~> 5.1'
  spec.add_dependency 'zeitwerk', '~> 2.8'
end
