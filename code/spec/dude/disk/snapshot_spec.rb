require_relative '../../spec_helper'
require_relative '../../../lib/dude/disk/snapshot'

module Dude
  module Disk
    describe Snapshot do
      let(:folders) { Object.new }
      let(:blocks) do
        { '/dew/a' => 1_572_864, '/dew' => 2_097_152, '/fig' => 1049 }
      end
      let(:status) { Object.new }
      let(:times) { [Time.at(1000), Time.at(1002.34)] }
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
        stub(clock).now { times.shift }
        blocks.each do |path, size|
          stub(Shell).capture3('du', '-sk', path) do
            ["#{size}\t#{path}", '', status]
          end
        end
      end

      it('has the sizes in GB') do
        expect(described_class.new(folders).take).to eq(snap)
      end
    end
  end
end
