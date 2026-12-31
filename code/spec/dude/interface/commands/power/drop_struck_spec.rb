require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/interface/commands/power/drop_struck'

module Dude
  module Interface
    module Commands
      module Power
        describe DropStruck do
          let(:sut) { described_class.new(words, registry) }
          let(:words) { %w[@ walter rm] }
          let(:registry) { Object.new }
          let(:known) { Object.new }
          let(:bin) { Object.new }
          let(:forks) { {} }
          let(:hidden) { ['walter'] }

          before do
            stub(registry).removed_rows { forks }
            stub(Dudes::Lists::Known).new(registry) { known }
            stub(known).hidden { hidden }
            stub(bin).call
          end

          describe '#call' do
            context 'when the words name a struck dude' do
              before do
                mock(Dudes::Moves::Trash::Bin).new('walter', nil) { bin }
              end

              it 'trashes the dude for good and returns its name' do
                expect(sut.call).to eq ['walter']
              end
            end

            context 'when the struck dude has a removed fork' do
              let(:forks) { { 'walter ⑂ dew' => { 'parent' => 'walter' } } }

              before do
                mock(Dudes::Moves::Trash::Bin).new('walter ⑂ dew', nil)
                  .ordered { bin }
                mock(Dudes::Moves::Trash::Bin).new('walter', nil)
                  .ordered { bin }
              end

              it 'trashes the fork before the dude' do
                expect(sut.call).to eq ['walter']
              end
            end

            context 'when a removed fork belongs to another dude' do
              let(:forks) { { 'reed ⑂ dew' => { 'parent' => 'reed' } } }

              before do
                mock(Dudes::Moves::Trash::Bin).new('walter', nil) { bin }
                dont_allow(Dudes::Moves::Trash::Bin).new('reed ⑂ dew', nil)
              end

              it 'leaves that fork in the roster' do
                expect(sut.call).to eq ['walter']
              end
            end

            context 'when the name has a live session' do
              let(:hidden) { [] }

              before { dont_allow(Dudes::Moves::Trash::Bin).new }

              it 'drops nothing and returns nothing' do
                expect(sut.call).to be_nil
              end
            end

            context 'when the words mix a struck dude with a live one' do
              let(:words) { %w[@ walter kent rm] }

              before { dont_allow(Dudes::Moves::Trash::Bin).new }

              it 'drops nothing and leaves the set to the refusal' do
                expect(sut.call).to be_nil
              end
            end

            context 'when a glob comes beside the struck dude' do
              let(:words) { %w[@ walter *zz* rm] }

              before { dont_allow(Dudes::Moves::Trash::Bin).new }

              it 'drops nothing and returns nothing' do
                expect(sut.call).to be_nil
              end
            end

            context 'when no name is given' do
              let(:words) { %w[rm] }

              before { dont_allow(Dudes::Moves::Trash::Bin).new }

              it 'drops nothing and returns nothing' do
                expect(sut.call).to be_nil
              end
            end
          end
        end
      end
    end
  end
end
