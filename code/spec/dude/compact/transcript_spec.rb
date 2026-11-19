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
  let(:matches) { [found] }
  let(:listing) { "#{found}, #{twin}" }

  before do
    mock(Dir).glob(pattern) { matches }
  end

  describe '#find' do
    it 'returns the one log of the session' do
      expect(sut.find).to eq(found)
    end

    context 'when no project folder has a log of the session' do
      let(:matches) { [] }

      it 'raises a compact error naming the session' do
        expect { sut.find }.to raise_error(
          error, 'compact error: no transcript for zorb-session'
        )
      end
    end

    context 'when two project folders have a log of the session' do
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
end
