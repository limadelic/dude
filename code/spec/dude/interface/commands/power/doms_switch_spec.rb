require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/interface/commands/power/doms_switch'

module Dude
  module Interface
    module Commands
      module Power
        describe DomsSwitch do
          let(:store) { Object.new }
          let(:rows) do
            [
              { 'name' => 'elm', 'removed' => false },
              { 'name' => 'eld', 'removed' => true },
              { 'name' => 'oak', 'removed' => false },
              { 'name' => 'plum', 'removed' => false }
            ]
          end

          def term(kind)
            Object.new.tap do |found|
              stub(found).kind { kind }
              stub(found).minus? { false }
            end
          end

          def sentence_of(verb, *kinds)
            Object.new.tap do |found|
              stub(found).command { verb }
              stub(found).terms { kinds.map { term(_1) } }
            end
          end

          describe '.for?' do
            let(:sut) { described_class.for?(input) }

            context 'when a doms pattern comes with off' do
              let(:input) { sentence_of('off', 'doms', '[eo]*') }

              it('is true') { expect(sut).to be true }
            end

            context 'when a doms pattern comes with on' do
              let(:input) { sentence_of('on', 'doms', '[eo]*') }

              it('is true') { expect(sut).to be true }
            end

            context 'when doms comes with off and no pattern' do
              let(:input) { sentence_of('off', 'doms') }

              it('is false') { expect(sut).to be false }
            end

            context 'when a dom name comes with off' do
              let(:input) { sentence_of('off', 'dom') }

              it('is false') { expect(sut).to be false }
            end

            context 'when doms comes with a pattern and no command' do
              let(:input) { sentence_of(nil, 'doms', '[eo]*') }

              it('is false') { expect(sut).to be false }
            end
          end

          describe '#dudes' do
            let(:sut) { described_class.new(input, :reg) }
            let(:input) { sentence_of('off', 'doms', '[eo]*') }
            let(:selection) { described_class::DudeSelection }
            let(:elm) { Object.new }
            let(:oak) { Object.new }
            let(:oak_dudes) { %w[jay] }
            let(:dudes) { %w[elm.fern elm.reed jay] }

            before do
              stub(described_class::Store).new { store }
              stub(store).load { rows }
              stub(selection).new(['dom', 'elm'], :reg) { elm }
              stub(selection).new(['dom', 'oak'], :reg) { oak }
              stub(elm).all_names { %w[elm.fern elm.reed] }
              stub(oak).all_names { oak_dudes }
            end

            it('gives each dude of the doms') { expect(sut.dudes).to eq dudes }

            context 'when two doms give one dude' do
              let(:oak_dudes) { %w[elm.fern jay] }

              it('gives each dude one time') { expect(sut.dudes).to eq dudes }
            end
          end

          describe '#names' do
            let(:sut) { described_class.new(input, :reg) }

            before do
              stub(described_class::Store).new { store }
              stub(store).load { rows }
            end

            context 'when the pattern matches live doms' do
              let(:input) { sentence_of('off', 'doms', '[eo]*') }

              it('names each live dom that matches') do
                expect(sut.names).to eq %w[elm oak]
              end
            end

            context 'when the pattern matches no dom' do
              let(:input) { sentence_of('off', 'doms', 'z*') }
              let(:text) do
                'No dom matches z*. Type dude doms to see the doms.'
              end

              it('refuses the pattern') do
                expect { sut.names }.to raise_error(Refusal, text)
              end
            end
          end
        end
      end
    end
  end
end
