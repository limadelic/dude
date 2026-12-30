require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/usage/disk/history'

module Dude
  module Usage
    module Disk
      describe History do
        let(:at) { 1_000_000 }
        let(:old) { {} }
        let(:size) { 6.0 }
        let(:totals) { { 'claude' => 30.0, 'tmp' => 1.0 } }
        let(:snap) { entry(0, size) }
        let(:folders) { Object.new }
        let(:history) { described_class.new(old, snap, folders) }
        let(:state) { history.state }
        let(:lines) { history.lines(owners) }
        let(:owners) { Object.new }
        let(:key) { 'size|/dew/a' }
        let(:mark) { { 'at' => at, 'gb' => size } }

        before do
          stub(folders).home { '/dew' }
          stub(folders).tmp { '/fig' }
          stub(owners).of('/dew/a') { 'walter' }
        end

        def entry(age, size)
          {
            'at' => at - age,
            'sizes' => { '/dew/a' => size },
            'totals' => totals
          }
        end

        it('keeps the new one as last') { expect(state['last']).to eq(snap) }

        it('starts with no day') { expect(state['day']).to be_nil }

        it('starts the hours') do
          expect(state['hours']).to eq([{ 'at' => at, 'totals' => totals }])
        end

        it('marks what it warns') { expect(state['warned']).to eq(key => mark) }

        it('writes what it warns') do
          expect(lines).to match([%r{/dew/a  6.000 GB.*walter}])
        end

        describe 'day' do
          let(:last) { entry(3600, 6.0) }
          let(:day) { nil }
          let(:old) { { 'last' => last, 'day' => day } }

          it('begins with the last one') { expect(state['day']).to eq(last) }

          context 'under a day old' do
            let(:day) { entry(86_399, 0) }

            it('stays') { expect(state['day']).to eq(day) }
            it('counts the growth') { expect(lines.size).to eq(2) }
          end

          context 'a day old' do
            let(:day) { entry(86_400, 0) }

            it('begins again') { expect(state['day']).to eq(last) }
          end

          context 'twenty hours old' do
            let(:day) { entry(72_000, 0) }

            it('counts the growth') { expect(lines.size).to eq(2) }
          end

          context 'under twenty hours old' do
            let(:day) { entry(71_999, 0) }

            it('counts no growth') { expect(lines.size).to eq(1) }
          end
        end

        describe 'hours' do
          let(:old) do
            { 'hours' => [90_001, 90_000].map { |age| entry(age, 0) } }
          end
          let(:ages) { state['hours'].map { |hour| at - hour['at'] } }

          it('keeps twenty five') { expect(ages).to eq([90_000, 0]) }
        end

        describe 'warned' do
          let(:age) { 86_399 }
          let(:gb) { 5.6 }
          let(:told) { { 'at' => at - age, 'gb' => gb } }
          let(:old) { { 'warned' => { key => told } } }

          it('is told one time') { expect(lines).to eq([]) }
          it('keeps its mark') { expect(state['warned']).to eq(key => told) }

          context 'with half a GB of change' do
            let(:gb) { 6.5 }

            it('is told again') { expect(state['warned']).to eq(key => mark) }
          end

          context 'after a day' do
            let(:age) { 86_400 }

            it('is told again') { expect(lines.size).to eq(1) }
          end

          context 'after a day with a small folder' do
            let(:age) { 86_400 }
            let(:size) { 1.0 }

            it('goes out') { expect(state['warned']).to eq({}) }
          end
        end
      end
    end
  end
end
