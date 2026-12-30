require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/interface/commands/acts/sort_command'
require_relative '../../../../examples/usage_examples'

module Dude
  module Interface
    module Commands
      module Acts
        describe SortCommand do
          let(:sut) { described_class.new(words, registry) }
          let(:words) { %w[ls sort] }
          let(:registry) { Object.new }
          let(:targets) { Object.new }
          let(:sorter) { Object.new }
          let(:dudes) do
            [
              Dudes::Moves::MoveTarget.new('wren', 'w1', 'fig'),
              Dudes::Moves::MoveTarget.new('dew', 'd1', 'fig')
            ]
          end

          before do
            stub(Target::Targets).new(words, registry) { targets }
            stub(targets).call { dudes }
          end

          def run
            sut.call
          rescue SystemExit => e
            e
          end

          describe '#call' do
            context 'when sort has no filter' do
              let(:words) { %w[sort] }

              before { dont_allow(Dudes::Dom::Jobs::Sort).new }

              it_behaves_like 'the usage'
            end

            context 'when the dudes are of one dom' do
              before do
                mock(Dudes::Dom::Jobs::Sort).new('fig') { sorter }
                mock(sorter).call
                mock(Terminal).puts('sorted: fig')
              end

              it('sorts the dom') { run }
            end

            context 'when the set has dudes of two doms' do
              let(:dudes) do
                [
                  Dudes::Moves::MoveTarget.new('wren', 'w1', 'fig'),
                  Dudes::Moves::MoveTarget.new('heron', 'h1', 'plum')
                ]
              end

              before do
                mock(Dudes::Dom::Jobs::Sort).new('fig') { sorter }
                mock(Dudes::Dom::Jobs::Sort).new('plum') { sorter }
                mock(sorter).call.twice
                mock(Terminal).puts('sorted: fig').ordered
                mock(Terminal).puts('sorted: plum').ordered
              end

              it('sorts each dom') { run }
            end

            context 'when a dude has no dom' do
              let(:dudes) do
                [
                  Dudes::Moves::MoveTarget.new('wren', 'w1', nil),
                  Dudes::Moves::MoveTarget.new('dew', 'd1', 'fig')
                ]
              end

              before do
                mock(Dudes::Dom::Jobs::Sort).new('fig') { sorter }
                mock(sorter).call
                mock(Terminal).puts('sorted: fig')
              end

              it('sorts the other dom') { run }
            end

            context 'when the set is empty' do
              let(:dudes) { [] }

              before { dont_allow(Dudes::Dom::Jobs::Sort).new }

              it('sorts nothing') { run }
            end
          end
        end
      end
    end
  end
end
