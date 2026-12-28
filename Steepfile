# frozen_string_literal: true

D = Steep::Diagnostic

target :lib do
  signature 'sig/generated'
  signature 'sig/manual'
  signature 'sig/_private'

  check 'lib'

  collection_config 'rbs_collection.yaml'

  library 'erb'
  library 'json'
  library 'cgi-escape'
  library 'fileutils'
  library 'psych'
  library 'prism'
  library 'net-http'
  library 'openssl'
  library 'socket'
  library 'did_you_mean'
  library 'rbs'
  library 'tsort'

  configure_code_diagnostics(D::Ruby.all_error)
end
