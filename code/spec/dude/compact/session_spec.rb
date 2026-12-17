require_relative '../../spec_helper'
require_relative '../../../lib/dude/compact/session'

describe Dude::Compact::Session do
  include RR::DSL

  let(:sut) { described_class.new(input, override) }
  let(:override) { nil }
  let(:input) { JSON.generate(hook) }
  let(:hook) { { 'transcript_path' => path, 'session_id' => session_id } }
  let(:path) { '/home/zorb/.claude/projects/proj/zorb-session.jsonl' }
  let(:clean_path) do
    '/home/zorb/.claude/projects/proj/zorb-session.clean.json'
  end
  let(:session_id) { 'zorb-session' }
  let(:error) { Dude::Compact::Transcript::Error }
  let(:name) { 'frumble' }
  let(:cwd) { '/proj' }
  let(:row) { { 'name' => name, 'sessionId' => session_id, 'cwd' => cwd } }
  let(:line) { 'riley: ship the parser' }
  let(:local) { '/proj/CLAUDE.local.md' }
  let(:block) { 'Your local: /proj/CLAUDE.local.md.' }
  let(:agents) { Object.new }
  let(:transcript) { Object.new }
  let(:riley) { Object.new }
  let(:resolver) { Object.new }
  let(:ask) { Object.new }
  let(:compact) { Object.new }
  let(:clean) { Object.new }
  let(:rows) { [line, 'header', 'Nov 18 7:33 PM blorp'] }
  let(:message) { 'compact error: no transcript' }

  before do
    stub(File).file?(path) { true }
    stub(Dude::Compact::Transcript).new(path: path) { transcript }
    stub(transcript).asks { [ask] }
    stub(Dude::Compact::Agents).new { agents }
    stub(agents).by_session(session_id) { row }
    stub(Dude::Compact::Riley).new(local) { riley }
    stub(riley).line { line }
    stub(Dude::Local::Resolver).new({ 'session_id' => session_id, 'cwd' => cwd }, anything) { resolver }
    stub(resolver).path { local }
    stub(Dude::Compact::Clean).new(clean_path, local, anything) { clean }
    stub(Dude::Compact).block(session_id, cwd) { block }
    stub(Dude::Compact).new(riley, [ask], clean, local, block) { compact }
    stub(compact).call { rows }
    dont_allow(File).write
    dont_allow(IO).write
    dont_allow(File).open
  end

  shared_examples 'a session without a local' do
    let(:local) { nil }
    let(:block) { nil }

    it 'returns the compact without a riley' do
      expect(sut.call).to eq(rows)
    end
  end

  shared_examples 'a session that cleans its resolved local' do
    it 'cleans with the local the resolver finds' do
      mock(Dude::Compact::Clean).new(clean_path, local, anything) { clean }
      sut.call
    end
  end

  shared_examples 'a session that raises a transcript error' do
    it 'raises a transcript error' do
      expect { sut.call }.to raise_error(error, message)
    end
  end

  describe '#call' do
    it 'returns the compact of the calling session' do
      expect(sut.call).to eq(rows)
    end

    context 'when a local is given' do
      let(:override) { '/zorb/local.md' }
      let(:local) { override }

      before do
        dont_allow(Dude::Local::Resolver).new
      end

      it 'cleans with the given local' do
        mock(Dude::Compact::Clean).new(clean_path, override, anything) { clean }
        sut.call
      end
    end

    context 'when the session is an idol' do
      let(:name) { 'sonos' }
      let(:cwd) { '/rec' }
      let(:local) { '/rec/.claude/silos/sonos/CLAUDE.local.md' }

      it_behaves_like 'a session that cleans its resolved local'
    end

    context 'when the session is a dom home' do
      let(:name) { 'rec' }
      let(:cwd) { '/rec' }
      let(:local) { '/rec/CLAUDE.local.md' }

      it_behaves_like 'a session that cleans its resolved local'
    end

    context 'when the session is an idol fork' do
      let(:name) { 'rec.kent ⑂ fandango' }
      let(:cwd) { '/rec' }
      let(:local) { '/rec/.claude/silos/kent/CLAUDE.local.fandango.md' }

      it_behaves_like 'a session that cleans its resolved local'
    end

    context 'when the transcript path is missing' do
      let(:hook) { { 'session_id' => session_id } }

      it_behaves_like 'a session that raises a transcript error'
    end

    context 'when the transcript path starts with a tilde' do
      let(:tilde) { '~/zorb-session.jsonl' }
      let(:expanded) { File.expand_path(tilde) }
      let(:hook) { { 'transcript_path' => tilde, 'session_id' => session_id } }

      before do
        stub(File).file?(expanded) { true }
        stub(Dude::Compact::Transcript).new(path: expanded) { transcript }
        stub(Dude::Compact::Clean).new(File.expand_path('~/zorb-session.clean.json'), local, anything) { clean }
      end

      it 'returns the compact of the expanded transcript' do
        expect(sut.call).to eq(rows)
      end
    end

    context 'when the transcript file is missing' do
      before do
        stub(File).file?(path) { false }
      end

      it_behaves_like 'a session that raises a transcript error'
    end

    context 'when the input is not JSON' do
      let(:input) { 'not json {{' }

      it_behaves_like 'a session that raises a transcript error'
    end

    context 'when the input is JSON but not an object' do
      let(:input) { '[]' }

      it_behaves_like 'a session that raises a transcript error'
    end

    context 'when no session row has the session id' do
      let(:row) { nil }
      let(:line) { nil }

      it_behaves_like 'a session without a local'
    end

    context 'when the session row has no name' do
      let(:row) { { 'sessionId' => session_id, 'cwd' => '/proj' } }
      let(:line) { nil }

      it_behaves_like 'a session without a local'
    end

    context 'when the session row has no cwd' do
      let(:row) { { 'name' => 'frumble', 'sessionId' => session_id } }
      let(:line) { nil }

      it_behaves_like 'a session without a local'
    end
  end
end
