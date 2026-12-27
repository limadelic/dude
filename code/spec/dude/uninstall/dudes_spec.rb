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
  let(:moves) { [%w[ann /h/ann], %w[bob /h/bob]] }
  let(:linked) { false }
  let(:absent) { [] }
  let(:reasons) { {} }
  let(:done) { [] }

  before do
    stub(roster).rows { rows }
    stub(roster).stop([], []) { ['dude/roster.json'] }
    stub(sweep).run { |all, gone| done << [all, gone] }
    stub(disk).linked? { linked }
    stub(disk).absent? { absent.include?(_1) }
    stub(disk).move { |name, home| done << [name, home] }
    stub(disk).tidy { done << :tidy }
    stub(stay).reason { |name, home, all| all && reasons[[name, home]] }
  end

  describe '#run' do
    let!(:gone) { sut.run }

    it 'moves each home, then sweeps, then tidies' do
      expect(done).to eq([*moves, [rows, rows], :tidy])
    end

    it('gives the names that went') { expect(gone).to eq(%w[ann bob]) }

    it('has no note') { expect(notes).to eq([]) }

    context 'when a dude must stay' do
      let(:reasons) { { %w[bob /h/bob] => 'runs now' } }

      it('names its home') { expect(notes).to eq(['/h/bob (runs now)']) }

      it('leaves it out of the gone') { expect(gone).to eq(['ann']) }

      it 'does not move it and sweeps only the other' do
        expect(done).to eq([moves[0], [rows, rows.slice('ann')], :tidy])
      end
    end

    context 'when a home is gone already' do
      let(:absent) { ['/h/bob'] }
      let(:reasons) { { %w[bob /h/bob] => 'not a folder' } }

      it('counts it as gone') { expect(gone).to eq(%w[ann bob]) }

      it('has no note') { expect(notes).to eq([]) }

      it 'does not move it' do
        expect(done).to eq([moves[0], [rows, rows], :tidy])
      end
    end

    context 'when two rows share a home that is gone' do
      let(:absent) { ['/h/ann'] }
      let(:bob) { { 'home' => '/h/ann' } }

      it('counts both as gone') { expect(gone).to eq(%w[ann bob]) }
    end

    context 'with a row that is no hash' do
      let(:bob) { 1 }
      let(:reasons) { { ['bob', ''] => 'no home' } }

      it('has an empty home') { expect(notes).to eq([' (no home)']) }
    end

    context 'with a roster that cannot be read' do
      let(:rows) { nil }

      it('sweeps with no rows') { expect(done).to eq([[{}, {}], :tidy]) }
    end

    context 'when the dudes folder is a link' do
      let(:linked) { true }

      it('touches nothing') { expect(done).to eq([]) }

      it('has nobody gone') { expect(gone).to eq([]) }

      it 'names it and the roster' do
        expect(notes).to eq(['dudes', 'dude/roster.json'])
      end
    end
  end

  context 'when a home cannot move' do
    before do
      stub(disk).move { |name, _| name == 'ann' }
      sut.run
    end

    it('names it') { expect(notes).to eq(['/h/bob (cannot move)']) }

    it 'keeps its row' do
      expect(done).to eq([[rows, rows.slice('ann')], :tidy])
    end
  end

  describe '.at' do
    let(:sut) { described_class.at('/h', '/f', '/d', notes) }
    let(:linked) { true }

    before do
      stub(Dude::Uninstall::RosterFile).new('/h', '/f') { roster }
      stub(described_class::Disk).new('/h', '/f') { disk }
      stub(described_class::Stay).new { stay }
      stub(described_class::Sweep)
        .new('/h', '/f', '/d', notes, roster) { sweep }
    end

    it 'stops at a dudes folder that is a link' do
      expect(sut.run).to eq([])
    end

    context 'with a dude that goes and one that stays' do
      let(:linked) { false }
      let(:reasons) { { %w[bob /h/bob] => 'runs now' } }

      it('gives the one that went') { expect(sut.run).to eq(['ann']) }
    end
  end
end
