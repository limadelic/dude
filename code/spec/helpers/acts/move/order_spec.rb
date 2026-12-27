require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/helpers/acts/move_command'

describe Dude::Helpers::Acts::MoveCommand do
  include RR::DSL

  let(:sut) { described_class.new(words, nil, crew) }
  let(:crew) { Object.new }
  let(:known) { true }
  let(:steps) { [] }

  before do
    stub(crew).dudes { ['reed'] }
    stub(crew).known? { known }
    stub(crew).open!
    stub(crew).free!
    stub(crew).check
    stub(crew).takeover { steps << [:takeover] }
    stub(crew).rename { |dudes, name| steps << [:rename, dudes, name] }
    stub(crew).rehome { |_, name, _| steps << [:rehome] && name }
    stub(crew).move { |*moved| steps << [:move, *moved] }
  end

  def refused
    sut.call
  rescue RuntimeError, SystemExit
    steps
  end

  describe 'mv X' do
    let(:words) { %w[@ reed mv plum] }

    context 'when a fork is off' do
      before { stub(crew).check(['reed'], 'plum') { raise 'off' } }

      it('writes nothing') { expect(refused).to eq([]) }

      it('prints nothing') { expect { refused }.not_to output.to_stdout }
    end
  end

  shared_examples 'a move to' do |dom|
    before do
      mock(crew).open!(dom)
      sut.call
    end

    it('moves the dude') { expect(steps.last).to eq([:move, ['reed'], dom]) }
  end

  describe 'mv X with the fork of a dom' do
    let(:words) { %w[@ reed mv fig ⑂ feat] }

    it_behaves_like 'a move to', 'fig ⑂ feat'
  end

  describe 'mv dom X' do
    let(:words) { %w[@ reed mv dom fig] }

    it_behaves_like 'a move to', 'fig'
  end

  describe 'mv dom X fork Y' do
    let(:words) { %w[@ reed mv dom fig fork feat] }

    it_behaves_like 'a move to', 'fig ⑂ feat'
  end

  shared_examples 'an unknown dom' do |dom|
    let(:known) { false }

    before { stub(crew).open!(dom) { raise 'unknown dom' } }

    it('stops') { expect { sut.call }.to raise_error('unknown dom') }

    it('moves and renames nothing') { expect(refused).to eq([]) }
  end

  describe 'mv dom X with an unknown dom' do
    let(:words) { %w[@ reed mv dom gecko] }

    it_behaves_like 'an unknown dom', 'gecko'
  end

  describe 'mv dom with no dom after it' do
    let(:words) { %w[@ reed mv dom] }

    it_behaves_like 'an unknown dom', ''
  end

  describe 'mv X without a filter' do
    let(:words) { %w[mv plum] }
    let(:error) { 'failed: mv needs a name' }

    it 'needs a name' do
      expect { sut.call }.to raise_error(SystemExit, error)
    end

    it('moves nothing') { expect(refused).to eq([]) }
  end

  describe 'mv X for everybody' do
    let(:words) { %w[ls mv plum] }
    let(:error) { /more than one dude/ }

    it 'refuses it' do
      expect { sut.call }.to raise_error(SystemExit, error)
    end

    it('moves nothing') { expect(refused).to eq([]) }
  end

  describe 'mv NEW dom X' do
    let(:words) { %w[@ reed mv pine dom plum] }
    let(:move) { [:move, ['pine'], 'plum'] }
    let(:all) do
      [[:takeover], [:rename, ['reed'], 'pine'], [:rehome], move]
    end

    context 'when all is good' do
      before { sut.call }

      it('moves the new name after the rename') { expect(steps).to eq(all) }
    end

    context 'when a fork is off' do
      before { stub(crew).check(['reed'], 'plum') { raise 'off' } }

      it('writes nothing') { expect(refused).to eq([]) }

      it('prints nothing') { expect { refused }.not_to output.to_stdout }
    end

    context 'when the new name is taken' do
      before { stub(crew).free!(['reed'], 'pine') { raise 'off' } }

      it('writes nothing') { expect(refused).to eq([]) }
    end
  end

  describe 'a plain rename' do
    let(:words) { %w[@ reed mv pine] }
    let(:known) { false }

    before do
      dont_allow(crew).check
      sut.call
    end

    it 'renames, checks no fork and moves nothing' do
      expect(steps).to eq([[:takeover], [:rename, ['reed'], 'pine']])
    end
  end
end
