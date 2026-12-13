# frozen_string_literal: true

require 'bearings/rake'
require 'fileutils'
require 'rake/testtask'
require 'rbconfig'
require 'rubocop/rake_task'
require 'tmpdir'

GEMSPEC = 'bearings.gemspec'

Bearings::Rake.install

requested_tests = ENV.delete('TEST')&.split(',')
whole_suite = requested_tests.nil? && !ENV.key?('TESTOPTS')

Rake::TestTask.new(:test) do |t|
  t.libs << 'test' << 'lib'
  t.test_files = FileList[*(requested_tests || 'test/**/*_test.rb')]
  t.ruby_opts << '-rsupport/coverage' if whole_suite
  t.warning = false
end

RuboCop::RakeTask.new(:lint) do |t|
  t.options = ['--ignore-parent-exclusion', *ENV.fetch('RUBOCOP_OPTS', '').split]
end

desc 'Build the gem into pkg/, then install it into an empty GEM_HOME and check it loads'
task :build do
  spec = Gem::Specification.load(GEMSPEC)
  missing = Dir['lib/**/*.rb', 'sig/**/*.rbs'] - spec.files
  abort "#{GEMSPEC} leaves out #{missing.join(', ')}" unless missing.empty?

  gem_file = File.join('pkg', spec.file_name)
  FileUtils.mkdir_p(%w[pkg tmp])
  sh 'gem', 'build', GEMSPEC, '--output', gem_file

  Dir.mktmpdir('install', 'tmp') do |dir|
    gem_home = File.expand_path(dir)
    env = { 'GEM_HOME' => gem_home, 'GEM_PATH' => [gem_home, *Gem.path].join(File::PATH_SEPARATOR) }
    check = <<~RUBY
      require 'bearings'
      spec = Gem.loaded_specs.fetch('bearings')
      abort "loaded \#{spec.full_gem_path}, not the built gem" unless spec.full_gem_path.start_with?(ENV['GEM_HOME'])
      Zeitwerk::Loader.eager_load_all
      Bearings::OPTIONAL_GEM_FEATURES.each { |feature| require feature }
      puts "loaded bearings \#{Bearings::VERSION} from the built gem"
    RUBY
    Bundler.with_unbundled_env do
      sh env, 'gem', 'install', '--local', '--no-document', gem_file
      sh env, RbConfig.ruby, '-e', check, verbose: false
    end
  end
end
