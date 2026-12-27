require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dom/jobs/move'

describe Dude::Dom::Jobs::Move do
  include RR::DSL

  let(:sut) { described_class.new(dom, name) }
  let(:dom) { 'rec' }
  let(:name) { 'rec ⑂ fandango' }
  let(:home) { '/fixture/home' }
  let(:claude) { "#{home}/.claude" }
  let(:label) { "#{home}/dom/rec🦁" }
  let(:id) { 'a1b2' }
  let(:source) { "#{claude}/projects/-old/#{id}.jsonl" }
  let(:source_dir) { "#{claude}/projects/-old/#{id}" }
  let(:target) { "#{claude}/projects/-fixture-home-dom-rec🦁" }
  let(:linked) { "#{target}/#{id}.jsonl" }
  let(:state_path) { "#{claude}/jobs/fan/state.json" }
  let(:session_path) { "#{claude}/sessions/17.json" }
  let(:other_session_path) { "#{claude}/sessions/18.json" }
  let(:files) { {} }
  let(:dirs) { [] }
  let(:merges) { {} }
  let(:roster) { {} }
  let(:registry) do
    Object.new.tap { |r| stub(r).load; stub(r).roster { roster } }
  end
  let(:moved_state) {
    { 'cwd' => label, 'originCwd' => label, 'linkScanPath' => linked }
  }
  let(:live_session) { { 'cwd' => label, 'nameSource' => 'user' } }
  let(:state) do
    {
      'name' => name, 'sessionId' => id, 'state' => 'working', 'cwd' => home,
      'originCwd' => home, 'linkScanPath' => source
    }
  end
  let(:session) { { 'sessionId' => id, 'cwd' => home, 'nameSource' => 'peer' } }
  let(:other_session) { { 'sessionId' => 'zz99', 'cwd' => home } }

  before do
    stub(Dir).home { home }
    stub(Dir).glob { |pattern| glob(pattern) }
    stub(File).exist? { |path| files.key?(path) }
    stub(File).directory? { |path| dirs.include?(path) }
    stub(File).symlink? { false }
  end

  before do
    stub(Dude::Transcript::DudeRegistry).new { registry }
    stub(registry).load
    stub(registry).doms { { dom => { 'label' => label } } }
    stub(File).read { |path| files.fetch(path) }
    stub(FileUtils).mkdir_p
    stub(Dude::Job::StateFile).new do |path|
      file = Object.new
      stub(file).merge { |changes| merges[path] = changes }
      file
    end
    files[source] = ''
    files[state_path] = JSON.pretty_generate(state)
    files[session_path] = JSON.generate(session)
    files[other_session_path] = JSON.generate(other_session)
  end

  def glob(pattern)
    found = {
      "#{claude}/jobs/*/state.json" => [state_path],
      "#{claude}/projects/*/#{id}.jsonl" => [source],
      "#{claude}/sessions/*.json" => [session_path, other_session_path]
    }
    found.fetch(pattern, [])
  end

  describe 'a fork not yet moved' do
    before do
      dirs << source_dir
      stub(FileUtils).mv
      stub(File).symlink
    end

    it 'moves the transcript and its dir, then links them back' do
      mock(FileUtils).mv(source, linked)
      mock(FileUtils).mv(source_dir, "#{target}/#{id}")
      mock(File).symlink(linked, source)
      mock(File).symlink("#{target}/#{id}", source_dir)
      sut.call
    end

    it 'sends the transcript link and label to the job state' do
      sut.call
      expect(merges[state_path]).to eq(moved_state)
    end

    it 'sends the label and user name source to the live session' do
      sut.call
      expect(merges[session_path]).to eq(live_session)
    end

    it 'sends nothing to a session of another id' do
      sut.call
      expect(merges).not_to have_key(other_session_path)
    end

    context 'when the label has a space' do
      let(:label) { "#{home}/dom/rec  🦁" }
      let(:target) { "#{claude}/projects/-fixture-home-dom-rec  🦁" }

      it 'moves the transcript to the project dir of the label' do
        mock(FileUtils).mv(source, linked)
        sut.call
      end
    end

    context 'when the dom is a fork' do
      let(:dom) { 'fig ⑂ feat' }
      let(:label) { "#{home}/dom/fig ⑂ feat" }
      let(:target) { "#{claude}/projects/-fixture-home-dom-fig ⑂ feat" }

      it 'moves the transcript to the project dir of the label' do
        mock(FileUtils).mv(source, linked)
        sut.call
      end
    end

    context 'when the dom is a fork and there is no dir' do
      let(:dom) { 'fig ⑂ feat' }
      let(:label) { "#{home}/dom/fig ⑂ feat" }
      let(:target) { "#{claude}/projects/-fixture-home-dom-fig ⑂ feat" }

      before { dirs.delete(source_dir) }

      it 'moves no dir' do
        dont_allow(FileUtils).mv(source_dir, "#{target}/#{id}")
        sut.call
      end
    end
  end

  describe 'a fork already moved' do
    before do
      files[linked] = ''
      files[state_path] = JSON.pretty_generate(state.merge(moved_state))
      files[session_path] = JSON.generate(session.merge(live_session))
    end

    it 'moves nothing' do
      dont_allow(FileUtils).mv
      dont_allow(File).symlink
      sut.call
    end
  end

  describe 'check with the transcript in the target' do
    before { files[linked] = '' }

    it 'passes' do
      expect { sut.check }.not_to raise_error
    end
  end

  describe 'check with no transcript' do
    let(:unknown) { raise_error(Dude::Dom::Unknown, text) }
    let(:text) { 'dom error: no transcript for a1b2' }

    before do
      stub(Dir).glob("#{claude}/projects/*/#{id}.jsonl") { [] }
      dont_allow(FileUtils).mkdir_p(target)
      dont_allow(FileUtils).mv
      dont_allow(File).symlink
      dont_allow(Dude::Job::StateFile).new(state_path)
    end

    it('raises unknown, writes nothing') { expect { sut.check }.to unknown }

    context 'when it is the fork d1' do
      let(:name) { 'rec ⑂ dew' }
      let(:id) { 'd1' }
      let(:text) { 'dom error: no transcript for d1' }

      it('names the fork, writes nothing') { expect { sut.check }.to unknown }
    end
  end

  describe 'unknown job name' do
    let(:name) { 'nobody' }

    before { files[state_path] = JSON.generate(state.merge('name' => 'other')) }

    it 'raises unknown and writes nothing' do
      dont_allow(File).write
      expect {
        sut.call
      }.to raise_error(Dude::Dom::Unknown, 'dom error: no job named nobody')
    end

    it 'checks the job without a write' do
      dont_allow(File).write
      expect { sut.check }
        .to raise_error(Dude::Dom::Unknown, 'dom error: no job named nobody')
    end
  end

  describe 'a job that is off' do
    let(:roster) { { name => {} } }

    before { files[state_path] = JSON.generate(state.merge('name' => 'other')) }

    it 'raises that it is off and writes nothing' do
      dont_allow(File).write
      expect {
        sut.call
      }.to raise_error(Dude::Dom::Unknown, 'failed: rec ⑂ fandango is off')
    end

    it 'checks the job without a write' do
      dont_allow(File).write
      expect { sut.check }
        .to raise_error(Dude::Dom::Unknown, 'failed: rec ⑂ fandango is off')
    end
  end
end
