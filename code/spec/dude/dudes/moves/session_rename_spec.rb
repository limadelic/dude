require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/moves/session_rename'

describe Dude::Dudes::Moves::SessionRename do
  include RR::DSL

  let(:sut) { described_class.new(id, new_name, homes, agents) }
  let(:id) { 'a1b2' }
  let(:old_name) { 'fig.wren' }
  let(:new_name) { 'plum.dew' }
  let(:homes) { {} }
  let(:agents) { {} }
  let(:fig) { '/home/otter/dev/fig' }
  let(:plum) { '/home/otter/dev/plum' }
  let(:oak) { '/home/otter/dev/oak' }
  let(:fig_link) { '/home/otter/link/fig' }
  let(:home) { '/home/otter' }
  let(:job) { "#{home}/.claude/jobs/j1/state.json" }
  let(:session) { "#{home}/.claude/sessions/101.json" }
  let(:other_session) { "#{home}/.claude/sessions/102.json" }
  let(:transcript) { "#{home}/.claude/projects/p1/#{id}.jsonl" }
  let(:flags) { ['--name', old_name, '--agent', 'claude'] }
  let(:job_state) do
    { 'sessionId' => id, 'name' => old_name, 'respawnFlags' => flags }
  end
  let(:files) do
    {
      job => JSON.generate(job_state),
      session => JSON.generate('sessionId' => id),
      other_session => JSON.generate('sessionId' => 'e5f6')
    }
  end
  let(:globs) do
    {
      "#{home}/.claude/jobs/*/state.json" => [job],
      "#{home}/.claude/sessions/*.json" => [session, other_session],
      "#{home}/.claude/projects/*/#{id}.jsonl" => [transcript]
    }
  end
  let(:links) { [] }
  let(:merges) { {} }
  let(:writes) { {} }
  let(:title_line) do
    %({"type":"custom-title","customTitle":"#{new_name}","sessionId":"#{id}"}\n)
  end
  let(:name_line) do
    %({"type":"agent-name","agentName":"#{new_name}","sessionId":"#{id}"}\n)
  end

  before do
    stub(Dir).home { home }
    stub(Dir).glob { |pattern| globs.fetch(pattern) }
    stub(File).read { |path| files.fetch(path) }
    stub(File).symlink? { |path| links.include?(path) }
    stub(File).write { |path, text, options| writes[path] = [text, options] }
    stub(Dude::Job::StateFile).new do |path|
      Object.new.tap do |state_file|
        stub(state_file).merge { |changes| merges[path] = changes }
      end
    end
  end

  describe 'job' do
    it 'gives the job the new name' do
      sut.call
      expect(merges[job]).to include('name' => new_name, 'nameSource' => 'user')
    end

    it 'sets the value after --name to the new name' do
      sut.call
      expect(merges[job]['respawnFlags'])
        .to eq(['--name', new_name, '--agent', 'claude'])
    end

    context 'with an agent in agents' do
      let(:agents) { { 'wren' => 'dew' } }
      let(:flags) { ['--agent', 'wren'] }

      it 'gives the agent its new name' do
        sut.call
        expect(merges[job]['respawnFlags']).to eq(['--agent', 'dew'])
      end
    end

    context 'with an agent that is not in agents' do
      let(:agents) { { 'wren' => 'dew' } }
      let(:flags) { ['--agent', 'claude'] }

      it 'keeps the agent' do
        sut.call
        expect(merges[job]['respawnFlags']).to eq(['--agent', 'claude'])
      end
    end

    context 'with a fork whose agent is its parent agent' do
      let(:agents) { { 'otter' => 'wren' } }
      let(:new_name) { 'wren ⑂ dew' }
      let(:flags) { ['--name', 'otter ⑂ fig', '--agent', 'otter'] }

      it 'gives the fork the agent of its parent and its own name' do
        sut.call
        expect(merges[job]['respawnFlags'])
          .to eq(['--name', 'wren ⑂ dew', '--agent', 'wren'])
      end
    end

    context 'with a home that is in homes' do
      let(:homes) { { fig => plum } }
      let(:flags) { ['--add-dir', fig] }

      before { stub(File).identical?(fig, fig) { true } }

      it 'gives the flag the new path' do
        sut.call
        expect(merges[job]['respawnFlags']).to eq(['--add-dir', plum])
      end
    end

    context 'with a home in another spelling' do
      let(:homes) { { fig => plum } }
      let(:flags) { ['--add-dir', fig_link] }

      before { stub(File).identical?(fig_link, fig) { true } }

      it 'gives the flag the new path' do
        sut.call
        expect(merges[job]['respawnFlags']).to eq(['--add-dir', plum])
      end
    end

    context 'with two --add-dir and one that is not a home' do
      let(:homes) { { fig => plum } }
      let(:flags) { ['--add-dir', fig, '--add-dir', oak] }

      before do
        stub(File).identical?(fig, fig) { true }
        stub(File).identical?(oak, fig) { false }
      end

      it 'changes only the home' do
        sut.call
        expect(merges[job]['respawnFlags'])
          .to eq(['--add-dir', plum, '--add-dir', oak])
      end
    end

    context 'with a value equal to a home that is not after --add-dir' do
      let(:homes) { { fig => plum } }
      let(:flags) { ['--settings', fig] }

      before { stub(File).identical?(fig, fig) { true } }

      it 'keeps the value' do
        sut.call
        expect(merges[job]['respawnFlags']).to eq(['--settings', fig])
      end
    end

    context 'without respawnFlags' do
      let(:job_state) { { 'sessionId' => id, 'name' => old_name } }

      it 'gives the job no respawnFlags' do
        sut.call
        expect(merges[job]).to eq('name' => new_name, 'nameSource' => 'user')
      end
    end
  end

  context 'without a job' do
    let(:globs) do
      {
        "#{home}/.claude/jobs/*/state.json" => [],
        "#{home}/.claude/sessions/*.json" => [session],
        "#{home}/.claude/projects/*/#{id}.jsonl" => [transcript]
      }
    end

    it 'gives the live session the new name' do
      sut.call
      expect(merges[session]).to eq('name' => new_name, 'nameSource' => 'user')
    end

    it 'appends the name lines without an agent setting' do
      sut.call
      expect(writes[transcript]).to eq([title_line + name_line, { mode: 'a' }])
    end

    it 'changes no job' do
      sut.call
      expect(merges).not_to have_key(job)
    end
  end

  context 'without an id' do
    let(:id) { nil }
    let(:job_state) { { 'name' => old_name, 'respawnFlags' => flags } }
    let(:files) do
      {
        job => JSON.generate(job_state),
        session => JSON.generate('name' => old_name),
        other_session => JSON.generate('sessionId' => 'e5f6')
      }
    end
    let(:globs) do
      {
        "#{home}/.claude/jobs/*/state.json" => [job],
        "#{home}/.claude/sessions/*.json" => [session, other_session],
        "#{home}/.claude/projects/*/#{id}.jsonl" => []
      }
    end

    before { sut.call }

    it('changes nothing') { expect([merges, writes]).to eq([{}, {}]) }
  end

  describe 'the session of a job' do
    let(:named) { { 'name' => new_name, 'nameSource' => 'user' } }

    before { sut.call }

    it('gets the new name too') { expect(merges[session]).to eq(named) }
  end

  describe 'the session of a removed dude' do
    let(:new_name) { 'walter1' }
    let(:named) { { 'name' => 'walter1', 'nameSource' => 'user' } }

    before { sut.call }

    it('gets the walter1 name too') { expect(merges[session]).to eq(named) }
  end

  describe 'session' do
    it 'changes no other live session' do
      sut.call
      expect(merges).not_to have_key(other_session)
    end
  end

  describe 'transcript' do
    it 'appends the custom title and the agent name' do
      sut.call
      expect(writes[transcript]).to eq([title_line + name_line, { mode: 'a' }])
    end

    context 'with lines false' do
      let(:sut) do
        described_class.new(id, new_name, homes, agents, lines: false)
      end
      let(:named) { { 'name' => new_name, 'nameSource' => 'user' } }
      let(:result) { [merges[session], writes] }
      let(:expected) { [named, {}] }

      before { sut.call }

      it('renames the session only') { expect(result).to eq(expected) }
    end

    context 'the name lines' do
      let(:log) { [] }

      before do
        mock(File).write(transcript, title_line + name_line, mode: 'a')
          .any_times { log << 1 }
      end

      it('are written once') { expect { sut.call }.to change(log, :size).by(1) }
    end

    context 'with an agent that changed' do
      let(:agents) { { 'wren' => 'dew' } }
      let(:flags) { ['--agent', 'wren'] }
      let(:setting_line) do
        %({"type":"agent-setting","agentSetting":"dew","sessionId":"#{id}"}\n)
      end

      it 'appends the agent setting too' do
        sut.call
        expect(writes[transcript].first)
          .to eq(title_line + name_line + setting_line)
      end
    end

    context 'when the job already has the new name' do
      let(:job_state) do
        { 'sessionId' => id, 'name' => new_name, 'respawnFlags' => flags }
      end

      it 'appends the name lines' do
        sut.call
        expect(writes[transcript])
          .to eq([title_line + name_line, { mode: 'a' }])
      end
    end

    context 'when it is a symlink' do
      let(:links) { [transcript] }

      it 'appends nothing' do
        sut.call
        expect(writes).to be_empty
      end
    end
  end
end
