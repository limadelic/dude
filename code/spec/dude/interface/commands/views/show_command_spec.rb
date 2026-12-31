require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/interface/commands/views/show_command'
require_relative '../../../../../lib/dude/interface/commands/views/doms_command'
require_relative '../../../../../lib/dude/interface/commands/views/check_view'
require_relative '../../../../../lib/dude/interface/commands/views/don_view'

module Dude
  module Interface
    module Commands
      module Views
        describe ShowCommand do
          let(:sut) { described_class.new(words, registry) }
          let(:words) { %w[ls] }
          let(:registry) { Object.new }
          let(:selection) { Object.new }
          let(:lists) { Object.new }
          let(:rows) { ['eli'] }
          let(:listed) { false }
          let(:renderer) do
            words == %w[ls] ? Dudes::Lists::NumberedList : Dudes::Lists::List
          end

          before do
            stub(Target::Selection)
              .new(words, registry, renderer: renderer) { selection }
            stub(selection).call { rows }
            stub(ListCommand).new(words, registry) { lists }
            stub(lists).listed? { listed }
            dont_allow(lists).list unless listed
          end

          def expects(object)
            mock(object).call
            sut.call
          end

          def expects_list
            mock(lists).list
            sut.call
          end

          def list_call
            mock(Target::Selection)
              .new(words, registry, renderer: renderer) { selection }
            sut.call
          end

          describe '#call' do
            context 'when the dudes are listed' do
              it('gives the selection the numbered dude list') do
                list_call
              end
            end

            context 'when filters only narrow the dudes' do
              let(:words) { %w[dom fig forks] }

              it('lists the dudes of the set') { expects(selection) }
            end

            context 'when color is a filter of the dudes' do
              let(:words) { %w[idols color] }

              it('lists the colored dudes') { expects(selection) }
            end

            context 'when color is taken out of the dudes' do
              let(:words) { %w[ls -color] }

              it('lists the dudes without color') { expects(selection) }
            end

            context 'when a minus filter is the only word' do
              let(:words) { %w[-forks] }

              it('lists the dudes of the set') { expects(selection) }
            end

            context 'when a nags or loops list is in the sentence' do
              let(:words) { %w[dom bay nags] }
              let(:listed) { true }

              it('lists the rows of the list command') { expects_list }
            end

            context 'when dude NAME is the only filter' do
              let(:words) { %w[@ fig.finch] }
              let(:view) { Object.new }

              before do
                stub(CheckView).new(words, registry) { view }
              end

              it('calls the check of the dude') { expects(view) }
            end

            context 'when doms is the only filter' do
              let(:words) { %w[doms] }
              let(:view) { Object.new }

              before do
                stub(DomsCommand).new(words, registry) { view }
              end

              it('calls the doms view') { expects(view) }
            end

            context 'when doms is with a nags list' do
              let(:words) { %w[doms nags] }
              let(:view) { Object.new }

              before do
                stub(lists).listed? { true }
                stub(DomsCommand).new(words, registry) { view }
              end

              it('calls the doms view before the list') { expects(view) }
            end

            context 'when don NAME is the only filter' do
              let(:words) { %w[don alpha] }
              let(:view) { Object.new }

              before do
                stub(DonView).new(words, registry) { view }
              end

              it('calls the don of the dom') { expects(view) }
            end

            context 'when a don is followed by another filter' do
              let(:words) { %w[don alpha forks] }
              let(:view) { Object.new }

              before do
                stub(DonView).new(words, registry) { view }
                dont_allow(view).call
                mock(selection).call
              end

              it('lists the dudes, not the don') { sut.call }
            end

            context 'when a minus filter takes out a don' do
              let(:words) { %w[-don alpha] }
              let(:view) { Object.new }

              before do
                stub(DonView).new(words, registry) { view }
                dont_allow(view).call
                mock(selection).call
              end

              it('lists the dudes, not the don') { sut.call }
            end

            it('gives back the rows of the selection') do
              expect(sut.call).to eq(rows)
            end
          end
        end
      end
    end
  end
end
