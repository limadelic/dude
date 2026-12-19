require_relative '../../spec_helper'
require_relative '../../../lib/dude/local/asks'

describe Dude::Local::Asks do
  include RR::DSL

  let(:sut) { described_class.new(input, claude) }
  let(:claude) { '/home/zorb/.claude' }
  let(:session_id) { 'zorb-session' }
  let(:cwd) { '/proj' }
  let(:path) { '/home/zorb/.claude/projects/proj/zorb-session.jsonl' }
  let(:input) do
    { 'session_id' => session_id, 'cwd' => cwd, 'transcript_path' => path }
  end
  let(:clean_path) do
    '/home/zorb/.claude/projects/proj/zorb-session.clean.json'
  end
  let(:local) { '/proj/CLAUDE.local.md' }
  let(:row) { { 'name' => 'frumble', 'sessionId' => session_id, 'cwd' => cwd } }
  let(:block) { 'Your local: /proj/CLAUDE.local.md.' }
  let(:rows) { [block, 'riley: ship the parser', 'header', 'blorp'] }
  let(:ask) { Object.new }
  let(:ask_time) { Time.utc(2026, 11, 18, 14, 3) }
  let(:asks) { [ask] }
  let(:merge) { Object.new }
  let(:fresh) { [] }
  let(:transcript) { Object.new }
  let(:agents) { Object.new }
  let(:resolver) { Object.new }
  let(:riley) { Object.new }
  let(:clean) { Object.new }
  let(:restore) { Object.new }

  before do
    stub(File).file?(path) { true }
    stub(Dude::Local::Transcript).new(path: path) { transcript }
    stub(transcript).asks { asks }
    stub(ask).time { ask_time }
    stub(Dude::Local::Merge).new(path) { merge }
    stub(merge).fresh_times { fresh }
    stub(Dude::Local::Agents).new { agents }
    stub(agents).by_session(session_id) { row }
    stub(Dude::Local::Resolver).new(input, claude) { resolver }
    stub(resolver).path { local }
    stub(Dude::Local::Riley).new(local) { riley }
    stub(Dude::Local::Clean).new(clean_path, local, anything) { clean }
    stub(Dude::Local::Restore).new(riley, asks, clean, local) { restore }
    stub(restore).call { rows }
  end

  describe '#call' do
    it 'prints the restore lines joined one per line' do
      expect(sut.call).to eq(rows.join("\n"))
    end

    context 'when the ask is a new word' do
      let(:fresh) { [ask_time] }

      before do
        dont_allow(Dude::Local::Restore).new(riley, asks, clean, local)
        stub(Dude::Local::Restore).new(riley, [], clean, local) { restore }
      end

      it 'restores without the new word' do
        expect(sut.call).to eq(rows.join("\n"))
      end
    end

    context 'when the session has no transcript' do
      let(:input) { { 'session_id' => session_id, 'cwd' => cwd } }

      before do
        dont_allow(Dude::Local::Transcript).new
        dont_allow(Dude::Local::Clean).new
      end

      it 'prints nothing' do
        expect(sut.call).to be_nil
      end
    end
  end
end
