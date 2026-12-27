require_relative '../spec_helper'
require_relative '../../lib/dude/homes'

describe Dude::Homes do
  include RR::DSL

  let(:folder) { '/fixture/fig' }
  let(:old) { '/fixture/fig/.claude/silos/robin' }
  let(:dudes) { '/fixture/fig/.claude/dudes/robin' }

  describe '.make' do
    it 'is the dudes home of the name in the folder' do
      expect(described_class.make(folder, 'robin')).to eq(dudes)
    end
  end

  describe '.existing' do
    before { stub(File).exist?(anything) { false } }

    it 'is the dudes home when it is on disk' do
      stub(File).exist?(dudes) { true }
      expect(described_class.existing(folder, 'robin')).to eq(dudes)
    end

    it 'is the silos home when only the silos home is on disk' do
      stub(File).exist?(old) { true }
      expect(described_class.existing(folder, 'robin')).to eq(old)
    end

    it 'is the dudes home when neither home is on disk' do
      expect(described_class.existing(folder, 'robin')).to eq(dudes)
    end
  end

  describe '.existing with the default files' do
    let(:found) { described_class.existing(folder, 'robin') }

    before { mock(File).exist?(old) { false } }

    it('is the dudes home with no silos home') { expect(found).to eq(dudes) }
  end

  describe '.start' do
    it 'is the folder above a silos home' do
      expect(described_class.start(old)).to eq('/fixture/fig')
    end

    it 'is the folder above a dudes home' do
      expect(described_class.start(dudes)).to eq('/fixture/fig')
    end

    it 'is the folder above a cwd inside a home' do
      expect(described_class.start("#{old}/src")).to eq('/fixture/fig')
    end

    it 'is the path itself when it is no home' do
      expect(described_class.start('/fixture/fig')).to eq('/fixture/fig')
    end
  end

  describe '.home?' do
    it 'is true for a path in the silos folder' do
      expect(described_class.home?(old)).to be true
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

  describe '.tilde' do
    before { stub(Dir).home { '/fixture/fig' } }

    it 'is a tilde for a path in the home' do
      expect(described_class.tilde('/fixture/fig/.claude/dudes/robin'))
        .to eq('~/.claude/dudes/robin')
    end

    it 'keeps a folder that only starts like the home whole' do
      expect(described_class.tilde('/fixture/fig-other/x'))
        .to eq('/fixture/fig-other/x')
    end

    it 'keeps a path outside the home whole' do
      expect(described_class.tilde('/elsewhere/x')).to eq('/elsewhere/x')
    end

    it 'keeps a home in the middle of a longer path whole' do
      expect(described_class.tilde('/elsewhere/fixture/fig/x'))
        .to eq('/elsewhere/fixture/fig/x')
    end

    it 'is a tilde for a home after a space, a quote, a bracket or a colon' do
      text = 'at /fixture/fig/x "/fixture/fig/y" (/fixture/fig/z)'
      expect(described_class.tilde(text)).to eq('at ~/x "~/y" (~/z)')
      expect(described_class.tilde('a:/fixture/fig/w')).to eq('a:~/w')
    end

    it 'is a tilde for a home after an equals sign, a comma or a semicolon' do
      expect(described_class.tilde('file=/fixture/fig/x')).to eq('file=~/x')
      expect(described_class.tilde('a,/fixture/fig/y;/fixture/fig/z'))
        .to eq('a,~/y;~/z')
    end

    it 'is a tilde for a home at a line start in a text' do
      expect(described_class.tilde("one\n/fixture/fig/x\n/fixture/fig-other/y"))
        .to eq("one\n~/x\n/fixture/fig-other/y")
    end

    it 'is a tilde for a home after a colour code' do
      expect(described_class.tilde("\e[31m/fixture/fig/x"))
        .to eq("\e[31m~/x")
    end

    it 'keeps a home right after a slash whole' do
      expect(described_class.tilde('file:///fixture/fig/x'))
        .to eq('file:///fixture/fig/x')
    end

    it 'keeps a home in a longer path of a text whole' do
      text = 'see /elsewhere/fixture/fig/x and /fixture/fig/y'
      expect(described_class.tilde(text))
        .to eq('see /elsewhere/fixture/fig/x and ~/y')
    end
  end
end
