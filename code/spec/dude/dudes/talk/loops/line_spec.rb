require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/talk/loops/line'

module Dude
  module Dudes
    describe Talk::Loops::Line do
      describe '.first' do
        it 'gives the first line with text of a prompt of many lines' do
          expect(described_class.first("\n  \nping\npong")).to eq('ping')
        end
      end

      describe '.fit in a terminal' do
        before { stub(Terminal).width { 4 } }

        it 'cuts the line to the width of the terminal' do
          expect(described_class.fit('ping pong')).to eq('ping')
        end

        it 'counts two columns for each emoji' do
          expect(described_class.fit('🐇🐇🐇')).to eq('🐇🐇')
        end

        it 'leaves out a wide character that would be half out' do
          expect(described_class.fit('abc界')).to eq('abc')
        end

        it 'keeps a wide character that fits exactly' do
          expect(described_class.fit('ab界')).to eq('ab界')
        end
      end

      describe '.fit in a terminal of 30 columns' do
        let(:row) { '1  reef.kelp  Every 10 minutes  check the tide' }
        let(:cut) { '1  reef.kelp  Every 10 minutes' }

        before { stub(Terminal).width { 30 } }

        it('cuts a loop row') { expect(described_class.fit(row)).to eq(cut) }
      end

      describe '.fit with no terminal' do
        let(:line) { 'ping pong ping pong' }

        before { stub(Terminal).width { nil } }

        it 'leaves the line whole' do
          expect(described_class.fit(line)).to eq(line)
        end
      end
    end
  end
end
