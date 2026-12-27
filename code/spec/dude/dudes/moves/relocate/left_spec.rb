require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/moves/relocate/dom'

describe Dude::Dudes::Moves::Relocate::Dom do
  include RR::DSL

  let(:sut) { described_class.new('wren', 'fig', 'plum', '/wren', files) }
  let(:files) { Object.new }
  let(:path) { '/wren/CLAUDE.md' }

  before do
    stub(files).file?(path) { true }
    stub(files).binread(path) { "You are wren, a solo of fig.\nkeep".b }
  end

  describe 'a CLAUDE.md that cannot be written' do
    before { stub(files).binwrite { raise Errno::EACCES } }

    it 'says that it is left and raises nothing' do
      expect { sut.call }.to output("left: #{path}\n").to_stdout
    end
  end

  describe 'a CLAUDE.md that can be written' do
    let(:text) { "You are wren, a solo of plum.\nkeep" }

    before { mock(files).binwrite(path, text.b) }

    it('prints nothing') { expect { sut.call }.not_to output.to_stdout }
  end
end
