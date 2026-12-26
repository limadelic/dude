require 'fileutils'
require 'json'
require_relative '../../lib/dude/transcript/dude_registry'

RSpec.shared_context 'made-up roster' do
  include_context 'made-up home'

  before do
    path = File.join(ENV.fetch('HOME'), '.claude/dude/roster.json')
    FileUtils.mkdir_p(File.dirname(path))
    File.write(path, JSON.dump('doms' => {}, 'silos' => {}))
    allow(Dude::Transcript::DudeRegistry).to receive(:path).and_return(path)
  end
end
