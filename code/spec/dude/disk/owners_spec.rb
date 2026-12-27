require_relative '../../spec_helper'
require_relative '../../../lib/dude/disk/owners'

describe Dude::Disk::Owners do
  let(:dudes) { { 'donny' => {}, 'walter' => { 'id' => 'abcd1234-ef' } } }
  let(:owners) { described_class.new(dudes) }

  it('knows the dude') { expect(owners.of('/fig/abcd1234')).to eq('walter') }

  it('has none for others') { expect(owners.of('/fig/bowling12')).to eq('-') }

  it('has none for a short name') { expect(owners.of('/fig/abcd')).to eq('-') }
end
