require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/sleep/restore'

describe Dude::Dudes::Sleep::Restore do
  include RR::DSL

  let(:sut) { described_class.new('robin', job, parked) }
  let(:parked) { Object.new }
  let(:job) { '1a2b3c4d' }
  let(:row) { { 'id' => '5e6f7a8b', 'color' => 'green', 'job' => '5e6f7a8b' } }
  let(:keep) { Object.new }
  let(:scratch) { Object.new }
  let(:state_path) { '/fixture/.claude/jobs/1a2b3c4d/state.json' }

  before do
    stub(Dir).home { '/fixture' }
    stub(parked).read { { 'robin' => row } }
  end

  context 'when the state file is there' do
    before do
      mock(Dude::Dudes::Sleep::Run::Keep).new(state_path) { keep }
      stub(keep).restore
      stub(Dude::Dudes::Sleep::Scratch).new(anything) { scratch }
      stub(scratch).restore
      mock(keep).restore(row)
      mock(parked).forget('robin') { :forgot }
    end

    it('restores the keys into the job and forgets the parked row') do
      expect(sut.call).to be(:forgot)
    end
  end

  context 'when the parked row has a job whose scratch folder waits' do
    before do
      stub(Dude::Dudes::Sleep::Run::Keep).new { keep }
      stub(keep).restore
      mock(Dude::Dudes::Sleep::Scratch).new('5e6f7a8b') { scratch }
      mock(scratch).restore(job)
      mock(parked).forget('robin') { :forgot }
    end

    it('restores the scratch folder into the job, then forgets the row') do
      expect(sut.call).to be(:forgot)
    end
  end

  context 'when the job has no state file' do
    let(:message) { "no state for job #{job}" }

    before { dont_allow(parked).forget }

    it('raises that the job has no state and keeps the parked row') do
      expect { sut.call }.to raise_error(Dude::Dudes::Claude::Failed, message)
    end
  end
end
