require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/birth/transcript_wait'

describe Dude::Dudes::Birth::TranscriptWait do
  include RR::DSL

  let(:sut) { described_class.new(id) }
  let(:id) { '1f23195b-1111-4222-8333-444455556666' }
  let(:home) { '/fixture/home' }
  let(:pattern) { "#{home}/.claude/projects/*/#{id}.jsonl" }
  let(:path) { "#{home}/.claude/projects/-fixture-dom-fig/#{id}.jsonl" }
  let(:looks) { 100 }
  let(:step) { 0.1 }
  let(:answers) { [] }
  let(:seen) { [] }

  before do
    stub(Dir).home { home }
    stub(Dir).glob(pattern) do
      seen << pattern
      answers.shift || []
    end
    stub(sut).sleep
  end

  describe '#call' do
    it 'is there at once and does not wait' do
      answers << [path]
      dont_allow(sut).sleep
      expect(sut.call).to be true
      expect(seen.size).to eq 1
    end

    it 'is there on a later look after one step' do
      answers.replace([[], [path]])
      mock(sut).sleep(step)
      expect(sut.call).to be true
      expect(seen.size).to eq 2
    end

    it 'is never there and gives up after all the looks' do
      mock(sut).sleep(step).times(looks - 1)
      expect(sut.call).to be false
      expect(seen.size).to eq looks
    end

    it 'is there only at the last look' do
      answers.replace(Array.new(looks - 1) { [] } + [[path]])
      mock(sut).sleep(step).times(looks - 1)
      expect(sut.call).to be true
      expect(seen.size).to eq looks
    end
  end
end
