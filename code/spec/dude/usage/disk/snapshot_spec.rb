require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/usage/disk/snapshot'

module Dude
  module Usage
    module Disk
      describe Snapshot do
        let(:folders) { Object.new }
        let(:status) { Object.new }
        let(:times) { [Time.at(1000), Time.at(1002.34)] }
        let(:snapshot) { described_class.new(folders) }
        let(:totals) { [['claude', 2.0], ['tmp', 0.001]] }
        def take(&show) = snapshot.take(&show)
        let(:snap) do
          {
            'at' => 1000, 'duration_s' => 2.3, 'sizes' => { '/dew/a' => 1.5 },
            'totals' => { 'claude' => 2.0, 'tmp' => 0.001 }
          }
        end

        before do
          stub(folders).home { '/dew' }
          stub(folders).tmp { '/fig' }
          stub(folders).list { ['/dew/a'] }
          stub(Clock).now { times.shift }
          stub(Shell).capture3('du', '-k', '-d', '3', '/dew') do
            ["1572864\t/dew/a\n2097152\t/dew\n", '', status]
          end
          stub(Shell).capture3('du', '-k', '-d', '1', '/fig') do
            ["1049\t/fig\n", '', status]
          end
        end

        it('has the sizes in GB') do
          expect(described_class.new(folders).take).to eq(snap)
        end

        it('yields') do
          expect { |s| take(&s) }.to yield_successive_args(*totals)
        end
      end
    end
  end
end
