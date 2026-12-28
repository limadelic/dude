require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/checks/eli'

module Dude
  module Dudes
    module Checks
      describe Eli do
        let(:sut) { described_class.new(argv) }
        let(:path) { '/fixture/nag/CLAUDE.local.md' }
        let(:argv) { %W[local #{path}] }
        let(:lines) { [] }

        before do
          stub(Dude.eli).check(argv) { lines }
        end

        describe '#call' do
          it 'is ok when eli finds no hits' do
            expect(sut.call).to eq('ok eli')
          end

          context 'when the local has a word' do
            let(:argv) { %W[local gig #{path}] }

            it 'checks the local with the word' do
              expect(sut.call).to eq('ok eli')
            end
          end

          context 'when eli finds hits' do
            let(:lines) { ["#{path}:3 rule-x bad line"] }

            it 'shows the lines of eli as they are' do
              expect(sut.call).to eq("#{path}:3 rule-x bad line")
            end
          end

          context 'when eli fails' do
            let(:lines) { ['eli: bad flag'] }

            it 'is bad with the reason' do
              expect(sut.call).to eq('bad eli: bad flag')
            end
          end

          context 'when eli fails' do
            let(:lines) { ['eli: exit 2'] }

            it 'is bad with the reason' do
              expect(sut.call).to eq('bad eli: exit 2')
            end
          end
        end
      end
    end
  end
end
