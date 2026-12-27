require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/helpers/acts/move_command'

describe Dude::Helpers::Acts::MoveCommand do
  include RR::DSL

  let(:sut) { described_class.new(words, nil, crew) }
  let(:crew) { Object.new }
  let(:steps) { [] }

  before do
    stub(crew).dudes { ['reed'] }
    stub(crew).open!
    stub(crew).free!
    stub(crew).check
    stub(crew).takeover { steps << [:takeover] }
    stub(crew).rename { |dudes, name| steps << [:rename, dudes, name] }
    stub(crew).rehome { |_, name, _| steps << [:rehome] && name }
    stub(crew).move { |*moved| steps << [:move, *moved] }
  end

  shared_examples 'a refusal' do |text|
    let(:error) { { class: Dude::Refusal, message: text, status: 1 } }
    let(:refusal) { raise_error(an_object_having_attributes(error)) }

    before do
      dont_allow(crew).takeover
      dont_allow(crew).rename
      dont_allow(crew).rehome
      dont_allow(crew).move
    end

    it 'stops with the text, writes nothing and prints nothing' do
      expect { sut.call }.to refusal.and output('').to_stdout
    end
  end

  shared_examples 'a move to' do |dom|
    before do
      mock(crew).open!(dom)
      sut.call
    end

    it('moves the dude') { expect(steps.last).to eq([:move, ['reed'], dom]) }
  end

  shared_examples 'an unknown dom' do |dom|
    before { stub(crew).open!(dom) { raise Dude::Refusal, 'unknown dom' } }

    it_behaves_like 'a refusal', 'failed: unknown dom'
  end

  shared_examples 'a move with a fork that is off' do
    before do
      stub(crew).check(['reed'], 'plum') { raise Dude::Refusal, 'crow is off' }
    end

    it_behaves_like 'a refusal', 'failed: crow is off'
  end

  shared_examples 'a rename to a taken name' do
    before do
      stub(crew).free!(['reed'], 'pine') { raise Dude::Refusal, 'pine is in' }
    end

    it_behaves_like 'a refusal', 'failed: pine is in'
  end

  describe 'mv X' do
    let(:words) { %w[@ reed mv plum] }

    before { stub(crew).known?('plum') { true } }

    it_behaves_like 'a move to', 'plum'
    it_behaves_like 'a move with a fork that is off'
  end

  describe 'mv X with the fork of a dom' do
    let(:words) { %w[@ reed mv fig ⑂ feat] }

    before { stub(crew).known?('fig ⑂ feat') { true } }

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

    it_behaves_like 'a refusal', 'failed: mv needs a name'
  end

  describe 'mv X for everybody' do
    let(:words) { %w[ls mv plum] }

    it_behaves_like(
      'a refusal', 'failed: that means more than one dude: name one'
    )
  end

  describe 'mv NEW dom X' do
    let(:words) { %w[@ reed mv pine dom plum] }
    let(:move) { [:move, ['pine'], 'plum'] }
    let(:all) do
      [[:takeover], [:rename, ['reed'], 'pine'], [:rehome], move]
    end

    it 'moves the new name after the rename' do
      expect { sut.call }.to change { steps }.from([]).to(all)
    end

    it_behaves_like 'an unknown dom', 'plum'
    it_behaves_like 'a move with a fork that is off'
    it_behaves_like 'a rename to a taken name'
  end

  describe 'a plain rename' do
    let(:words) { %w[@ reed mv pine] }

    before { stub(crew).known?('pine') { false } }

    it_behaves_like 'a rename to a taken name'

    context 'when the name is free' do
      before do
        dont_allow(crew).check
        sut.call
      end

      it 'renames, checks no fork and moves nothing' do
        expect(steps).to eq([[:takeover], [:rename, ['reed'], 'pine']])
      end
    end
  end
end
