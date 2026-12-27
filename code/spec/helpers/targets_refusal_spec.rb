require_relative '../spec_helper'
require_relative '../../lib/dude/helpers/target/targets'
require_relative '../../lib/dude/transcript/dude_registry'
require 'json'
require 'tmpdir'
require 'fileutils'

describe Dude::Helpers::Target::Targets do
  include RR::DSL

  let(:home) { Dir.mktmpdir }
  let(:dude_dir) { File.join(home, '.claude', 'dude') }
  let(:roster_path) { File.join(dude_dir, 'roster.json') }
  let(:off_path) { File.join(dude_dir, 'off.json') }
  let(:registry) do
    Dude::Transcript::DudeRegistry.new(roster_path).tap(&:load)
  end
  let(:agents) { Object.new }
  let(:selection) { Object.new }
  let(:rows) do
    [
      { 'name' => 'walter', 'sessionId' => 'a', 'state' => 'idle' },
      { 'name' => 'walter', 'sessionId' => 'b', 'state' => 'idle' }
    ]
  end

  before do
    @old_home = ENV['HOME']
    ENV['HOME'] = home
    ENV.delete('CLAUDE_CODE_SESSION_ID')
    FileUtils.mkdir_p(dude_dir)
    roster = {
      'silos' => {
        'walter' => { 'id' => 'old', 'type' => 'solo', 'removed' => true }
      },
      'doms' => { 'fig' => { 'label' => '~/dom/fig🔴' } }
    }
    File.write(roster_path, JSON.generate(roster))
    File.write(off_path, '{}')
    registry.load
    stub(Dude::Transcript::DudeRegistry).path { roster_path }
    stub(Dude::Loops::Agents).new { agents }
    stub(agents).rows { rows }
    stub(Dude::Helpers::Selection).new(%w[walter off], registry) { selection }
    stub(selection).all_names { ['walter'] }
  end

  after { ENV['HOME'] = @old_home }

  it 'leaves the roster and off files as they were when refused' do
    before = [File.binread(roster_path), File.binread(off_path)]
    expect { described_class.new(%w[walter off], registry).call }
      .to raise_error(SystemExit, 'failed: more than one dude named walter')
    expect([File.binread(roster_path), File.binread(off_path)]).to eq(before)
  end
end
