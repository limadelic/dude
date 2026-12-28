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
  let(:other_path) { "#{claude}/sessions/18.json" }
  let(:files) { {} }
  let(:dirs) { [] }
  let(:links) { [] }
  let(:transcripts) { [source] }
  let(:sessions) { [session_path, other_path] }
  let(:roster) { {} }
  let(:loads) { 1 }
  let(:job_file) { Object.new }
  let(:live_file) { Object.new }
  let(:registry) do
    Object.new.tap do |r|
      stub(r).roster { roster }
      stub(r).doms { { dom => { 'label' => label } } }
    end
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
  let(:other) { { 'sessionId' => 'zz99', 'cwd' => home } }
  let(:unknown) { raise_error(Dude::Dom::Unknown, text) }

  before do
    stub(Dir).home { home }
    stub(Dude::Files).glob { |pattern| glob(pattern) }
    stub(Dude::Files).exist? { |path| files.key?(path) }
    stub(Dude::Files).directory? { |path| dirs.include?(path) }
    stub(Dude::Files).symlink? { |path| links.include?(path) }
  end

  before do
    stub(Dude::Files).read { |path| files.fetch(path) }
    stub(Dude::Transcript::DudeRegistry).new { registry }
    mock(registry).load.times(loads)
  end

  before do
    files[source] = ''
    files[state_path] = JSON.pretty_generate(state)
    files[session_path] = JSON.generate(session)
    files[other_path] = JSON.generate(other)
  end

  def glob(pattern)
    found = {
      "#{claude}/jobs/*/state.json" => [state_path],
      "#{claude}/projects/*/#{id}.jsonl" => transcripts,
      "#{claude}/sessions/*.json" => sessions
    }
    found.fetch(pattern, [])
  end

  def stub_files
    stub(Dude::Job::StateFile).new(state_path) { job_file }
    stub(Dude::Job::StateFile).new(session_path) { live_file }
  end

  describe 'a fork not yet moved' do
    before { stub_files }

    describe 'in order' do
      let(:dirs) { [source_dir] }

      before do
        stub(live_file).merge
        mock(Dude::Files).mkdir_p(target).ordered
        mock(Dude::Files).mv(source, linked).ordered
        mock(Dude::Files).symlink(linked, source).ordered
      end

      before do
        mock(Dude::Files).mv(source_dir, "#{target}/#{id}").ordered
        mock(Dude::Files).symlink("#{target}/#{id}", source_dir).ordered
        mock(job_file).merge(moved_state).ordered
      end

      it('makes the folder, moves, links back, then writes state') { sut.call }
    end

    describe 'saved' do
      let(:dirs) { [source_dir] }

      before do
        stub(Dude::Files).mkdir_p
        stub(Dude::Files).mv
        stub(Dude::Files).symlink
      end

      describe 'the job state' do
        before do
          stub(live_file).merge
          mock(job_file).merge(moved_state)
        end

        it('sends the transcript link and label to the job state') { sut.call }
      end

      describe 'the live session' do
        before do
          stub(job_file).merge
          mock(live_file).merge(live_session)
        end

        it('sends the label and name source to the live session') { sut.call }
      end

      describe 'another session' do
        before do
          stub(job_file).merge
          stub(live_file).merge
          dont_allow(Dude::Job::StateFile).new(other_path)
        end

        it('sends nothing to a session of another id') { sut.call }
      end
    end

    describe 'moves the transcript' do
      before do
        stub(Dude::Files).mkdir_p
        stub(Dude::Files).symlink
        stub(job_file).merge
        stub(live_file).merge
      end

      context 'when the label has a space' do
        let(:label) { "#{home}/dom/rec  🦁" }
        let(:target) { "#{claude}/projects/-fixture-home-dom-rec  🦁" }

        before { mock(Dude::Files).mv(source, linked) }

        it('moves the transcript to the project dir of the label') { sut.call }
      end

      context 'when the label has a dot' do
        let(:label) { "#{home}/dom/rec.one" }
        let(:target) { "#{claude}/projects/-fixture-home-dom-rec-one" }

        before { mock(Dude::Files).mv(source, linked) }

        it('moves the transcript to the project dir with no dot') { sut.call }
      end

      context 'when the dom is a fork' do
        let(:dom) { 'fig ⑂ feat' }
        let(:label) { "#{home}/dom/fig ⑂ feat" }
        let(:target) { "#{claude}/projects/-fixture-home-dom-fig ⑂ feat" }

        before { mock(Dude::Files).mv(source, linked) }

        it('moves the transcript to the project dir of the label') { sut.call }
      end

      context 'when the dom is a fork and there is no dir' do
        let(:dom) { 'fig ⑂ feat' }
        let(:label) { "#{home}/dom/fig ⑂ feat" }
        let(:target) { "#{claude}/projects/-fixture-home-dom-fig ⑂ feat" }

        before do
          mock(Dude::Files).mv(source, linked)
          dont_allow(Dude::Files).mv(source_dir, "#{target}/#{id}")
        end

        it('moves no dir') { sut.call }
      end
    end
  end

  describe 'with a job id' do
    let(:sut) { described_class.new(dom, name, job: 'pine') }
    let(:pine) { "#{claude}/jobs/pine/state.json" }

    before do
      stub_files
      files[pine] = JSON.generate(state)
      stub(Dude::Files).mkdir_p
      stub(Dude::Files).mv
      stub(Dude::Files).symlink
      stub(job_file).merge
      stub(live_file).merge
      mock(Dude::Job::StateFile).new(pine) { job_file }
    end

    it('reads the state of that job id') { sut.call }
  end

  describe 'a fork already moved' do
    before do
      stub_files
      files[linked] = ''
      files[state_path] = JSON.pretty_generate(state.merge(moved_state))
      files[session_path] = JSON.generate(session.merge(live_session))
      stub(job_file).merge
      stub(live_file).merge
      dont_allow(Dude::Files).mkdir_p
      dont_allow(Dude::Files).mv
      dont_allow(Dude::Files).symlink
    end

    it('moves nothing') { sut.call }
  end

  describe 'a cleared job' do
    before do
      stub_files
      files[state_path] = JSON.pretty_generate(
        state.merge('sessionId' => 'old9', 'resumeSessionId' => id)
      )
      stub(Dude::Files).mkdir_p
      stub(Dude::Files).symlink
      stub(live_file).merge
      mock(Dude::Files).mv(source, linked)
      mock(job_file).merge(moved_state)
    end

    it('moves the log of the session of now, not the first one') { sut.call }
  end

  describe 'with a place' do
    let(:place) { "#{label}/den" }
    let(:placed_state) do
      { 'cwd' => place, 'originCwd' => place, 'linkScanPath' => linked }
    end
    let(:placed_live) { { 'cwd' => place, 'nameSource' => 'user' } }
    let(:sut) { described_class.new(dom, name, place:) }
    let(:target) { "#{claude}/projects/-fixture-home-dom-rec🦁-den" }
    let(:loads) { 0 }

    before do
      stub_files
      stub(Dude::Files).mkdir_p(target)
      stub(Dude::Files).symlink(linked, source)
      stub(job_file).merge(placed_state)
      stub(live_file).merge(placed_live)
      mock(Dude::Files).mv(source, linked)
    end

    it('moves the transcript to the place, not the dom label') { sut.call }
  end

  describe 'two sessions of the id' do
    let(:more_path) { "#{claude}/sessions/19.json" }
    let(:more_file) { Object.new }
    let(:sessions) { [session_path, more_path, other_path] }

    before do
      files[more_path] = JSON.generate(session)
      stub(Dude::Job::StateFile).new(state_path) { job_file }
      mock(Dude::Job::StateFile).new(session_path) { live_file }
      mock(Dude::Job::StateFile).new(more_path) { more_file }
      dont_allow(Dude::Job::StateFile).new(other_path)
      stub(Dude::Files).mkdir_p(target)
      stub(Dude::Files).mv(source, linked)
      stub(Dude::Files).symlink(linked, source)
      stub(job_file).merge(moved_state)
      mock(live_file).merge(live_session)
      mock(more_file).merge(live_session)
    end

    it('updates every session of the id') { sut.call }
  end

  describe 'check' do
    before do
      dont_allow(Dude::Files).mkdir_p
      dont_allow(Dude::Files).mv
      dont_allow(Dude::Files).symlink
      dont_allow(Dude::Job::StateFile).new
    end

    context 'with the transcript in the target' do
      before { files[linked] = '' }

      it('passes') { expect { sut.check }.not_to raise_error }
    end

    context 'with the transcript in another folder' do
      it('passes and moves nothing') { expect { sut.check }.not_to raise_error }
    end

    context 'with a link to the transcript first' do
      let(:transcripts) { ["#{claude}/projects/-link/#{id}.jsonl", source] }

      before { links << transcripts.first }

      it('checks the file, not the link') { expect(sut.check).to eq(source) }
    end

    context 'with no transcript' do
      let(:transcripts) { [] }
      let(:text) { 'no transcript for a1b2' }

      it('raises unknown, writes nothing') { expect { sut.check }.to unknown }

      context 'when it is the fork d1' do
        let(:name) { 'rec ⑂ dew' }
        let(:id) { 'd1' }
        let(:text) { 'no transcript for d1' }

        it('names the fork, writes nothing') { expect { sut.check }.to unknown }
      end
    end
  end

  describe 'unknown job name' do
    let(:name) { 'nobody' }
    let(:text) { 'no dude named nobody' }

    before do
      files[state_path] = JSON.generate(state.merge('name' => 'other'))
      dont_allow(Dude::Job::StateFile).new
    end

    describe 'call' do
      let(:loads) { 2 }

      it('raises unknown and writes nothing') { expect { sut.call }.to unknown }
    end

    describe 'check' do
      it('raises unknown, writes nothing') { expect { sut.check }.to unknown }
    end
  end

  describe 'a job that is off' do
    let(:roster) { { name => {} } }
    let(:text) { 'rec ⑂ fandango is off' }

    before do
      files[state_path] = JSON.generate(state.merge('name' => 'other'))
      dont_allow(Dude::Job::StateFile).new
    end

    describe 'call' do
      let(:loads) { 2 }

      it('raises it is off') { expect { sut.call }.to unknown }
    end

    describe 'check' do
      it('raises it is off') { expect { sut.check }.to unknown }
    end
  end
end
