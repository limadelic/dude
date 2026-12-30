require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/usage/disk/measured'

module Dude
  module Usage
    module Disk
      describe Measured do
        let(:at) { Time.local(2026, 12, 5, 14, 5) }
        let(:totals) { { claude: 100.92, tmp: 271.28 } }
        let(:last) { { at: at.to_i, totals: totals } }
        let(:hours) { nil }
        let(:text) { JSON.generate(last: last, hours: hours) }
        let(:measured) { described_class.new(text) }
        let(:sizes) { { 'dude' => 101, 'tmp' => 271 } }

        it('rounds to whole GB') { expect(measured.sizes).to eq(sizes) }

        it('has no change with no hours') { expect(measured.changes).to eq({}) }

        describe 'changes' do
          let(:ages) { [90_000, 72_000, 0] }
          let(:olds) { [{ claude: 98.45, tmp: 276.1 }, totals, totals] }
          let(:hours) do
            ages.zip(olds).map { |age, old| { at: at.to_i - age, totals: old } }
          end
          let(:changes) { { 'dude' => 2, 'tmp' => -5 } }

          it('counts from the oldest') do
            expect(measured.changes).to eq(changes)
          end

          context 'with twenty hours' do
            let(:ages) { [72_000, 0] }

            it('counts too') { expect(measured.changes).to eq(changes) }
          end

          context 'with less than twenty hours' do
            let(:ages) { [71_999, 0] }

            it('has none') { expect(measured.changes).to eq({}) }
          end
        end

        describe 'note' do
          context 'at two hours' do
            before { stub(Clock).now { at + 7200 } }

            it('has no note') { expect(measured.note).to be_nil }
          end

          context 'after two hours' do
            before { stub(Clock).now { at + 7201 } }

            it('tells time') do
              expect(measured.note).to eq('measured Dec 5 14:05')
            end
          end
        end

        describe 'load' do
          let(:path) { described_class.path }

          context 'with a file' do
            before { mock(Files).found(path) { text } }

            it('reads it') { expect(described_class.load.sizes).to eq(sizes) }
          end

          context 'with no file' do
            before { mock(Files).found(path) { nil } }

            it('is nothing') { expect(described_class.load).to be_nil }
          end
        end
      end
    end
  end
end
