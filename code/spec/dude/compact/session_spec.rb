require_relative '../../spec_helper'
require_relative '../../../lib/dude/compact/session'

describe Dude::Compact::Session do
  include RR::DSL

  let(:sut) { described_class.new(input) }
  let(:input) { JSON.generate(hook) }
  let(:hook) { { 'transcript_path' => path, 'session_id' => session_id } }
  let(:path) { '/home/zorb/.claude/projects/proj/zorb-session.jsonl' }
  let(:session_id) { 'zorb-session' }
  let(:error) { Dude::Compact::Transcript::Error }
  let(:row) do
    { 'name' => 'frumble', 'sessionId' => session_id, 'cwd' => '/proj' }
  end
  let(:line) { 'riley: ship the parser' }
  let(:agents) { Object.new }
  let(:transcript) { Object.new }
  let(:riley) { Object.new }
  let(:ask) { Object.new }
  let(:chatter) { Object.new }
  let(:compact) { Object.new }
  let(:rows) { [line, 'header', 'Nov 18 7:33 PM blorp'] }
  let(:message) { 'compact error: no transcript' }

  before do
    stub(File).file?(path) { true }
    stub(Dude::Compact::Transcript).new(path: path) { transcript }
    stub(transcript).turns { [ask, chatter] }
    stub(ask).ask? { true }
    stub(chatter).ask? { false }
    stub(Dude::Compact::Agents).new { agents }
    stub(agents).by_session(session_id) { row }
    stub(Dude::Compact::Riley).new('frumble', '/proj') { riley }
    stub(riley).line { line }
    stub(Dude::Compact).new(line, [ask]) { compact }
    stub(compact).call { rows }
    dont_allow(File).write
    dont_allow(IO).write
    dont_allow(File).open
  end

  describe '#call' do
    it 'returns the compact of the calling session' do
      expect(sut.call).to eq(rows)
    end

    context 'when the transcript path is missing' do
      let(:hook) { { 'session_id' => session_id } }

      it 'raises a transcript error' do
        expect { sut.call }.to raise_error(error, message)
      end
    end

    context 'when the transcript path starts with a tilde' do
      let(:tilde) { '~/zorb-session.jsonl' }
      let(:expanded) { File.expand_path(tilde) }
      let(:hook) { { 'transcript_path' => tilde, 'session_id' => session_id } }

      before do
        stub(File).file?(expanded) { true }
        stub(Dude::Compact::Transcript).new(path: expanded) { transcript }
      end

      it 'returns the compact of the expanded transcript' do
        expect(sut.call).to eq(rows)
      end
    end

    context 'when the transcript file is missing' do
      before do
        stub(File).file?(path) { false }
      end

      it 'raises a transcript error' do
        expect { sut.call }.to raise_error(error, message)
      end
    end

    context 'when the input is not JSON' do
      let(:input) { 'not json {{' }

      it 'raises a transcript error' do
        expect { sut.call }.to raise_error(error, message)
      end
    end

    context 'when the input is JSON but not an object' do
      let(:input) { '[]' }

      it 'raises a transcript error' do
        expect { sut.call }.to raise_error(error, message)
      end
    end

    context 'when no session row has the session id' do
      let(:row) { nil }
      let(:line) { nil }

      before do
        dont_allow(Dude::Compact::Riley).new
      end

      it 'returns the compact without a riley' do
        expect(sut.call).to eq(rows)
      end
    end

    context 'when the session row has no name' do
      let(:row) { { 'sessionId' => session_id, 'cwd' => '/proj' } }
      let(:line) { nil }

      before do
        dont_allow(Dude::Compact::Riley).new
      end

      it 'returns the compact without a riley' do
        expect(sut.call).to eq(rows)
      end
    end

    context 'when the session row has no cwd' do
      let(:row) { { 'name' => 'frumble', 'sessionId' => session_id } }
      let(:line) { nil }

      before do
        dont_allow(Dude::Compact::Riley).new
      end

      it 'returns the compact without a riley' do
        expect(sut.call).to eq(rows)
      end
    end
  end
end
