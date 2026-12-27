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
  let(:other_file) { "#{home}/.claude/sessions/102.json" }
  let(:transcript) { "#{home}/.claude/projects/p1/#{id}.jsonl" }
  let(:flags) { ['--name', old_name, '--agent', 'claude'] }
  let(:job_state) do
    { 'sessionId' => id, 'name' => old_name, 'respawnFlags' => flags }
  end
  let(:files) do
    {
      job => JSON.generate(job_state),
      session => JSON.generate('sessionId' => id),
      other_file => JSON.generate('sessionId' => 'e5f6')
    }
  end
  let(:globs) do
    {
      "#{home}/.claude/jobs/*/state.json" => [job],
      "#{home}/.claude/sessions/*.json" => [session, other_file],
      "#{home}/.claude/projects/*/#{id}.jsonl" => [transcript]
    }
  end
  let(:link) { false }
  let(:merges) { {} }
  let(:named) { { 'name' => new_name, 'nameSource' => 'user' } }
  let(:job_saved) { merges[job] }
  let(:flags_saved) { job_saved['respawnFlags'] }
  let(:title_line) do
    %({"type":"custom-title","customTitle":"#{new_name}","sessionId":"#{id}"}\n)
  end
  let(:name_line) do
    %({"type":"agent-name","agentName":"#{new_name}","sessionId":"#{id}"}\n)
  end
  let(:written) { title_line + name_line }

  before do
    stub(Dir).home { home }
    globs.each { |pattern, paths| stub(Dir).glob(pattern) { paths } }
    files.each { |path, text| stub(File).read(path) { text } }
    stub(File).symlink?(transcript) { link }
    stub(File).write(transcript, anything, mode: 'a') { 0 }
    stub(Dude::Job::StateFile).new do |path|
      Object.new.tap do |state_file|
        stub(state_file).merge { |changes| merges[path] = changes }
      end
    end
  end

  describe 'job' do
    let(:moved_flags) { ['--add-dir', plum] }

    context 'with the flags of the session' do
      let(:new_flags) { ['--name', new_name, '--agent', 'claude'] }
      let(:renamed) { named.merge('respawnFlags' => new_flags) }

      before { sut.call }

      it('gives the job the new name') { expect(job_saved).to eq(renamed) }
      it('renames the --name value') { expect(flags_saved).to eq(new_flags) }
    end

    context 'with an agent in agents' do
      let(:agents) { { 'wren' => 'dew' } }
      let(:flags) { ['--agent', 'wren'] }
      let(:agent_flags) { ['--agent', 'dew'] }

      before { sut.call }

      it('gives the agent its name') { expect(flags_saved).to eq(agent_flags) }
    end

    context 'with an agent that is not in agents' do
      let(:agents) { { 'wren' => 'dew' } }
      let(:flags) { ['--agent', 'claude'] }

      before { sut.call }

      it('keeps the agent') { expect(flags_saved).to eq(flags) }
    end

    context 'with a fork whose agent is its parent agent' do
      let(:agents) { { 'otter' => 'wren' } }
      let(:new_name) { 'wren ⑂ dew' }
      let(:flags) { ['--name', 'otter ⑂ fig', '--agent', 'otter'] }
      let(:fork_flags) { ['--name', new_name, '--agent', 'wren'] }

      before { sut.call }

      it('fork gets name and agent') { expect(flags_saved).to eq(fork_flags) }
    end

    context 'with a home that is in homes' do
      let(:homes) { { fig => plum } }
      let(:flags) { ['--add-dir', fig] }

      before { sut.call }

      it('moves the home flag') { expect(flags_saved).to eq(moved_flags) }
    end

    context 'with a home in another spelling' do
      let(:homes) { { fig => plum } }
      let(:flags) { ['--add-dir', fig_link] }
      let(:files) { super().merge(fig => '', fig_link => '') }

      before do
        stub(File).identical?(fig_link, fig) { true }
        sut.call
      end

      it('moves a linked home') { expect(flags_saved).to eq(moved_flags) }
    end

    context 'with two --add-dir and one that is not a home' do
      let(:homes) { { fig => plum } }
      let(:flags) { ['--add-dir', fig, '--add-dir', oak] }
      let(:two_dirs) { ['--add-dir', plum, '--add-dir', oak] }

      before do
        stub(File).identical?(oak, fig) { false }
        sut.call
      end

      it('changes only the home') { expect(flags_saved).to eq(two_dirs) }
    end

    context 'with a value equal to a home that is not after --add-dir' do
      let(:homes) { { fig => plum } }
      let(:flags) { ['--settings', fig] }

      before { sut.call }

      it('keeps the value') { expect(flags_saved).to eq(flags) }
    end

    context 'without respawnFlags' do
      let(:job_state) { { 'sessionId' => id, 'name' => old_name } }

      before { sut.call }

      it('gives the job no respawnFlags') { expect(job_saved).to eq(named) }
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

    context 'the session' do
      before { sut.call }

      it('renames a jobless session') { expect(merges[session]).to eq(named) }
      it('changes no job') { expect(merges[job]).to be_nil }
    end

    context 'the transcript' do
      before { mock(File).write(transcript, written, mode: 'a') }

      it('appends the name lines without an agent setting') { sut.call }
    end
  end

  context 'without an id' do
    let(:id) { nil }
    let(:job_state) { { 'name' => old_name, 'respawnFlags' => flags } }
    let(:files) do
      {
        job => JSON.generate(job_state),
        session => JSON.generate('name' => old_name),
        other_file => JSON.generate('sessionId' => 'e5f6')
      }
    end
    let(:globs) do
      {
        "#{home}/.claude/jobs/*/state.json" => [job],
        "#{home}/.claude/sessions/*.json" => [session, other_file],
        "#{home}/.claude/projects/*/#{id}.jsonl" => []
      }
    end

    before do
      dont_allow(File).write
      sut.call
    end

    it('changes nothing') { expect(merges).to eq({}) }
  end

  describe 'the session of a job' do
    before { sut.call }

    it('gets the new name too') { expect(merges[session]).to eq(named) }
  end

  describe 'session' do
    before { sut.call }

    it('changes no other session') { expect(merges[other_file]).to be_nil }
  end

  describe 'transcript' do
    context 'with the name lines' do
      before { mock(File).write(transcript, written, mode: 'a') }

      it('appends the custom title and the agent name once') { sut.call }
    end

    context 'with a job that has no respawnFlags' do
      let(:job_state) { { 'sessionId' => id, 'name' => old_name } }
      let(:agents) { { old_name => 'dew' } }

      before { mock(File).write(transcript, written, mode: 'a') }

      it('appends no agent setting for a job without flags') { sut.call }
    end

    context 'with lines false' do
      let(:sut) do
        described_class.new(id, new_name, homes, agents, lines: false)
      end

      before do
        dont_allow(File).write
        sut.call
      end

      it('renames the session only') { expect(merges[session]).to eq(named) }
    end

    context 'with an agent that changed' do
      let(:agents) { { 'wren' => 'dew' } }
      let(:flags) { ['--agent', 'wren'] }
      let(:setting_line) do
        %({"type":"agent-setting","agentSetting":"dew","sessionId":"#{id}"}\n)
      end
      let(:written) { title_line + name_line + setting_line }

      before { mock(File).write(transcript, written, mode: 'a') }

      it('appends the agent setting too') { sut.call }
    end

    context 'when the job already has the new name' do
      let(:job_state) do
        { 'sessionId' => id, 'name' => new_name, 'respawnFlags' => flags }
      end

      before { mock(File).write(transcript, written, mode: 'a') }

      it('appends the name lines') { sut.call }
    end

    context 'when it is a symlink' do
      let(:link) { true }

      before { dont_allow(File).write }

      it('appends nothing') { sut.call }
    end
  end
end
