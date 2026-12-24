require_relative '../spec_helper'
require 'eli'
require_relative '../../lib/dude/helpers/eli_native'

describe Dude::Helpers::EliNative do
  include RR::DSL

  let(:cli) { Object.new }

  describe '.word?' do
    it 'takes global and pr' do
      expect(described_class.word?('global')).to be true
      expect(described_class.word?('pr')).to be true
    end

    it 'takes no other word' do
      expect(described_class.word?('junk')).to be false
    end
  end

  describe '#call' do
    it 'gives the code of the elint run of the word' do
      stub(::Eli::CLI).new(['pr']) { cli }
      stub(cli).run { 1 }
      expect(described_class.new('pr').call).to eq 1
    end
  end
end
