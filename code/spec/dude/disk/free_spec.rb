require_relative '../../spec_helper'
require_relative '../../../lib/dude/disk/free'

describe Dude::Disk::Free do
  include RR::DSL

  let(:free) { described_class.new('/dew') }
  let(:table) do
    <<~DF
      Filesystem 1024-blocks Used Available Capacity Mounted on
      /dev/disk3 971350180 827195092 121424052 88% /dew
    DF
  end

  before { mock(Open3).capture2('df', '-Pk', '/dew') { [table, nil] } }

  it('is the free space in whole GB') { expect(free.size).to eq(116) }
end
