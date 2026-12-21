require_relative '../../spec_helper'
require_relative '../../../lib/dude/silo/park'
require 'fileutils'

describe Dude::Silo::Park do
  include RR::DSL

  let(:sut) { described_class.new('robin', session, parked) }
  let(:parked) { Dude::Silo::Parked.new(path) }
  let(:path) { '/fixture/.claude/dude/off.json' }
  let(:session) { '1f23195b-1111-4222-8333-444455556666' }
  let(:job) { '1a2b3c4d' }
  let(:cwd) { '/fixture/dom/robin' }
  let(:state) { 'idle' }
  let(:live) do
    [
      {
        'name' => 'robin', 'sessionId' => session, 'id' => job,
        'cwd' => cwd, 'state' => state
      }
    ]
  end
  let(:row) do
    { 'name' => 'robin', 'sessionId' => session, 'id' => job, 'cwd' => cwd }
  end
  let(:all) { live }
  let(:unset) do
    {
      'ANTHROPIC_MODEL' => nil,
      'CLAUDE_CODE_SUBAGENT_MODEL' => nil
    }
  end
  let(:status) { Object.new }
  let(:out) { "done\n" }
  let(:files) { {} }
  let(:calls) { [] }

  before do
    stub(File).exist?(path) { files.key?(path) }
    stub(JSON).load_file(path) { JSON.parse(files.fetch(path)) }
    stub(FileUtils).mkdir_p
    stub(File).write { |file, content| files[file] = content }
    stub(File).rename { |from, to| files[to] = files.delete(from) }
    stub(Open3).capture2('claude', 'agents', '--json') do
      [JSON.generate(live), status]
    end
    stub(Open3).capture2('claude', 'agents', '--all', '--json') do
      [JSON.generate(all), status]
    end
    stub(Open3).capture2e(unset, 'claude', 'stop', job, chdir: '.') do
      calls << [:stop, files.key?(path)]
      [out, status]
    end
    stub(Open3).capture2e(unset, 'claude', 'rm', job, chdir: '.') do
      calls << [:rm]
      [out, status]
    end
    stub(status).success? { true }
  end

  it 'saves the row, then stops the session, then removes it' do
    sut.call
    expect(calls).to eq([[:stop, true], [:rm]])
  end

  it 'keeps the row of the session in the parked file' do
    sut.call
    expect(parked.read).to eq(
      'robin' => { 'id' => session, 'cwd' => cwd }
    )
  end

  it 'yields before it saves and stops' do
    sut.call { calls << [:yield] }
    expect(calls.first).to eq([:yield])
  end

  context 'when the silo is busy' do
    let(:state) { 'busy' }

    it 'skips it and returns busy, with nothing saved or stopped' do
      dont_allow(Open3).capture2e
      expect(sut.call).to eq(:busy)
      expect(files).to be_empty
    end
  end

  context 'when the session is stopped' do
    let(:live) { [] }
    let(:all) { [row.merge('state' => 'stopped')] }

    it 'saves the row and removes the job, without stopping it' do
      expect(sut.call).to be(true)
      expect(calls).to eq([[:rm]])
      expect(parked.read).to eq(
        'robin' => { 'id' => session, 'cwd' => cwd }
      )
    end
  end

  context 'when the live session is done' do
    let(:state) { 'done' }

    it 'stops it, then removes it' do
      expect(sut.call).to be(true)
      expect(calls).to eq([[:stop, true], [:rm]])
    end
  end

  context 'when the session is idle but not live' do
    let(:live) { [] }
    let(:all) { [row.merge('state' => 'idle')] }

    it 'does nothing' do
      dont_allow(Open3).capture2e
      expect(sut.call).to be_nil
    end
  end

  context 'when the session is not live' do
    let(:live) { [] }

    it 'does nothing' do
      dont_allow(Open3).capture2e
      expect(sut.call).to be_nil
    end
  end

  context 'when the live session has no job' do
    let(:live) { [{ 'name' => 'robin', 'sessionId' => session, 'cwd' => cwd }] }

    it 'raises that it has no job and saves nothing' do
      dont_allow(Open3).capture2e
      expect { sut.call }.to raise_error(Dude::Silo::Claude::Failed, 'no job')
      expect(files).to be_empty
    end

    it 'yields first, then raises that it has no job' do
      expect { sut.call { calls << [:yield] } }
        .to raise_error(Dude::Silo::Claude::Failed, 'no job')
      expect(calls).to eq([[:yield]])
    end
  end
end
