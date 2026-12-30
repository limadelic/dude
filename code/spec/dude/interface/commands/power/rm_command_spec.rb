require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/interface/commands/power/rm_command'
require_relative '../../../../examples/usage_examples'

module Dude
  module Interface
    module Commands
      module Power
        describe RmCommand do
          let(:sut) { described_class.new(words, registry) }
          let(:words) { %w[@ otter rm] }
          let(:registry) { Object.new }
          let(:lists) { Object.new }
          let(:retire) { Object.new }

          before do
            stub(Views::ListCommand).new(words, registry) { lists }
            stub(lists).listed? { false }
            stub(RetireCommand).new(words, registry) { retire }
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
