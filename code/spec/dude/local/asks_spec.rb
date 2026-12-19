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
  let(:text) { 'ship the parser' }
  let(:word) do
    {
      time: '2026-11-18T14:03:00.000Z', text: text,
      source: 'queued', uuid: 'queued-uuid'
    }
  end
  let(:older_word) do
    {
      time: '2026-11-18T14:02:00.000Z', text: 'older words',
      source: 'typed', uuid: 'older-uuid'
    }
  end
  let(:words_read) { [word] }
  let(:ask_time) { Time.utc(2026, 11, 18, 14, 3) }
  let(:ask) { asked(text) }
  let(:shown) { ask }
  let(:asks) { [shown].compact }
  let(:paste) { '<pasted_content>long</pasted_content>' }
  let(:long_paste) { "<pasted_content>#{'x' * 12_000}</pasted_content>" }
  let(:words) { Object.new }
  let(:merge) { Object.new }
  let(:given) { false }
  let(:agents) { Object.new }
  let(:resolver) { Object.new }
  let(:riley) { Object.new }
  let(:clean) { Object.new }
  let(:restore) { Object.new }

  def asked(words)
    Dude::Local::Asks::Ask.new(ask_time, words, 'queued-uuid')
  end

  before do
    stub(File).file?(path) { true }
    stub(Dude::Local::Words).new(path) { words }
    stub(words).call { words_read }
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

    context 'when the merge order gave the ask with a paste' do
      let(:text) { "#{paste} after words" }
      let(:given) { true }

      before do
        dont_allow(Dude::Local::Restore).new(riley, asks, clean, local)
        stub(Dude::Local::Restore).new(riley, [], clean, local) { restore }
      end

      it 'restores without the new word' do
        expect(sut.call).to eq(rows.join("\n"))
      end
    end

    context 'when the ask has a paste with words after it' do
      let(:text) { "#{paste} after words" }
      let(:shown) { asked('[paste] after words') }

      it 'restores the ask with the paste marked' do
        expect(sut.call).to eq(rows.join("\n"))
      end
    end

    context 'when the ask has two pastes' do
      let(:text) { "#{paste} and #{paste}" }
      let(:shown) { asked('[paste] and [paste]') }

      it 'marks each paste' do
        expect(sut.call).to eq(rows.join("\n"))
      end
    end

    context 'when the paste tag has attributes' do
      let(:text) { '<pasted_content id="3">long</pasted_content>' }
      let(:shown) { asked('[paste]') }

      it 'marks the paste' do
        expect(sut.call).to eq(rows.join("\n"))
      end
    end

    context 'when the ask is an image tag alone' do
      let(:text) { '[Image #1]' }
      let(:shown) { nil }

      it 'restores no ask' do
        expect(sut.call).to eq(rows.join("\n"))
      end
    end

    context 'when the ask has an image tag with words' do
      let(:text) { 'look [Image #1] here' }
      let(:shown) { asked('look here') }

      it 'restores the words without the tag' do
        expect(sut.call).to eq(rows.join("\n"))
      end
    end

    context 'when a long paste comes after an older word' do
      let(:text) { "#{long_paste} after words" }
      let(:words_read) { [older_word, word] }
      let(:older_time) { Time.utc(2026, 11, 18, 14, 2) }
      let(:older_ask) do
        Dude::Local::Asks::Ask.new(older_time, 'older words', 'older-uuid')
      end
      let(:shown) { asked('[paste] after words') }
      let(:asks) { [older_ask, shown] }

      before do
        stub(merge).given?(older_ask) { false }
      end

      it 'restores the older word beside the marked paste' do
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
