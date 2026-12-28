require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/birth/transcript_file'

describe Dude::Dudes::Birth::TranscriptFile do
  include RR::DSL

  let(:id) { '1f23195b-1111-4222-8333-444455556666' }
  let(:sut) { described_class.new(id) }
  let(:home) { '/fixture/home' }
  let(:found) { [] }

  before do
    stub(env).home { home }
    stub(files).glob("#{home}/.claude/projects/*/#{id}.jsonl") { found }
  end

  describe '#exist?' do
    context 'with the transcript in a project folder' do
      let(:found) { ["#{home}/.claude/projects/fig/#{id}.jsonl"] }

      it('is true when a project has it') { expect(sut.exist?).to be true }
    end

    context 'with no project folder that has it' do
      it('is false when no project has it') { expect(sut.exist?).to be false }
    end
  end
end
