require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/usage/disk/measure'

module Dude
  module Usage
    module Disk
      describe Measure do
        let(:lock) { Object.new }
        let(:store) { Object.new }
        let(:folders) { Object.new }
        let(:snap) do
          {
            'at' => 1000, 'sizes' => { '/dew/abcd1234' => 6.0 },
            'totals' => { 'claude' => 6.0, 'tmp' => 0.0 }
          }
        end
        let(:measure) { described_class.new(lock, store, folders) }

        before do
          stub(folders).home { '/dew' }
          stub(folders).tmp { '/fig' }
          stub(lock).hold.yields
          stub(store).state { {} }
          stub(store).dudes { { 'walter' => { 'id' => 'abcd1234' } } }
          stub(Snapshot).new(folders).stub!.take { snap }
          mock(store).log(satisfy { |lines| lines.first.end_with?("walter\n") })
          mock(store).save(hash_including('last' => snap)) { :saved }
        end

        it('writes the log and the state') { measure.call }
      end
    end
  end
end
