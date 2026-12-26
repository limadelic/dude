require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/birth/transcript_file'

describe Dude::Dudes::Birth::TranscriptFile do
  include RR::DSL

  let(:id) { '1f23195b-1111-4222-8333-444455556666' }
  let(:sut) { described_class.new(id) }
  let(:home) { '/fixture/home' }
  let(:found) { [] }

  before do
    stub(Dir).home { home }
    stub(Dir).glob("#{home}/.claude/projects/*/#{id}.jsonl") { found }
  end

  describe '#exist?' do
    it 'is true when a project folder has the transcript' do
      found << "#{home}/.claude/projects/-fixture-dom-fig/#{id}.jsonl"
      expect(sut.exist?).to be true
    end

    it 'is false when no project folder has the transcript' do
      expect(sut.exist?).to be false
    end
  end
end
