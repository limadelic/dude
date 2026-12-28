require_relative '../../spec_helper'
require_relative '../../../lib/dude/dom/folder'

describe Dude::Dom::Folder do
  include RR::DSL

  let(:sut) { described_class.new(files) }
  let(:files) { Object.new }

  describe '#path' do
    before { stub(env).here { '/fixture/zulu' } }

    it('is where you are') { expect(sut.path).to eq('/fixture/zulu') }
  end

  describe '#link' do
    let(:links) { [%w[/fixture/zulu zulu], ['zulu', 'zulu  🦓']] }

    before do
      stub(env).home { '/h' }
      mock(files).mkdir_p('/h/dom').ordered
      mock(files).symlink('/fixture/zulu', '/h/dom/zulu').ordered
      mock(files).symlink('zulu', '/h/dom/zulu  🦓').ordered
    end

    it('makes the dom folder, then each link') { sut.link(links) }
  end

  context 'with the real folders' do
    let(:sut) { described_class.new }

    describe '#link' do
      before do
        stub(env).home { '/h' }
        stub(Dude::Files).mkdir_p
        mock(Dude::Files).symlink('fig', '/h/dom/fig')
      end

      it('makes the link on the disk') { sut.link([%w[fig fig]]) }
    end

    describe '#link of a fork' do
      before do
        stub(env).home { '/h' }
        stub(Dude::Files).mkdir_p
        mock(Dude::Files).symlink('fig', '/h/dom/fig ⑂ feat')
      end

      let(:fork) { 'fig ⑂ feat' }

      it('makes the fork link on the disk') { sut.link([['fig', fork]]) }
    end
  end
end
