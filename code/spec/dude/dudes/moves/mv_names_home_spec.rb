require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/moves/mv_names'
require_relative '../../../../lib/dude/helpers/target/move_target'

describe Dude::Dudes::Moves::MvNames do
  include RR::DSL

  let(:move) { Dude::Helpers::Target::MoveTarget.new('otter', 'o1', 'fig') }
  let(:dudes) { [move] }
  let(:new_name) { 'wren' }
  let(:home) { "/fig/#{new_name}" }
  let(:registry) { Object.new }
  let(:rows) { {} }
  let(:removed) { {} }
  let(:loaded) { Object.new }
  let(:rename) { Object.new }
  let(:mv) { Object.new }
  let(:retitle) { Object.new }
  let(:act) { described_class.rename(dudes, new_name, registry, mv:) }

  before do
    stub(loaded).roster { rows }
    stub(loaded).removed_rows { removed }
    stub(Dude::Transcript::DudeRegistry).new { loaded }
  end

  describe '.rename' do
    before do
      stub(rename).shared_home? { false }
      stub(Dude::Dudes::Moves::Rename).new(dudes, new_name, registry) { rename }
      mock(rename).write { rows.store(new_name, { 'home' => home }) }
    end

    context 'when the home is the dude alone' do
      before do
        mock(loaded).load
        mock(mv).new(home, 'otter', new_name) { retitle }
        mock(retitle).call
      end

      it('gives the new name the home of the new name') { act }
    end

    context 'when another dude has the same home' do
      before do
        stub(rename).shared_home? { true }
        mock(mv).new(nil, 'otter', new_name) { retitle }
        mock(retitle).call
      end

      it('keeps the home that is shared, with no home to retitle') { act }
    end

    context 'when a dude is renamed a second time' do
      let(:move) { Dude::Helpers::Target::MoveTarget.new('wren', 'o1', 'fig') }
      let(:new_name) { 'walt' }

      before do
        mock(loaded).load
        mock(mv).new(home, 'wren', new_name) { retitle }
        mock(retitle).call
      end

      it('gives the new name the home of the new name') { act }
    end
  end

  describe '.removed_home' do
    let(:removed) { { 'walter' => { 'home' => '/fig/walter' } } }

    before { mock(loaded).load }

    it('gives the home of a removed dude') do
      expect(described_class.removed_home('walter')).to eq('/fig/walter')
    end
  end
end
