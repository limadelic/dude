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
  let(:links) { [] }
  let(:transcripts) { [source] }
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
  let(:other_session) { { 'sessionId' => 'zz99', 'cwd' => home } }

  before do
    stub(Dir).home { home }
    stub(Dir).glob { |pattern| glob(pattern) }
    stub(File).exist? { |path| files.key?(path) }
    stub(File).directory? { |path| dirs.include?(path) }
    stub(File).symlink? { |path| links.include?(path) }
  end

  before do
    stub(File).read { |path| files.fetch(path) }
    stub(Dude::Transcript::DudeRegistry).new { registry }
    mock(registry).load.times(loads)
    stub(Dude::Job::StateFile).new(state_path) { job_file }
    stub(Dude::Job::StateFile).new(session_path) { live_file }
  end

  before do
    files[source] = ''
    files[state_path] = JSON.pretty_generate(state)
    files[session_path] = JSON.generate(session)
    files[other_session_path] = JSON.generate(other_session)
  end

  def glob(pattern)
    found = {
      "#{claude}/jobs/*/state.json" => [state_path],
      "#{claude}/projects/*/#{id}.jsonl" => transcripts,
      "#{claude}/sessions/*.json" => [session_path, other_session_path]
    }
    found.fetch(pattern, [])
  end

  describe 'a fork not yet moved' do
    describe 'in order' do
      let(:dirs) { [source_dir] }

      before do
        stub(live_file).merge
        mock(FileUtils).mkdir_p(target).ordered
        mock(FileUtils).mv(source, linked).ordered
        mock(File).symlink(linked, source).ordered
      end

      before do
        mock(FileUtils).mv(source_dir, "#{target}/#{id}").ordered
        mock(File).symlink("#{target}/#{id}", source_dir).ordered
        mock(job_file).merge(moved_state).ordered
      end

      it('makes the folder, moves, links back, then writes the state') { sut.call }
    end

    describe 'saved' do
      let(:dirs) { [source_dir] }

      before do
        stub(FileUtils).mkdir_p
        stub(FileUtils).mv
        stub(File).symlink
      end

      it 'sends the transcript link and label to the job state' do
        stub(live_file).merge
        mock(job_file).merge(moved_state)
        sut.call
      end

      it 'sends the label and user name source to the live session' do
        stub(job_file).merge
        mock(live_file).merge(live_session)
        sut.call
      end

      it 'sends nothing to a session of another id' do
        stub(job_file).merge
        stub(live_file).merge
        dont_allow(Dude::Job::StateFile).new(other_session_path)
        sut.call
      end
    end

    describe 'moves the transcript' do
      before do
        stub(FileUtils).mkdir_p
        stub(File).symlink
        stub(job_file).merge
        stub(live_file).merge
      end

      context 'when the label has a space' do
        let(:label) { "#{home}/dom/rec  🦁" }
        let(:target) { "#{claude}/projects/-fixture-home-dom-rec  🦁" }

        it 'moves the transcript to the project dir of the label' do
          mock(FileUtils).mv(source, linked)
          sut.call
        end
      end

      context 'when the label has a dot' do
        let(:label) { "#{home}/dom/rec.one" }
        let(:target) { "#{claude}/projects/-fixture-home-dom-rec-one" }

        it 'moves the transcript to the project dir with no dot' do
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

        it 'moves no dir' do
          mock(FileUtils).mv(source, linked)
          dont_allow(FileUtils).mv(source_dir, "#{target}/#{id}")
          sut.call
        end
      end
    end
  end

  describe 'with a job id' do
    let(:sut) { described_class.new(dom, name, job: 'pine') }
    let(:pine) { "#{claude}/jobs/pine/state.json" }

    before do
      files[pine] = JSON.generate(state)
      stub(FileUtils).mkdir_p
      stub(FileUtils).mv
      stub(File).symlink
      stub(job_file).merge
      stub(live_file).merge
    end

    it 'reads the state of that job id' do
      mock(Dude::Job::StateFile).new(pine) { job_file }
      sut.call
    end
  end

  describe 'a fork already moved' do
    before do
      files[linked] = ''
      files[state_path] = JSON.pretty_generate(state.merge(moved_state))
      files[session_path] = JSON.generate(session.merge(live_session))
    end

    it 'moves nothing' do
      stub(job_file).merge
      stub(live_file).merge
      dont_allow(FileUtils).mv
      dont_allow(File).symlink
      sut.call
    end
  end

  describe 'check' do
    before do
      dont_allow(FileUtils).mkdir_p
      dont_allow(FileUtils).mv
      dont_allow(File).symlink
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
      let(:text) { 'dom error: no transcript for a1b2' }

      it('raises unknown, writes nothing') do
        expect { sut.check }.to raise_error(Dude::Dom::Unknown, text)
      end
    end
  end

  describe 'unknown job name' do
    let(:name) { 'nobody' }
    let(:text) { 'dom error: no job named nobody' }

    before do
      files[state_path] = JSON.generate(state.merge('name' => 'other'))
      dont_allow(Dude::Job::StateFile).new
    end

    describe 'call' do
      let(:loads) { 2 }

      it('raises unknown and writes nothing') do
        expect { sut.call }.to raise_error(Dude::Dom::Unknown, text)
      end
    end

    describe 'check' do
      it('raises unknown and writes nothing') do
        expect { sut.check }.to raise_error(Dude::Dom::Unknown, text)
      end
    end
  end

  describe 'a job that is off' do
    let(:roster) { { name => {} } }
    let(:text) { 'failed: rec ⑂ fandango is off' }

    before do
      files[state_path] = JSON.generate(state.merge('name' => 'other'))
      dont_allow(Dude::Job::StateFile).new
    end

    describe 'call' do
      let(:loads) { 2 }

      it('raises that it is off and writes nothing') do
        expect { sut.call }.to raise_error(Dude::Dom::Unknown, text)
      end
    end

    describe 'check' do
      it('raises that it is off and writes nothing') do
        expect { sut.check }.to raise_error(Dude::Dom::Unknown, text)
      end
    end
  end
end
