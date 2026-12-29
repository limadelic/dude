require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/local/recap/marker'
require 'json'

module Dude
  module Local
    module Recap
      describe Marker do
        let(:sut) { described_class.new(cache) }
        let(:cache) { '/zorb/session.clean.json' }
        let(:merged) { '2035-01-05T12:00:00.000Z' }
        let(:newest) { Time.new(2035, 1, 7, 13, 0, 0, '+01:00') }
        let(:text) { JSON.generate('merged' => merged, 'id-1' => 'ship') }

        before { stub(Files).read(cache) { text } }

        describe '#time' do
          it 'reads the merged time of the cache file' do
            expect(sut.time).to eq(Time.parse(merged))
          end

          context 'when the cache file has no merged key' do
            let(:text) { JSON.generate('id-1' => 'ship') }

            it 'gives no time' do
              expect(sut.time).to be_nil
            end
          end

          context 'when the cache file is missing' do
            let(:text) { raise Files::Gone }

            it 'gives no time' do
              expect(sut.time).to be_nil
            end
          end

          context 'when the cache file is not JSON' do
            let(:text) { 'soon' }

            it 'gives no time' do
              expect(sut.time).to be_nil
            end
          end

          context 'when the merged value is not a time' do
            let(:text) { JSON.generate('merged' => 'soon') }

            it 'gives no time' do
              expect(sut.time).to be_nil
            end
          end

          context 'when the merged value is a number' do
            let(:text) { JSON.generate('merged' => 5) }

            it 'gives no time' do
              expect(sut.time).to be_nil
            end
          end
        end

        describe '#write' do
          let(:json) { '{"merged":"2035-01-07T12:00:00.000Z","id-1":"ship"}' }

          before { mock(Files).replace(cache, json) }

          it('replaces the cache file once') { sut.write(newest) }

          context 'when the cache file is missing' do
            let(:text) { raise Files::Gone }
            let(:json) { '{"merged":"2035-01-07T12:00:00.000Z"}' }

            it('writes the merged key alone') { sut.write(newest) }
          end

          context 'when the cache file is not a hash' do
            let(:text) { '[1]' }
            let(:json) { '{"merged":"2035-01-07T12:00:00.000Z"}' }

            it('writes the merged key alone') { sut.write(newest) }
          end
        end

        describe '#write when the file cannot be written' do
          before do
            stub(Files).replace(cache, anything) do
              raise SystemCallError.new('no space', 28)
            end
          end

          it 'returns nil' do
            expect(sut.write(newest)).to be_nil
          end
        end
      end
    end
  end
end
