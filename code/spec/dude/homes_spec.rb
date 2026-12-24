require_relative '../spec_helper'
require_relative '../../lib/dude/homes'

describe Dude::Homes do
  include RR::DSL

  let(:folder) { '/fixture/fig' }
  let(:silos) { '/fixture/fig/.claude/silos/robin' }
  let(:dudes) { '/fixture/fig/.claude/dudes/robin' }

  before { stub(File).exist?(anything) { false } }

  describe '.make' do
    it 'is the dudes home of the name in the folder' do
      expect(described_class.make(folder, 'robin')).to eq(dudes)
    end
  end

  describe '.existing' do
    it 'is the dudes home when it is on disk' do
      stub(File).exist?(dudes) { true }
      expect(described_class.existing(folder, 'robin')).to eq(dudes)
    end

    it 'is the silos home when only the silos home is on disk' do
      stub(File).exist?(silos) { true }
      expect(described_class.existing(folder, 'robin')).to eq(silos)
    end

    it 'is the dudes home when neither home is on disk' do
      expect(described_class.existing(folder, 'robin')).to eq(dudes)
    end
  end

  describe '.start' do
    it 'is the folder above a silos home' do
      expect(described_class.start(silos)).to eq('/fixture/fig')
    end

    it 'is the folder above a dudes home' do
      expect(described_class.start(dudes)).to eq('/fixture/fig')
    end

    it 'is the folder above a cwd inside a home' do
      expect(described_class.start("#{silos}/src")).to eq('/fixture/fig')
    end

    it 'is the path itself when it is no home' do
      expect(described_class.start('/fixture/fig')).to eq('/fixture/fig')
    end
  end

  describe '.home?' do
    it 'is true for a path in the silos folder' do
      expect(described_class.home?(silos)).to be true
    end

    it 'is true for a path in the dudes folder' do
      expect(described_class.home?(dudes)).to be true
    end

    it 'is false for the dudes folder itself' do
      expect(described_class.home?('/fixture/fig/.claude/dudes')).to be false
    end

    it 'is false for a folder with no home parent' do
      expect(described_class.home?('/fixture/fig')).to be false
    end
  end
end
