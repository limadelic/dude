require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/helpers/acts/move_command'

describe Dude::Helpers::Acts::MoveCommand do
  include RR::DSL

  let(:sut) { described_class.new(words, nil, crew) }
  let(:crew) { Object.new }

  before do
    stub(crew).dudes { ['reed'] }
    stub(crew).open!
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
      mock(crew).check(['reed'], dom)
      mock(crew).takeover.ordered
      mock(crew).move(['reed'], dom).ordered
    end

    it('moves the dude') { sut.call }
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

    it_behaves_like 'an unknown dom', 'plum'

    context 'when the fork is off' do
      before { stub(crew).free! }

      it_behaves_like 'a move with a fork that is off'
    end

    it_behaves_like 'a rename to a taken name'

    context 'when the name is free' do
      before do
        stub(crew).free!
        mock(crew).check(['reed'], 'plum')
        mock(crew).takeover.ordered
        mock(crew).rename(['reed'], 'pine').ordered
        mock(crew).rehome('reed', 'pine', 'plum') { 'pine' }.ordered
        mock(crew).move(['pine'], 'plum').ordered
      end

      it('moves the new name after the rename') { sut.call }
    end
  end

  describe 'mv two words with no dom after them' do
    let(:words) { %w[@ reed pine dom] }

    before do
      stub(crew).known?('pine dom') { false }
      dont_allow(crew).open!
      dont_allow(crew).move
    end

    it 'stops with the usage line' do
      expect { sut.call }.to raise_error(SystemExit)
    end
  end

  describe 'mv four words with dom in the second place' do
    let(:words) { %w[@ reed pine dom plum extra] }

    before do
      stub(crew).known?('pine dom plum extra') { false }
      dont_allow(crew).open!
      dont_allow(crew).move
    end

    it 'stops with the usage line' do
      expect { sut.call }.to raise_error(SystemExit)
    end
  end

  describe 'a plain rename' do
    let(:words) { %w[@ reed mv pine] }

    before { stub(crew).known?('pine') { false } }

    it_behaves_like 'a rename to a taken name'

    context 'when the name is free' do
      before do
        stub(crew).free!
        dont_allow(crew).check
        dont_allow(crew).move
        mock(crew).takeover.ordered
        mock(crew).rename(['reed'], 'pine').ordered
      end

      it('renames, checks no fork and moves nothing') { sut.call }
    end
  end
end
