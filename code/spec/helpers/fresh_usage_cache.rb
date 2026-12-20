require 'json'
require 'tmpdir'
require_relative '../../lib/dude/status_line/window_band'

RSpec.shared_context 'fresh usage cache' do
  before do
    path = File.join(Dir.tmpdir, 'dude_fresh_usage_cache.json')
    File.write(path, JSON.generate(files: {}, windows: {}))
    stub_const('Dude::StatusLine::WindowBand::DEFAULT_CACHE_PATH', path)
  end
end
