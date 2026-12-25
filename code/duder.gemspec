Gem::Specification.new do |s|
  s.name        = 'duder'
  s.version     = '0.2.6'
  s.summary     = 'The Dude abides'
  s.authors     = ['limadelic']
  s.files       = Dir.glob(
    %w[
      lib/rubygems_plugin.rb lib/dude.rb lib/dude/**/*.rb bin/dude
      lib/dude/status_line/price_rates.json lib/dude/book/index.yml
    ],
    base: __dir__
  )
  s.executables = ['dude']
  s.bindir      = 'bin'
  s.required_ruby_version = '>= 3.3'
  s.add_dependency 'thor'
  s.add_dependency 'cronex'
  s.add_dependency 'elint', '~> 0.0.1'
  s.add_development_dependency 'rubocop'
  s.add_development_dependency 'cucumber'
  s.add_development_dependency 'rr'
end
