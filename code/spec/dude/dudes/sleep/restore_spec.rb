require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/sleep/restore'

describe Dude::Dudes::Sleep::Restore do
  include RR::DSL

  let(:sut) { described_class.new('robin', job, parked) }
  let(:parked) { Object.new }
  let(:job) { '1a2b3c4d' }
  let(:row) { { 'id' => '5e6f7a8b', 'color' => 'green' } }
  let(:keep) { Object.new }

  before do
    stub(Dir).home { '/fixture' }
    stub(parked).read { { 'robin' => row } }
  end

  context 'when the state file is there' do
    before do
      stub(Dude::Dudes::Sleep::Run::Keep).new(anything) { keep }
      stub(keep).restore
    end

    it 'restores the keys and forgets the parked row' do
      mock(keep).restore(row)
      mock(parked).forget('robin')
      sut.call
    end
  end

  context 'when the job has no state file' do
    it 'raises that the job has no state and keeps the parked row' do
      dont_allow(parked).forget
      expect { sut.call }.to raise_error(
        Dude::Dudes::Claude::Failed, "no state for job #{job}"
      )
    end
  end
end
