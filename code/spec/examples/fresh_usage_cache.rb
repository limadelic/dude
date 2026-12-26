require 'json'
require 'tmpdir'
require_relative '../../lib/dude/status_line/bands/window_band'
require_relative '../../lib/dude/transcript/tally/cache_store'

RSpec.shared_context 'fresh usage cache' do
  let(:fresh_cache_path) do
    File.join(Dir.tmpdir, 'dude_fresh_usage_cache.json')
  end

  before do
    File.write(fresh_cache_path, JSON.generate(files: {}, windows: {}))
    stub_const(
      'Dude::StatusLine::Bands::WindowBand::DEFAULT_CACHE_PATH',
      fresh_cache_path
    )
    stub_const(
      'Dude::Transcript::Tally::CacheStore::DEFAULT_PATH', fresh_cache_path
    )
  end
end
