require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/interface/commands/power/only_dom'

module Dude
  module Interface
    module Commands
      module Power
        describe OnlyDom do
          let(:sut) { described_class.new(words) }

          describe '#name' do
            context 'when a dom is the only term' do
              let(:words) { %w[dom plum] }

              it('names the dom') { expect(sut.name).to eq 'plum' }
            end

            context 'when a plain word follows the dom' do
              let(:words) { %w[dom plum rm] }

              it('names the dom past the plain word') do
                expect(sut.name).to eq 'plum'
              end
            end

            context 'when a minus word follows the dom' do
              let(:words) { %w[dom plum -rm] }

              it('names the dom past the minus word') do
                expect(sut.name).to eq 'plum'
              end
            end

            context 'when two doms are named' do
              let(:words) { %w[dom plum dom fig] }

              it('is nil') { expect(sut.name).to be_nil }
            end

            context 'when the dom is minus' do
              let(:words) { %w[-dom plum] }

              it('is nil') { expect(sut.name).to be_nil }
            end

            context 'when a dude is named' do
              let(:words) { %w[@ otter] }

              it('is nil') { expect(sut.name).to be_nil }
            end

            context 'when only the word dom is given' do
              let(:words) { %w[dom] }

              it('is nil') { expect(sut.name).to be_nil }
            end

            context 'when no word is given' do
              let(:words) { [] }

              it('is nil') { expect(sut.name).to be_nil }
            end
          end

          describe '#row' do
            let(:row) { Object.new }

            context 'when a dom is named' do
              let(:words) { %w[dom plum] }

              before { mock(Dudes::Dom::Retirement).new('plum', 'reg') { row } }

              it('is the dom row') { expect(sut.row('reg')).to be row }
            end

            context 'when a dude is named' do
              let(:words) { %w[@ otter] }

              before { dont_allow(Dudes::Dom::Retirement).new }

              it('is nil') { expect(sut.row('reg')).to be_nil }
            end
          end
        end
      end
    end
  end
end
