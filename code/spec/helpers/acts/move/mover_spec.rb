require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/helpers/acts/mover'
require_relative '../../../../lib/dude/helpers/move_target'

describe Dude::Helpers::Acts::Mover do
  include RR::DSL

  let(:sut) { described_class.new('plum', registry, **roles) }
  let(:roles) { { jobs: jobs, roster: roster, homes: homes } }
  let(:registry) { Object.new }
  let(:jobs) { Object.new }
  let(:job) { Object.new }
  let(:roster) { Object.new }
  let(:homes) { Object.new }
  let(:wren) { Dude::Helpers::MoveTarget.new('wren', 'w1', 'fig') }
  let(:rows) { { 'wren' => { 'id' => 'w1' } } }
  let(:steps) { [] }

  before do
    stub(registry).roster { rows }
    stub(jobs).new('plum', 'wren') { job }
    stub(job).check { steps << :check }
    stub(job).call { steps << :job }
    stub(roster).move('silos', 'wren', 'plum') { steps << :row }
    stub(homes).move(wren, 'plum') { steps << :home }
  end

  describe '#check' do
    before { sut.check(wren) }

    it('checks the job and moves nothing') { expect(steps).to eq([:check]) }
  end

  describe 'the roles of a real move' do
    let(:roles) { {} }

    before do
      stub(Dude::Dom::Jobs::Move).new('plum', 'wren') { job }
      stub(Dude::Dudes::Roster).new { roster }
      stub(Dude::Dudes::Moves::Relocate::Dom).move { steps << :home }
      sut.move(wren)
    end

    it('has them all') { expect(steps).to eq(%i[job row home]) }
  end

  describe '#move' do
    before { sut.move(wren) }

    it 'moves the job, sets the row, then moves the home' do
      expect(steps).to eq(%i[job row home])
    end

    context 'when the dude is live with no row' do
      let(:rows) { {} }

      it('writes no row') { expect(steps).to eq(%i[job home]) }
    end
  end
end
