require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/usage/disk/alerts'

module Dude
  module Usage
    module Disk
      describe Alerts do
        let(:folders) { Object.new }
        let(:size) { 5.0 }
        let(:claude) { 30.0 }
        let(:tmp) { 10.0 }
        let(:last) { nil }
        let(:day) { nil }
        let(:snap) { sizes(size, claude, tmp) }
        let(:alerts) { described_class.new(folders, snap, last, day).list }
        let(:told) do
          alerts.map { |alert| [alert.key, alert.growth, alert.why] }
        end

        before do
          stub(folders).home { '/dew' }
          stub(folders).tmp { '/fig' }
        end

        def sizes(size, claude = 0, tmp = 0)
          {
            'sizes' => { '/dew/a' => size },
            'totals' => { 'claude' => claude, 'tmp' => tmp }
          }
        end

        it('is quiet at the limits') { expect(told).to eq([]) }

        context 'with a big folder' do
          let(:size) { 5.1 }

          it('tells it') do
            expect(told).to eq([['size|/dew/a', 0, 'over 5.0 GB']])
          end
        end

        context 'with a big tmp' do
          let(:tmp) { 10.1 }

          it('tells it') do
            expect(told).to eq([['size|/fig', 0, 'over 10.0 GB']])
          end
        end

        context 'with two more in an hour' do
          let(:last) { sizes(3.0) }

          it('is quiet') { expect(told).to eq([]) }
        end

        context 'with more than two in an hour' do
          let(:last) { sizes(2.5) }
          let(:why) { 'grew over 2.0 GB in 1 hour' }

          it('tells it') { expect(told).to eq([['hour|/dew/a', 2.5, why]]) }
        end

        context 'with a new folder' do
          let(:last) { { 'sizes' => {} } }

          it('counts from zero') { expect(told.first[1]).to eq(5.0) }
        end

        context 'with five and ten more in a day' do
          let(:day) { sizes(0, 20.0) }

          it('is quiet') { expect(told).to eq([]) }
        end

        context 'with more than ten in a day' do
          let(:day) { sizes(0, 19.5) }
          let(:why) { 'grew over 10.0 GB in 24 hours' }

          it('tells the home') { expect(told).to eq([['day|/dew', 10.5, why]]) }
        end

        context 'with a folder over five in a day' do
          let(:size) { 5.5 }
          let(:day) { sizes(0, 30.0) }
          let(:why) { 'grew over 5.0 GB in 24 hours' }

          it('tells it') { expect(told.last).to eq(['day|/dew/a', 5.5, why]) }
        end
      end
    end
  end
end
