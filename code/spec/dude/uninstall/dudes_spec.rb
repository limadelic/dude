require_relative '../../spec_helper'
require 'dude/uninstall/dudes'

describe Dude::Uninstall::Dudes do
  include RR::DSL

  let(:sut) { described_class.new(notes, roster, sweep, disk, stay) }
  let(:notes) { [] }
  let(:roster) { Object.new }
  let(:sweep) { Object.new }
  let(:disk) { Object.new }
  let(:stay) { Object.new }
  let(:rows) { { 'ann' => { 'home' => '/h/ann' }, 'bob' => bob } }
  let(:bob) { { 'home' => '/h/bob' } }
  let(:gone) { sut.run }
  let(:linked) { false }
  let(:absent) { [] }
  let(:reasons) { {} }

  before do
    stub(roster).rows { rows }
    stub(disk).linked? { linked }
    stub(disk).absent? { absent.include?(_1) }
    stub(stay).reason(anything, anything, rows) { reasons[[_1, _2]] }
  end

  describe '#run' do
    let(:moves) { { 'ann' => true, 'bob' => true } }
    let(:swept) { rows }

    before do
      moves.each { |name, went| move(name).ordered { went } }
      mock(sweep).run(rows || {}, swept).ordered
      mock(disk).tidy.ordered
      gone
    end

    def move(name) = mock(disk).move(name, "/h/#{name}")

    it 'moves each home, then sweeps, then tidies' do
      expect(gone).to eq(%w[ann bob])
    end

    it('has no note') { expect(notes).to eq([]) }

    context 'when a dude must stay' do
      let(:reasons) { { %w[bob /h/bob] => 'runs now' } }
      let(:moves) { { 'ann' => true } }
      let(:swept) { rows.slice('ann') }

      it('names its home') { expect(notes).to eq(['/h/bob (runs now)']) }

      it('moves and sweeps only the other') { expect(gone).to eq(['ann']) }
    end

    context 'when a home cannot move' do
      let(:moves) { { 'ann' => true, 'bob' => false } }
      let(:swept) { rows.slice('ann') }

      it('names it') { expect(notes).to eq(['/h/bob (cannot move)']) }

      it('keeps its row') { expect(gone).to eq(['ann']) }
    end

    context 'when a home is gone already' do
      let(:absent) { ['/h/bob'] }
      let(:reasons) { { %w[bob /h/bob] => 'not a folder' } }
      let(:moves) { { 'ann' => true } }

      it 'counts it as gone and does not move it' do
        expect(gone).to eq(%w[ann bob])
      end

      it('has no note') { expect(notes).to eq([]) }
    end

    context 'when two rows share a home that is gone' do
      let(:absent) { ['/h/ann'] }
      let(:bob) { { 'home' => '/h/ann' } }
      let(:moves) { {} }

      it('counts both as gone') { expect(gone).to eq(%w[ann bob]) }
    end

    context 'with a row that is no hash' do
      let(:bob) { 1 }
      let(:reasons) { { ['bob', ''] => 'no home' } }
      let(:moves) { { 'ann' => true } }
      let(:swept) { rows.slice('ann') }

      it('has an empty home') { expect(notes).to eq([' (no home)']) }

      context 'with a hash that has no home' do
        let(:bob) { {} }

        it('has one too') { expect(notes).to eq([' (no home)']) }
      end
    end

    context 'with a roster that cannot be read' do
      let(:rows) { nil }
      let(:moves) { {} }
      let(:swept) { {} }

      it('sweeps with no rows') { expect(gone).to eq([]) }
    end
  end

  context 'with no rows' do
    let(:rows) { {} }

    before do
      stub(sweep).run({}, {})
      stub(disk).tidy
      dont_allow(stay).reason
    end

    it('asks nobody who must stay') { expect(gone).to eq([]) }

    context 'with its own stay' do
      let(:sut) { described_class.new(notes, roster, sweep, disk) }

      before { dont_allow(Dude::Uninstall::Live).rows }

      it('does not ask claude') { expect(gone).to eq([]) }
    end
  end

  context 'when the dudes folder is a link' do
    let(:linked) { true }

    before { mock(roster).stop([], []) { ['dude/roster.json'] } }

    it('has nobody gone') { expect(gone).to eq([]) }

    it 'touches nothing' do
      dont_allow(sweep).run
      dont_allow(disk).tidy
      expect(gone).to eq([])
    end

    it 'names it and the roster' do
      expect { gone }.to change { notes }.to(['dudes', 'dude/roster.json'])
    end
  end

  describe '.at' do
    let(:sut) { described_class.at('/h', '/f', '/d', notes) }
    let(:reasons) { { %w[bob /h/bob] => 'runs now' } }

    before do
      stub(Dude::Uninstall::RosterFile).new('/h', '/f') { roster }
      stub(described_class::Disk).new('/h', '/f') { disk }
      stub(described_class::Stay).new { stay }
      stub(described_class::Sweep)
        .new('/h', '/f', '/d', notes, roster) { _4.equal?(notes) && sweep }
      mock(disk).move('ann', '/h/ann') { true }
      mock(sweep).run(rows, rows.slice('ann'))
      mock(disk).tidy
    end

    it('gives the one that went') { expect(gone).to eq(['ann']) }

    it 'tells the caller who stays' do
      expect { gone }.to change { notes }.to(['/h/bob (runs now)'])
    end
  end
end
