require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/usage/log/whole_lines'
require 'stringio'

module Dude
  module Usage
    module Log
      describe WholeLines do
        let(:reader) { Object.new.extend(described_class) }
        let(:path) { '/log/log.jsonl' }
        let(:io) { StringIO.new(text) }
        let(:text) { "one\ntwo".b }
        let(:gained) do
          [].tap do |got|
            reader.whole_lines(path, 0, 7) do |line|
              got << line
              io.string << "\n" if got.size == 1
            end
          end
        end

        before { stub(Files).open(path, 'rb') { |&block| block.call(io) } }

        def read(from, stop)
          [].tap { |got| reader.whole_lines(path, from, stop) { got << _1 } }
        end

        it('yields a line the log gained') do
          expect(gained).to eq(%W[one\n two\n])
        end
        it('holds back a partial line') { expect(read(0, 7)).to eq(%W[one\n]) }

        context 'with three lines' do
          let(:text) { "one\ntwo\nthree\n".b }
          let(:encodings) { read(0, 8).map(&:encoding) }

          it('stops at the stop byte') do
            expect(read(0, 8)).to eq(%W[one\n two\n])
          end
          it('starts at the from byte') { expect(read(4, 8)).to eq(%W[two\n]) }
          it('yields UTF-8 lines') do
            expect(encodings).to eq([Encoding.find('UTF-8')] * 2)
          end
        end
      end
    end
  end
end
