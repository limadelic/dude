require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/usage/log/source'

module Dude
  module Usage
    module Log
      describe Source do
        let(:sut) { described_class.new }
        let(:log) { '/log/session.jsonl' }

        context 'with a file' do
          before { mock(Files).file?(log) { true } }

          it('tells that it is a file') { expect(sut.file?(log)).to be(true) }
        end

        context 'with a size' do
          before { mock(Files).size(log) { 42 } }

          it('gives the size') { expect(sut.size(log)).to eq(42) }
        end

        context 'with a glob' do
          let(:both) { [log, '/log/other.jsonl'] }

          before { mock(Files).glob('/log/*.jsonl') { both } }

          it('lists the files') { expect(sut.glob('/log/*.jsonl')).to eq(both) }
        end

        context 'with a log that ends in a half line' do
          let(:lines) { sut.read_lines(log, 0, 100) }
          let(:want) { ["one\n", "two\n"] }

          before do
            mock(Files).open(log, 'rb') do |&block|
              block.call(StringIO.new("one\ntwo\nthr"))
            end
          end

          it('reads whole lines') { expect(lines).to eq(want) }
        end

        context 'with a read from the middle of a log' do
          let(:lines) { sut.read_lines(log, 4, 100) }

          before do
            mock(Files).open(log, 'rb') do |&block|
              block.call(StringIO.new("one\ntwo\nthr"))
            end
          end

          it('reads from the offset') { expect(lines).to eq(["two\n"]) }
        end
      end
    end
  end
end
