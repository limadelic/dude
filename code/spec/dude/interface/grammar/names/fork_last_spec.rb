require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/interface/grammar/names/fork_last'

module Dude
  module Interface
    module Grammar
      describe Names::ForkLast do
        let(:sut) { described_class }
        let(:got) { sut.call(words) }

        context 'with new fork FEAT NAME' do
          let(:words) { %w[new fork feat oak] }

          it('puts the name first') do
            expect(got).to eq(%w[oak new fork feat])
          end
        end

        context 'with the words in one string' do
          let(:words) { ['new fork feat oak'] }

          it('puts the name first') do
            expect(got).to eq(%w[oak new fork feat])
          end
        end

        context 'with another verb in one string' do
          let(:words) { ['plan fork feat oak'] }

          it('keeps the words') { expect(got).to eq(['plan fork feat oak']) }
        end

        context 'with NAME new fork FEAT' do
          let(:words) { %w[oak new fork feat] }

          it('keeps the words') { expect(got).to eq(%w[oak new fork feat]) }
        end

        context 'with new fork FEAT' do
          let(:words) { %w[new fork feat] }

          it('keeps the words') { expect(got).to eq(%w[new fork feat]) }
        end

        context 'with new fork FEAT NAME please' do
          let(:words) { %w[new fork feat oak please] }

          it('keeps the words') do
            expect(got).to eq(%w[new fork feat oak please])
          end
        end

        context 'with new fork FEAT dom fig NAME' do
          let(:words) { %w[new fork feat dom fig oak] }

          it('keeps the words') do
            expect(got).to eq(%w[new fork feat dom fig oak])
          end
        end

        context 'with new solo ROBIN NAME' do
          let(:words) { %w[new solo robin oak] }

          it('keeps the words') { expect(got).to eq(%w[new solo robin oak]) }
        end

        context 'with another verb' do
          let(:words) { %w[plan fork feat oak] }

          it('keeps the words') { expect(got).to eq(%w[plan fork feat oak]) }
        end
      end
    end
  end
end
