require_relative '../../spec_helper'
require_relative '../../../lib/dude/dom/move'

describe Dude::Dom::Move do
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
  let(:files) { {} }
  let(:dirs) { [] }
  let(:registry) { Object.new }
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

  before do
    stub(Dir).home { home }
    stub(Dir).glob { |pattern| glob(pattern) }
    stub(File).exist? { |path| files.key?(path) }
    stub(File).directory? { |path| dirs.include?(path) }
    stub(File).symlink? { false }
  end

  before do
    stub(Dude::Transcript::SiloRegistry).new { registry }
    stub(registry).load
    stub(registry).doms { { dom => { 'label' => label } } }
    stub(File).read { |path| files.fetch(path) }
    stub(File).write { |path, content| files[path] = content }
    stub(FileUtils).mkdir_p
    files[source] = ''
    files[state_path] = JSON.pretty_generate(state)
    files[session_path] = JSON.generate(session)
  end

  def glob(pattern)
    found = {
      "#{claude}/jobs/*/state.json" => [state_path],
      "#{claude}/projects/*/#{id}.jsonl" => [source],
      "#{claude}/sessions/*.json" => [session_path]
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

    it 'sets the state cwd and transcript link, keeps the other keys' do
      sut.call
      expect(JSON.parse(files[state_path])).to include(
        'cwd' => label, 'originCwd' => label,
        'state' => 'working', 'linkScanPath' => linked
      )
    end

    it 'keeps a .bak of the state before writing it' do
      sut.call
      expect(files["#{state_path}.bak"]).to eq(JSON.pretty_generate(state))
    end

    it 'keeps the layout of each file, pretty state and compact session' do
      sut.call
      expect([files[state_path], files[session_path]]).to eq(
        [
          JSON.pretty_generate(state.merge(moved_state)),
          JSON.generate(session.merge(live_session))
        ]
      )
    end

    it 'keeps a compact file compact with its trailing newline' do
      files[session_path] = "#{JSON.generate(session)}\n"
      sut.call
      expect(files[session_path]).to eq(
        "#{JSON.generate(session.merge(live_session))}\n"
      )
    end

    it 'sets the live session cwd and nameSource' do
      sut.call
      expect(JSON.parse(files[session_path])).to include(
        'cwd' => label,
        'nameSource' => 'user'
      )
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
  end

  describe 'a fork already moved' do
    before do
      files[linked] = ''
      files[state_path] = JSON.pretty_generate(state.merge(moved_state))
      files[session_path] = JSON.generate(session.merge(live_session))
    end

    it 'moves nothing and writes no backup' do
      dont_allow(FileUtils).mv
      dont_allow(File).symlink
      sut.call
      expect(files.keys.grep(/\.bak\z/)).to be_empty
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
  end
end
