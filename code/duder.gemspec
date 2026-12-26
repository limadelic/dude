Gem::Specification.new do |s|
  s.name        = 'duder'
  s.version     = '0.2.7'
  s.summary     = 'Claude Code sessions with a name, notes and a bar. ' \
                  'The guide is at xvcd.org.'
  s.authors     = ['limadelic']
  s.homepage    = 'https://xvcd.org/'
  s.files       = Dir.glob(
    %w[
      lib/rubygems_plugin.rb lib/dude.rb lib/dude/**/*.rb bin/dude
      lib/dude/status_line/price_rates.json
      lib/dude/guide/page/frame.html lib/dude/guide/page/guide.css
      lib/dude/guide/page/guide.js
      lib/dude/guide/term/LICENSE.addon-fit lib/dude/guide/term/LICENSE.xterm
      lib/dude/guide/term/addon-fit.js lib/dude/guide/term/xterm.css
      lib/dude/guide/term/xterm.js
    ],
    base: __dir__
  )
  s.executables = ['dude']
  s.bindir      = 'bin'
  s.metadata['source_code_uri'] = 'https://github.com/limadelic/dude'
  s.required_ruby_version = '>= 3.3'
  s.add_dependency 'thor'
  s.add_dependency 'cronex'
  s.add_dependency 'elint', '~> 0.0.1'
  s.add_development_dependency 'rubocop'
  s.add_development_dependency 'cucumber'
  s.add_development_dependency 'rr'
end
