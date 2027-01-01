require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/interface/commands/power/rm_command'
require_relative '../../../../examples/usage_examples'

module Dude
  module Interface
    module Commands
      module Power
        describe RmCommand do
          let(:sut) { described_class.new(words, registry, off: off) }
          let(:words) { %w[@ otter rm] }
          let(:registry) { Object.new }
          let(:lists) { Object.new }
          let(:retire) { Object.new }
          let(:selection) { Object.new }
          let(:off) { Object.new }
          let(:blocks) do
            [['🐶 alpha', [['plum', '  plum'], ['Maple', '  Maple']]]]
          end

          before do
            stub(Views::ListCommand).new(words, registry) { lists }
            stub(lists).listed? { false }
            stub(RetireCommand).new(words, registry) { retire }
            stub(RmCommand::Selection).new(words, registry) { selection }
            stub(selection).blocks { blocks }
            stub(Terminal).puts
          end

          describe '#call' do
            context 'when the dudes are named' do
              before { mock(retire).remove }

              it 'takes the dudes out' do
                sut.call
              end
            end

            context 'when the set is everybody' do
              let(:words) { %w[ls rm] }

              before do
                dont_allow(retire).remove
                dont_allow(Claude::Cli).run
              end

              it 'refuses it and takes nothing out' do
                expect { sut.call }.to raise_error(SystemExit)
              end
            end

            context 'when ls rm takes a plain session by number' do
              let(:words) { %w[ls rm 2] }
              let(:blocks) do
                [['🐶 alpha', [['plum', '  plum'], ['Maple', '  Maple', 'sid']]]]
              end

              before { mock(off).hide('sid', 'Maple') }

              it 'takes the session off the list by its id' do
                sut.call
              end
            end

            context 'when ls rm takes a dude by number' do
              let(:words) { %w[ls rm 1] }
              let(:dude) { Object.new }

              before do
                stub(registry).removed { [] }
                stub(RetireCommand).new(%w[@ plum rm], registry) { dude }
                mock(dude).remove
              end

              it 'retires the dude of that row' do
                sut.call
              end
            end

            context 'when ls rm takes a fork with a space by number' do
              let(:words) { %w[ls rm 1] }
              let(:blocks) do
                [['🐶 alpha', [['otter ⑂ feat', '  otter ⑂ feat']]]]
              end
              let(:dude) { Object.new }
              let(:fork) { ['@', 'otter ⑂ feat', 'rm'] }

              before do
                stub(registry).removed { [] }
                stub(RetireCommand).new(fork, registry) { dude }
                mock(dude).remove
              end

              it 'retires the whole name of that row' do
                sut.call
              end
            end

            context 'when ls rm takes a struck row by number' do
              let(:words) { %w[ls rm 1] }
              let(:struck) { Object.new }

              before do
                stub(registry).removed { ['plum'] }
                mock(RmCommand::Struck).new(registry) { struck }
                mock(struck).drop('plum')
                dont_allow(RetireCommand).new
              end

              it 'drops that struck row and no live dude' do
                sut.call
              end
            end

            context 'when ls rm has a number that is no row' do
              let(:words) { %w[ls rm 9] }

              before { dont_allow(RetireCommand).new }

              it 'refuses it and takes nothing out' do
                expect { sut.call }.to raise_error(SystemExit)
              end
            end

            context 'when ls rm is given zero, the word rm is refused' do
              let(:words) { %w[ls rm 0] }

              before { dont_allow(RetireCommand).new }

              it 'refuses the rm word and takes nothing out' do
                expect { sut.call }.to raise_error(SystemExit)
              end
            end

            context 'when rm takes numbers of a list' do
              let(:words) { %w[dom fig nags rm 2] }

              before do
                stub(lists).listed? { true }
                mock(lists).rm([2])
              end

              it 'clears the numbered rows of the list command' do
                sut.call
              end
            end

            context 'when rm of a list has no number' do
              let(:words) { %w[dom fig nags rm] }

              before do
                stub(lists).listed? { true }
                mock(lists).off
              end

              it 'clears every row of the list command' do
                sut.call
              end
            end

            context 'when rm has no filter' do
              let(:words) { %w[rm] }

              it_behaves_like 'the name needed', 'rm'
            end

            context 'when rm has a number and no list' do
              let(:words) { %w[@ otter rm 3] }

              it_behaves_like 'the usage'
            end

            context 'when rm is given to color' do
              let(:words) { %w[color rm 1] }

              it_behaves_like 'the usage'
            end
          end
        end
      end
    end
  end
end
