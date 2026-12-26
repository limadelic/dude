require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/moves/relocate/move'
require 'tmpdir'

describe Dude::Dudes::Moves::Relocate::Move do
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
    stub_const('Dude::Dudes::Sleep::Parked::DEFAULT_PATH', parked)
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

  it 'points a live dude to the new home and writes its lines once' do
    job = "#{root}/.claude/jobs/j1/state.json"
    transcript = "#{root}/.claude/projects/p1/one.jsonl"
    FileUtils.mkdir_p([File.dirname(job), File.dirname(transcript)])
    flags = ['--add-dir', old]
    state = { 'sessionId' => 'one', 'name' => 'otter', 'respawnFlags' => flags }
    File.write(job, JSON.generate(state))
    title = { 'type' => 'custom-title', 'customTitle' => 'otter' }
    agent = { 'type' => 'agent-name', 'agentName' => 'otter' }
    lines = [title, agent].map do |record|
      "#{JSON.generate(record.merge('sessionId' => 'one'))}\n"
    end
    File.write(transcript, lines.join)

    described_class.new('otter', 'plum', registry).call

    expect(JSON.load_file(job)['respawnFlags']).to eq(['--add-dir', new])
    expect(File.readlines(transcript).size).to eq(2)
  end

  it 'skips a fork row with no id' do
    job = "#{root}/.claude/jobs/j2/state.json"
    FileUtils.mkdir_p(File.dirname(job))
    flags = ['--add-dir', old]
    File.write(job, JSON.generate('name' => 'otter', 'respawnFlags' => flags))
    rows['otter ⑂ fog'] = { 'home' => old, 'parent' => 'otter' }

    described_class.new('otter', 'plum', registry).call

    expect(JSON.load_file(job)['respawnFlags']).to eq(['--add-dir', old])
  end

  it 'keeps the parked, job and roster homes when the move raises' do
    job = "#{root}/.claude/jobs/j3/state.json"
    FileUtils.mkdir_p(File.dirname(job))
    state = {
      'sessionId' => 'one',
      'name' => 'otter',
      'respawnFlags' => ['--add-dir', old]
    }
    File.write(job, JSON.generate(state))
    roster = double(rehome: nil)
    allow(Dude::Dudes::Roster).to receive(:new).and_return(roster)
    allow(Dude::Dudes::Moves::Relocate::Merge).to receive(:new).and_raise(Errno::EACCES)

    expect do
      described_class.new('otter', 'plum', registry).call
    end.to raise_error(Errno::EACCES)

    parked_flags = JSON.load_file(parked).dig('otter ⑂ dew', 'flags')
    expect(parked_flags).to eq(['--add-dir', old])
    expect(JSON.load_file(job)['respawnFlags']).to eq(['--add-dir', old])
    expect(roster).not_to have_received(:rehome)
  end
end
