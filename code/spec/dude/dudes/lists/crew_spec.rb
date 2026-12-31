require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/lists/crew'

module Dude
  module Dudes
    module Lists
      describe Crew do
        let(:sut) { described_class.new(registry, struck, family, off) }
        let(:registry) { Object.new }
        let(:off) { Object.new }
        let(:struck) { false }
        let(:family) { Object.new }
        let(:parentage) { Object.new }
        let(:parked) { Object.new }
        let(:roster) { { 'fig' => {}, 'fig ⑂ gone' => {} } }
        let(:known) { roster.merge('elk' => {}) }

        before do
          stub(registry).roster { roster }
          stub(registry).plain_roster { roster }
          stub(registry).known_rows { known }
          stub(family).call(roster) { parentage }
          stub(family).call(known) { parentage }
          stub(parentage).fork? { |name| name.include?('⑂') }
          stub(parentage).dom { |name| { 'fig' => 'oak' }[name] }
          stub(Sleep::Parked).new { parked }
          stub(parked).read { {} }
          stub(off).off? { false }
        end

        describe '#doms' do
          let(:doms) { sut.doms([{ 'name' => 'oak', 'label' => 'new' }]) }
          let(:plum) { { 'name' => 'plum', 'label' => 'p' } }

          before do
            stub(registry).all_doms do
              { 'oak' => { 'label' => 'old' }, 'plum' => { 'label' => 'p' } }
            end
          end

          it 'gives each dom of the registry its name' do
            expect(doms['plum']).to eq(plum)
          end

          it 'takes the listed dom over the one of the registry' do
            expect(doms['oak']).to eq('name' => 'oak', 'label' => 'new')
          end
        end

        describe '#stranger?' do
          let(:row) { { 'name' => 'elk', 'sessionId' => 'own' } }
          let(:removed) { [] }

          before do
            stub(registry).removed { removed }
            stub(registry).removed_rows { { 'elk' => { 'id' => 'own' } } }
          end

          it 'is true for a live row with no roster row' do
            expect(sut.stranger?([row], row)).to be true
          end

          it 'is false for a dude of the roster' do
            expect(sut.stranger?([row], { 'name' => 'fig' })).to be false
          end

          context 'when the dude is removed' do
            let(:removed) { ['elk'] }

            it 'is false for its own session' do
              expect(sut.stranger?([row], row)).to be false
            end
          end

          context 'when the row is off the list' do
            before { stub(off).off?('own') { true } }

            it('is false') { expect(sut.stranger?([row], row)).to be false }
          end
        end

        describe '#rows' do
          let(:rows) { sut.rows(kept, [], { 'oak' => {} }).keys }
          let(:kept) { Object.new }

          before do
            stub(kept).with { |predicate| predicate }
            stub(kept).call { true }
          end

          it('leaves out a gone fork') { expect(rows).to eq(['fig']) }

          context 'when struck' do
            let(:struck) { true }

            it('gives every roster dude, no removed one') do
              expect(rows).to eq(roster.keys)
            end
          end
        end

        describe '#dom_of' do
          it 'gives the dom of the dude' do
            expect(sut.dom_of('fig', { 'oak' => {} })).to eq('oak')
          end

          it 'gives nothing for a dom that is not there' do
            expect(sut.dom_of('fig', { 'plum' => {} })).to be_nil
          end
        end
      end
    end
  end
end
