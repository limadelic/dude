require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/usage/disk/report'

module Dude
  module Usage
    module Disk
      describe Report do
        let(:measured) { Object.new }
        let(:note) { nil }
        let(:changes) { {} }
        let(:lines) { described_class.new(measured).lines }

        before do
          stub(measured).sizes { { 'dude' => 101, 'tmp' => 7 } }
          stub(measured).note { note }
          stub(measured).changes { changes }
        end

        it('puts the numbers in line') do
          expect(lines).to eq(['dude  101 GB', 'tmp     7 GB'])
        end

        it('has the free space in line') do
          expect(described_class.row('free', 116)).to eq('free  116 GB')
        end

        context 'with changes' do
          let(:changes) { { 'dude' => 0, 'tmp' => -12 } }

          it('puts them in line too') do
            expect(lines).to eq(['dude  101 GB  +0 GB', 'tmp     7 GB -12 GB'])
          end
        end

        context 'with an old measurement' do
          let(:note) { 'measured Dec 5 14:05' }

          it('ends with its time') { expect(lines.last).to eq(note) }
        end
      end
    end
  end
end
