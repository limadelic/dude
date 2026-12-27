require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/helpers/acts/move_command'

describe Dude::Helpers::Acts::MoveCommand do
  include RR::DSL

  let(:sut) { described_class.new(words, nil, crew) }
  let(:crew) { Object.new }
  let(:reed) { Dude::Helpers::Target::MoveTarget.new('reed', 'id-reed', 'fig') }
  let(:oak) { Dude::Helpers::Target::MoveTarget.new('oak', 'id-oak', 'fig') }
  let(:renamed) { Dude::Helpers::Target::MoveTarget.new('pine', 'id-reed', 'fig') }
  let(:dudes) { [reed] }
  let(:fork_off) { [Dude::Dom::Unknown, 'failed: crow is off'] }
  let(:taken) { [Dude::Refusal, 'pine is there already'] }
  let(:stop) { raise_error(SystemExit) }
  let(:warning) { output("Usage: dude FILTERS [COMMAND]\n").to_stderr }

  before { stub(crew).dudes { dudes } }

  shared_examples 'a refusal' do |text|
    let(:error) { { class: Dude::Refusal, message: text, status: 1 } }
    let(:refusal) { raise_error(an_object_having_attributes(error)) }
    let(:quiet) { output('').to_stdout }

    before do
      dont_allow(crew).takeover
      dont_allow(crew).rename
      dont_allow(crew).rehome
      dont_allow(crew).move
    end

    it('stops quietly') { expect { sut.call }.to refusal.and quiet }
  end

  shared_examples 'a move to' do |dom|
    before do
      mock(crew).open!(dom)
      mock(crew).check(dudes, dom)
      mock(crew).takeover.ordered
      mock(crew).move(dudes, dom).ordered
    end

    it('moves the dude') { expect { sut.call }.not_to raise_error }
  end

  shared_examples 'a move with a fork that is off' do |dom|
    before do
      mock(crew).open!(dom)
      stub(crew).check(dudes, dom) { raise(*fork_off) }
      dont_allow(crew).takeover
      dont_allow(crew).move
    end

    it('stops at the fork') { expect { sut.call }.to raise_error(*fork_off) }
  end

  shared_examples 'an unknown dom' do |dom|
    before do
      mock(crew).open!(dom) { raise Dude::Refusal, "unknown dom: #{dom}" }
      dont_allow(crew).free!
      dont_allow(crew).check
    end

    it_behaves_like 'a refusal', "failed: unknown dom: #{dom}"
  end

  shared_examples 'a rename to a taken name' do
    before do
      mock(crew).free!(dudes, 'pine') { raise(*taken) }
    end

    it_behaves_like 'a refusal', 'failed: pine is there already'
  end

  describe 'mv X' do
    let(:words) { %w[@ reed mv plum] }

    before do
      stub(crew).known?('plum') { true }
      dont_allow(crew).free!
      dont_allow(crew).rename
      dont_allow(crew).rehome
    end

    it_behaves_like 'a move to', 'plum'
    it_behaves_like 'a move with a fork that is off', 'plum'
  end

  describe 'mv X with the fork of a dom' do
    let(:words) { %w[@ reed mv fig ⑂ feat] }

    before do
      stub(crew).known?('fig ⑂ feat') { true }
      dont_allow(crew).free!
      dont_allow(crew).rename
      dont_allow(crew).rehome
    end

    it_behaves_like 'a move to', 'fig ⑂ feat'
  end

  describe 'mv dom X' do
    let(:words) { %w[@ reed mv dom fig] }

    before do
      dont_allow(crew).known?
      dont_allow(crew).free!
      dont_allow(crew).rename
      dont_allow(crew).rehome
    end

    it_behaves_like 'a move to', 'fig'
  end

  describe 'mv dom X fork Y' do
    let(:words) { %w[@ reed mv dom fig fork feat] }

    before do
      dont_allow(crew).known?
      dont_allow(crew).free!
      dont_allow(crew).rename
      dont_allow(crew).rehome
    end

    it_behaves_like 'a move to', 'fig ⑂ feat'
  end

  describe 'mv dom X with an unknown dom' do
    let(:words) { %w[@ reed mv dom gecko] }

    before { dont_allow(crew).known? }

    it_behaves_like 'an unknown dom', 'gecko'
  end

  describe 'mv dom with no dom after it' do
    let(:words) { %w[@ reed mv dom] }

    before { dont_allow(crew).known? }

    it_behaves_like 'an unknown dom', ''
  end

  describe 'mv X without a filter' do
    let(:words) { %w[mv plum] }

    before do
      dont_allow(crew).known?
      dont_allow(crew).open!
      dont_allow(crew).free!
      dont_allow(crew).check
    end

    it_behaves_like 'a refusal', 'failed: mv needs a name'
  end

  describe 'mv X for everybody' do
    let(:words) { %w[ls mv plum] }

    before do
      dont_allow(crew).known?
      dont_allow(crew).open!
      dont_allow(crew).free!
      dont_allow(crew).check
    end

    it_behaves_like(
      'a refusal', 'failed: that means more than one dude: name one'
    )
  end

  describe 'mv NEW dom X' do
    let(:words) { %w[@ reed mv pine dom plum] }
    let(:dudes) { [reed, oak] }

    before { dont_allow(crew).known? }

    it_behaves_like 'an unknown dom', 'plum'

    context 'when the fork is off' do
      before do
        mock(crew).free!(dudes, 'pine')
        dont_allow(crew).rename
        dont_allow(crew).rehome
      end

      it_behaves_like 'a move with a fork that is off', 'plum'
    end

    context 'when the name is taken' do
      before do
        mock(crew).open!('plum')
        dont_allow(crew).check
      end

      it_behaves_like 'a rename to a taken name'
    end

    context 'when the name is free' do
      before do
        mock(crew).open!('plum').ordered
        mock(crew).free!(dudes, 'pine').ordered
        mock(crew).check(dudes, 'plum').ordered
        mock(crew).takeover.ordered
        mock(crew).rename([reed], 'pine').ordered
        mock(crew).rehome(reed, 'pine', 'plum') { renamed }.ordered
        mock(crew).move([renamed], 'plum').ordered
      end

      it('moves the new name') { expect { sut.call }.not_to raise_error }
    end
  end

  describe 'mv two words with no dom after them' do
    let(:words) { %w[@ reed pine dom] }

    before do
      stub(crew).known?('pine dom') { false }
      dont_allow(crew).open!
      dont_allow(crew).free!
      dont_allow(crew).check
      dont_allow(crew).takeover
      dont_allow(crew).rename
      dont_allow(crew).rehome
      dont_allow(crew).move
    end

    it('stops at usage') { expect { expect { sut.call }.to stop }.to warning }
  end

  describe 'mv four words with dom in the second place' do
    let(:words) { %w[@ reed pine dom plum extra] }

    before do
      stub(crew).known?('pine dom plum extra') { false }
      dont_allow(crew).open!
      dont_allow(crew).free!
      dont_allow(crew).check
      dont_allow(crew).takeover
      dont_allow(crew).rename
      dont_allow(crew).rehome
      dont_allow(crew).move
    end

    it('stops at usage') { expect { expect { sut.call }.to stop }.to warning }
  end

  describe 'a plain rename' do
    let(:words) { %w[@ reed mv pine] }

    before do
      stub(crew).known?('pine') { false }
      dont_allow(crew).open!
      dont_allow(crew).check
      dont_allow(crew).move
    end

    it_behaves_like 'a rename to a taken name'

    context 'when the name is free' do
      before do
        dont_allow(crew).rehome
        mock(crew).free!(dudes, 'pine').ordered
        mock(crew).takeover.ordered
        mock(crew).rename(dudes, 'pine').ordered
      end

      it('renames without a move') { expect { sut.call }.not_to raise_error }
    end
  end
end
