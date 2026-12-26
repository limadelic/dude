require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/birth/start_folder'

describe Dude::Dudes::Birth::StartFolder do
  include RR::DSL

  let(:registry) { Object.new }
  let(:doms) { { 'plum' => { 'path' => '/fixture/plum' } } }
  let(:roster) do
    {
      'finch' => { 'home' => '/fixture/loon/.claude/silos/finch' },
      'wren' => { 'home' => '/fixture/loon/.claude/dudes/wren' }
    }
  end

  before do
    stub(registry).doms { doms }
    stub(registry).roster { roster }
  end

  describe '.of' do
    it 'gives the path of the dom when the dude has a dom' do
      expect(described_class.of('otter', 'plum', registry))
        .to eq('/fixture/plum')
    end

    it 'gives the folder above the dude folder when the dude has no dom' do
      expect(described_class.of('finch', nil, registry)).to eq('/fixture/loon')
    end

    it 'gives the folder above the dudes folder when the dude has no dom' do
      expect(described_class.of('wren', nil, registry)).to eq('/fixture/loon')
    end

    it 'gives nil when the dude has no dom and no home' do
      expect(described_class.of('moth', nil, registry)).to be_nil
    end
  end
end
