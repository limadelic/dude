require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/moves/rename'
require_relative '../../../../lib/dude/helpers/target/move_target'

describe Dude::Dudes::Moves::Rename do
  include RR::DSL

  let(:sut) { described_class.new(dudes, new_name, registry, settings:) }
  let(:settings) { Object.new }
  let(:dudes) { [Dude::Helpers::Target::MoveTarget.new('otter', 'o1', 'fig')] }
  let(:new_name) { 'wren' }
  let(:registry) { Object.new }
  let(:home) { '/fig/otter' }
  let(:target) { '/fig/wren' }
  let(:rows) do
    {
      'otter' => { 'id' => 'o1', 'home' => home },
      'otter ⑂ dew' => { 'id' => 'd1', 'parent' => 'otter', 'fork' => 'dew' }
    }
  end
  let(:names) { { 'otter' => 'wren', 'otter ⑂ dew' => 'wren ⑂ dew' } }
  let(:homes) { { home => target } }
  let(:agents) { { 'otter' => 'wren' } }
  let(:known) { Object.new }
  let(:folder) { Object.new }
  let(:steps) { Object.new }
  let(:wren_taken) { false }
  let(:fork_taken) { false }
  let(:blocked) { false }
  let(:shared) { false }
  let(:taken_name) { 'wren' }
  let(:failure) { "failed: #{taken_name} is there already\n" }
  let(:quit) { an_object_having_attributes(class: SystemExit, status: 1) }
  let(:moves) do
    [
      [:park, names, homes, agents],
      [:session, 'o1', 'wren', homes, agents],
      [:session, 'd1', 'wren ⑂ dew', homes, agents],
      [:roster, names, homes],
      [:folder]
    ]
  end
  let(:said) { "moved\notter is wren now\notter ⑂ dew is wren ⑂ dew now\n" }
  let(:act) { sut.method(action) }
  let(:refusal) { raise_error(quit).and output(failure).to_stdout }

  before do
    stub(Dude::Dudes::Moves::Rename::Known).new(registry) { known }
    stub(known).rows { rows }
    stub(known).live { [] }
    stub(known).id('otter') { 'o1' }
    stub(known).id('otter ⑂ dew') { 'd1' }
    stub(known).taken?('wren', 'otter') { wren_taken }
    stub(known).taken?('wren ⑂ dew', 'otter') { fork_taken }
    stub(Dude::Dudes::Moves::Rename::Folder).new(home, names, shared) { folder }
    stub(folder).homes { homes }
    stub(folder).agents { agents }
    stub(folder).blocked? { blocked }
    stub(Dude::Dudes::Moves::Rename::Steps).new(folder) { steps }
  end

  shared_examples 'a refusal' do
    before { dont_allow(steps).play }

    it('prints the text and exits 1') { expect(&act).to refusal }
  end

  describe '#check' do
    let(:action) { :check }

    context 'with two dudes' do
      let(:dudes) do
        [
          Dude::Helpers::Target::MoveTarget.new('otter', 'o1', 'fig'),
          Dude::Helpers::Target::MoveTarget.new('dew', 'd1', 'fig')
        ]
      end
      let(:failure) { "failed: one name for 2 dudes\n" }

      it_behaves_like 'a refusal'
    end

    context 'with no dude' do
      let(:dudes) { [] }
      let(:failure) { "failed: one name for 0 dudes\n" }

      it_behaves_like 'a refusal'
    end

    context 'with a taken name' do
      let(:wren_taken) { true }

      it_behaves_like 'a refusal'
    end

    context 'with a taken name of a fork' do
      let(:fork_taken) { true }
      let(:taken_name) { 'wren ⑂ dew' }

      it_behaves_like 'a refusal'
    end

    context 'with a blocked folder' do
      let(:blocked) { true }

      it_behaves_like 'a refusal'
    end

    context 'when the rename is free' do
      before { dont_allow(steps).play }

      it('passes and writes nothing') do
        expect(sut.check).to be_nil
      end
    end
  end

  describe '#call' do
    let(:action) { :call }

    context 'with a taken name' do
      let(:wren_taken) { true }

      it_behaves_like 'a refusal'
    end

    context 'when the rename is free' do
      before do
        mock(steps).play(moves) { puts 'moved' }
        stub(settings).rename_dudes(names)
      end

      it('plays the moves, then prints the lines') do
        expect(&act).to output(said).to_stdout
      end
    end

    context 'with no settings to move' do
      let(:settings) { nil }

      before { mock(steps).play(moves) { puts 'moved' } }

      it('plays the moves and prints the lines') do
        expect(&act).to output(said).to_stdout
      end
    end
  end

  describe '#write' do
    before do
      stub(steps).play(moves) { puts 'moved' }
      mock(settings).rename_dudes(names)
    end

    it('plays the moves, then prints the lines') do
      expect { sut.write }.to output(said).to_stdout
    end
  end

  describe '#shared_home?' do
    it('is false with no clone of the home') do
      expect(sut.shared_home?).to be false
    end

    context 'with a clone of the home' do
      let(:rows) { super().merge('clone' => { 'id' => 'c9', 'home' => home }) }
      let(:shared) { true }

      it('is true') { expect(sut.shared_home?).to be true }

      it('builds the folder with the shared home') do
        expect(sut.check).to be_nil
      end
    end
  end
end
