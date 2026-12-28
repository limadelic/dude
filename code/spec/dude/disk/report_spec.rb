require_relative '../../spec_helper'
require_relative '../../../lib/dude/disk/report'

module Dude
  module Disk
    describe Report do
      let(:measured) { Object.new }
      let(:free) { Object.new }
      let(:note) { nil }
      let(:changes) { {} }
      let(:text) { described_class.new(measured, free).to_s }
      let(:table) { "dude  101 GB\ntmp     7 GB\nfree   16 GB" }

      before do
        stub(free).size { 16 }
        stub(measured).sizes { { 'dude' => 101, 'tmp' => 7 } }
        stub(measured).note { note }
        stub(measured).changes { changes }
      end

      it('puts the numbers in line') { expect(text).to eq(table) }

      context 'with changes' do
        let(:changes) { { 'dude' => 0, 'tmp' => -12 } }
        let(:table) do
          "dude  101 GB   +0 GB\ntmp     7 GB  -12 GB\nfree   16 GB"
        end

        it('puts them in line too') { expect(text).to eq(table) }
      end

      context 'with an old measurement' do
        let(:note) { 'measured Dec 5 14:05' }

        it('ends with its time') { expect(text).to eq("#{table}\n#{note}") }
      end
    end
  end
end
