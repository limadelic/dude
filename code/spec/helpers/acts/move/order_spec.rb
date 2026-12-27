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
    stub(crew).rehome { |_, name| steps << [:rehome] && name }
    stub(crew).move { |dudes| steps << [:move, dudes] }
  end

  def refused
    sut.call
  rescue RuntimeError
    steps
  end

  describe 'mv X' do
    let(:words) { %w[@ reed mv plum] }

    context 'when a fork is off' do
      before { stub(crew).check(['reed']) { raise 'off' } }

      it('writes nothing') { expect(refused).to eq([]) }
    end
  end

  describe 'mv NEW dom X' do
    let(:words) { %w[@ reed mv pine dom plum] }
    let(:all) do
      [[:takeover], [:rename, ['reed'], 'pine'], [:rehome], [:move, ['pine']]]
    end

    context 'when all is good' do
      before { sut.call }

      it('moves the new name after the rename') { expect(steps).to eq(all) }
    end

    context 'when a fork is off' do
      before { stub(crew).check(['reed']) { raise 'off' } }

      it('writes nothing') { expect(refused).to eq([]) }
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
