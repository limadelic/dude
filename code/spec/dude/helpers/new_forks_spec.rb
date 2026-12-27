require_relative '../../spec_helper'
require_relative '../../../lib/dude/helpers/new_forks'

describe Dude::Helpers::NewForks do
  include RR::DSL

  let(:sut) { build(agents:, roster:, parked:) }

  def build(**args) = described_class.new(dudes, 'feat', registry, **args)
  let(:dudes) { [dude] }
  let(:dude) { Object.new }
  let(:agents) { Object.new }
  let(:roster) { Object.new }
  let(:parked) { Object.new }
  let(:registry) { Object.new }
  let(:name) { 'oak' }
  let(:oak) { { 'id' => 'o1', 'type' => 'core', 'dom' => 'plum' } }
  let(:rows) { { 'oak' => oak } }
  let(:made) { "made: oak ⑂ feat\n" }
  let(:taken) { "failed: oak ⑂ feat is there already\n" }
  let(:refused) { "failed: oak ⑂ live is a fork\n" }
  let(:gone) { { 'parent' => 'oak', 'fork' => 'gone', 'removed' => true } }
  let(:removed) { [] }
  let(:live) { [] }
  let(:parked_rows) { {} }
  let(:fork_row) { { 'dom' => 'plum', 'parent' => 'oak', 'fork' => 'feat' } }
  let(:dom) { 'plum' }

  before do
    stub(dude).name { name }
    stub(dude).dom { dom }
    stub(registry).roster { rows }
    stub(registry).removed { removed }
    stub(parked).read { parked_rows }
    mock(agents).rows('--all') { live }
  end

  context 'when the dude is free to fork' do
    before { mock(roster).add('silos', 'oak ⑂ feat', fork_row) }

    it('adds the fork row to the silos') { sut.call }
    it('prints the made line') { expect { sut.call }.to output(made).to_stdout }
    it('reports no failure') { expect(sut.call).to eq [] }
  end

  context 'when the set holds two free dudes' do
    let(:dudes) { [dude, elm] }
    let(:elm) { Object.new }
    let(:both) { "made: oak ⑂ feat\nmade: elm ⑂ feat\n" }

    before do
      stub(elm).name { 'elm' }
      stub(elm).dom { 'plum' }
      mock(roster).add('silos', 'oak ⑂ feat', fork_row)
      mock(roster).add('silos', 'elm ⑂ feat', fork_row.merge('parent' => 'elm'))
    end

    it('prints both lines') { expect { sut.call }.to output(both).to_stdout }
  end

  context 'when the dude has a removed fork' do
    let(:rows) do
      {
        'oak' => oak,
        'oak ⑂ gone' => gone
      }
    end

    before { mock(roster).add('silos', 'oak ⑂ feat', fork_row) }

    it('forks the dude anyway') { expect(sut.call).to eq [] }
  end

  context 'when the dude is a fork' do
    let(:name) { 'oak ⑂ live' }
    let(:rows) do
      {
        'oak ⑂ live' => { 'id' => 'l1', 'parent' => 'oak', 'fork' => 'live' }
      }
    end

    before { dont_allow(roster).add }

    it('refuses it') { expect { sut.call }.to output(refused).to_stderr }

    it('reports the fork as failed') { expect(sut.call).to eq [dude] }
  end

  context 'when the fork name is taken by a live dude' do
    let(:live) { [{ 'name' => 'oak ⑂ feat' }] }

    before { dont_allow(roster).add }

    it('says it is taken') { expect { sut.call }.to output(taken).to_stderr }

    it('reports the dude as failed') { expect(sut.call).to eq [dude] }
  end

  context 'when the dude has no dom' do
    let(:dom) { nil }
    let(:bare_row) { { 'parent' => 'oak', 'fork' => 'feat' } }

    before { mock(roster).add('silos', 'oak ⑂ feat', bare_row) }

    it('writes the fork row with no dom key') { sut.call }
  end

  context 'when the agents are not given' do
    before { mock(Dude::Loops::Agents).new { agents } }

    it('reads the live rows of the default agents') { build(roster:, parked:) }
  end

  context 'when the roster is not given' do
    before { mock(Dude::Dudes::Roster).new { roster } }

    it('takes the default roster') { build(agents:, parked:) }
  end

  context 'when the parked dudes are not given' do
    before { mock(Dude::Dudes::Sleep::Parked).new { parked } }

    it('takes the default parked dudes') { build(agents:, roster:) }
  end

  context 'when the fork name is parked' do
    let(:parked_rows) { { 'oak ⑂ feat' => {} } }

    before { dont_allow(roster).add }

    it('reports the dude as failed') { expect(sut.call).to eq [dude] }
  end
end
