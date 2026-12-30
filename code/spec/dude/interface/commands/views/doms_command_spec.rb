require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/interface/commands/views/doms_command'

module Dude
  module Interface
    module Commands
      module Views
        describe DomsCommand do
          let(:sut) { described_class.new(words, registry) }
          let(:words) { %w[doms] }
          let(:registry) { Object.new }
          let(:store) { Object.new }
          let(:list) { Object.new }
          let(:dudes) { Object.new }

          before do
            stub(Dudes::Dom::Store).new(registry) { store }
            stub(Dudes::Lists::List).new { dudes }
            stub(Dudes::Dom::List).new(store, dudes, anything) { list }
            stub(list).call { '🔴 fig 3' }
          end

          def run_sut
            sut.call
          rescue SystemExit => error
            error
          end

          shared_examples 'the usage' do
            before { mock(Terminal).warn(Helpers::Usage::TEXT) }

            it('prints the usage') { run_sut }
            it('exits 1') { expect(run_sut.status).to eq(1) }
          end

          context 'when doms is the only word' do
            before { mock(Terminal).puts('🔴 fig 3') }

            it('prints the doms') { sut.call }
          end

          context 'when no dom is kept' do
            let(:words) { %w[doms fork gecko] }

            before do
              stub(list).call { '' }
              dont_allow(Terminal).puts
            end

            it('prints nothing') { sut.call }
          end

          context 'when a star word is a filter' do
            let(:words) { %w[doms fig*] }

            before { mock(Terminal).puts('🔴 fig 3') }

            it('prints the doms') { sut.call }
          end

          context 'when a dom name is given' do
            let(:words) { %w[doms dom fig] }

            before do
              mock(store).verify!('fig')
              mock(Terminal).puts('🔴 fig 3')
            end

            it('checks that the dom is known') { sut.call }
            it('prints the dom') { sut.call }
          end

          context 'when a fork is the filter' do
            let(:words) { %w[doms fork dew] }

            let(:names) { ['fig', 'fig ⑂ dew'] }

            before do
              stub(Dudes::Dom::List).new(store, dudes, anything) do |_, _, pick|
                stub(list).call do
                  names.select { |name| pick.keep?(name) }.join("\n")
                end
                list
              end
              mock(Terminal).puts('fig ⑂ dew')
            end

            it('prints only the dom the selection keeps') { sut.call }
          end

          [
            %w[doms off], %w[doms rm 1], %w[doms eli], %w[doms sort],
            %w[doms on],
            %w[doms ls], %w[ls doms], %w[doms -doms], %w[doms nags],
            %w[doms color green], %w[doms @ fig.finch], %w[doms don fig],
            %w[doms fig], %w[doms dom]
          ].each do |sentence|
            context "when the sentence is #{sentence.join(' ')}" do
              let(:words) { sentence }

              it_behaves_like 'the usage'
            end
          end
        end
      end
    end
  end
end
