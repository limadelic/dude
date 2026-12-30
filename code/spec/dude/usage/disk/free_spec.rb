require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/usage/disk/free'

module Dude
  module Usage
    module Disk
      describe Free do
        let(:free) { described_class.new }
        let(:blocks) { 121_424_052 }
        let(:table) do
          <<~DF
            Filesystem 1024-blocks Used Available Capacity Mounted on
            /dev/disk3 971350180 827195092 #{blocks} 88% /dew
          DF
        end

        before { stub(Env).home { '/dew' } }
        before { mock(Shell).capture2('df', '-Pk', '/dew') { [table, nil] } }

        it('is the free space in whole GB') { expect(free.size).to eq(116) }

        context 'under a half' do
          let(:blocks) { 120_900_813 }

          it('rounds down') { expect(free.size).to eq(115) }
        end
      end
    end
  end
end
