require_relative '../../spec_helper'
require_relative '../../../lib/dude/local/asks'

describe Dude::Local::Asks do
  include RR::DSL

  let(:sut) { described_class.new(input, claude, merge) }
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
  let(:word) do
    {
      time: '2026-11-18T14:03:00.000Z', text: 'ship the parser',
      source: 'queued', uuid: 'queued-uuid'
    }
  end
  let(:ask_time) { Time.utc(2026, 11, 18, 14, 3) }
  let(:ask) do
    Dude::Local::Asks::Ask.new(ask_time, 'ship the parser', 'queued-uuid')
  end
  let(:asks) { [ask] }
  let(:words) { Object.new }
  let(:merge) { Object.new }
  let(:given) { false }
  let(:agents) { Object.new }
  let(:resolver) { Object.new }
  let(:riley) { Object.new }
  let(:clean) { Object.new }
  let(:restore) { Object.new }

  before do
    stub(File).file?(path) { true }
    stub(Dude::Local::Words).new(path) { words }
    stub(words).call { [word] }
    stub(merge).given?(ask) { given }
    stub(Dude::Local::Agents).new { agents }
    stub(agents).by_session(session_id) { row }
    stub(Dude::Local::Resolver).new(input, claude) { resolver }
    stub(resolver).path { local }
    stub(Dude::Local::Riley).new(local) { riley }
    stub(Dude::Local::Clean).new(clean_path, anything) { clean }
    stub(Dude::Local::Restore).new(riley, asks, clean, local) { restore }
    stub(restore).call { rows }
  end

  describe '#call' do
    it 'prints the restore lines joined one per line' do
      expect(sut.call).to eq(rows.join("\n"))
    end

    context 'when the merge order gave the ask' do
      let(:given) { true }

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
        dont_allow(Dude::Local::Words).new
        dont_allow(Dude::Local::Clean).new
      end

      it 'prints nothing' do
        expect(sut.call).to be_nil
      end
    end
  end
end
