require_relative '../../spec_helper'
require_relative '../../../lib/dude/dudes/home_move'
require 'tmpdir'

describe Dude::Dudes::HomeMove do
  let(:root) { File.realpath(Dir.mktmpdir) }
  let(:old) { "#{root}/fig/.claude/silos/otter" }
  let(:new) { "#{root}/plum/.claude/dudes/otter" }
  let(:parked) { "#{root}/.claude/dude/off.json" }
  let(:rows) do
    {
      'otter' => { 'id' => 'one', 'home' => old },
      'otter ⑂ dew' => { 'id' => 'two', 'home' => old, 'parent' => 'otter' }
    }
  end
  let(:registry) do
    double(roster: rows, doms: { 'plum' => { 'path' => "#{root}/plum" } })
  end

  before do
    allow(Dir).to receive(:home).and_return(root)
    stub_const('Dude::Dudes::Parked::DEFAULT_PATH', parked)
    allow(Dude::Dudes::Roster).to receive(:new).and_return(double(rehome: nil))
    [old, File.dirname(parked)].each { |path| FileUtils.mkdir_p(path) }
    row = { 'id' => 'two', 'flags' => ['--add-dir', old] }
    File.write(parked, JSON.generate('otter ⑂ dew' => row))
  end

  after { FileUtils.remove_entry(root) }

  it 'points a parked fork to the new home' do
    described_class.new('otter', 'plum', registry).call
    expect(JSON.load_file(parked).dig('otter ⑂ dew', 'flags'))
      .to eq(['--add-dir', new])
  end
end
