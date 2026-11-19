require_relative '../../spec_helper'
require_relative '../../../lib/dude/compact/transcript'

describe Dude::Compact::Transcript do
  include RR::DSL

  let(:sut) { described_class.new(session_id, root: root) }
  let(:session_id) { 'zorb-session' }
  let(:root) { '/fake/projects' }
  let(:pattern) { "#{root}/*/#{session_id}.jsonl" }
  let(:error) { Dude::Compact::Transcript::Error }
  let(:found) { '/fake/projects/blorp/zorb-session.jsonl' }
  let(:twin) { '/fake/projects/twin/zorb-session.jsonl' }
  let(:third) { '/fake/projects/third/zorb-session.jsonl' }
  let(:real) { '/real/projects/zorb-session.jsonl' }
  let(:matches) { [found] }
  let(:realpaths) { matches.to_h { |path| [path, path] } }
  let(:listing) { "#{found}, #{twin}" }

  before do
    stub(Dir).glob(pattern) { matches }
    stub(File).realpath { |path| realpaths.fetch(path) }
  end

  describe '#find' do
    it 'returns the one log of the session' do
      expect(sut.find).to eq(found)
    end

    context 'when the log is reached through symlinks' do
      let(:matches) { [found, twin, third] }
      let(:realpaths) { { found => real, twin => real, third => real } }

      it 'returns the one real file behind the links' do
        expect(sut.find).to eq(real)
      end
    end

    context 'when no project folder has a log of the session' do
      let(:matches) { [] }

      it 'raises a compact error naming the session' do
        expect { sut.find }.to raise_error(
          error, 'compact error: no transcript for zorb-session'
        )
      end
    end

    context 'when two different real logs have the session' do
      let(:matches) { [found, twin] }

      it 'raises a compact error listing both logs' do
        expect { sut.find }.to raise_error(
          error, "compact error: two transcripts for zorb-session: #{listing}"
        )
      end
    end

    context 'when the projects root is injected' do
      let(:root) { '/elsewhere/projects' }

      it 'finds the log under that root' do
        expect(sut.find).to eq(found)
      end
    end

    context 'when the log is given by path' do
      let(:sut) { described_class.new(path: hook_path) }
      let(:hook_path) { '/hook/zorb-session.jsonl' }
      let(:matches) { [] }

      it 'returns that path without a search' do
        expect(sut.find).to eq(hook_path)
      end
    end

    context 'when no projects root is given' do
      let(:sut) { described_class.new(session_id) }
      let(:pattern) { '/home/zorb/.claude/projects/*/zorb-session.jsonl' }

      before do
        expect(Dir).to receive(:home).and_return('/home/zorb')
      end

      it 'finds the log under the home projects folder' do
        expect(sut.find).to eq(found)
      end
    end
  end

  describe '#turns' do
    let(:entry) do
      {
        'type' => 'user', 'timestamp' => '2026-11-18T14:03:00Z',
        'message' => { 'content' => 'ship the parser' }
      }
    end
    let(:lines) { [JSON.generate(entry)] }

    before do
      stub(File).foreach(found) { lines }
    end

    it 'returns the asks of the log' do
      expect(sut.turns.map(&:text)).to eq(['ship the parser'])
    end

    it 'reads the log one line at a time' do
      mock(File).foreach(found) { lines }
      dont_allow(File).read

      expect(sut.turns.size).to eq(1)
    end

    context 'when the log holds chatter' do
      let(:lines) { [JSON.generate(reply), JSON.generate(entry)] }
      let(:reply) do
        { 'type' => 'assistant', 'message' => { 'content' => 'done' } }
      end

      it 'keeps only the asks' do
        expect(sut.turns.map(&:text)).to eq(['ship the parser'])
      end
    end

    context 'when the log is given by path' do
      let(:sut) { described_class.new(path: hook_path) }
      let(:hook_path) { '/hook/zorb-session.jsonl' }

      before do
        stub(File).foreach(hook_path) { lines }
      end

      it 'returns the asks of that log' do
        expect(sut.turns.map(&:text)).to eq(['ship the parser'])
      end
    end

    context 'when the last line is cut short' do
      let(:lines) { [JSON.generate(entry), '{"type":"us'] }

      it 'skips the cut line' do
        expect(sut.turns.size).to eq(1)
      end
    end
  end
end
