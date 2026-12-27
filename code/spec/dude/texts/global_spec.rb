require_relative '../../spec_helper'
require 'dude/texts/global'

describe Dude::Texts::Global do
  include RR::DSL

  let(:path) { '/fixture/home/CLAUDE.md' }
  let(:claude_path) { '/fixture/home/.claude/CLAUDE.md' }
  let(:document) { Object.new }
  let(:sut) { described_class.new(path) }
  let(:missing) { 'no global CLAUDE.md' }
  let(:unreadable) { 'cannot read the global CLAUDE.md' }

  before { stub(Dir).home { '/fixture/home' } }

  describe '#run' do
    context 'with no words' do
      before do
        mock(Dude::Texts::Document).new(path, missing, unreadable) { document }
        mock(document).run([])
      end

      it('prints the whole file') { sut.run([]) }
    end

    context 'with words' do
      before do
        mock(Dude::Texts::Document).new(path, missing, unreadable) { document }
        mock(document).run(%w[baby steps])
      end

      it('prints the section named by the words') { sut.run(%w[baby steps]) }
    end

    context 'with no path given' do
      let(:sut) { described_class.new }

      before do
        mock(Dude::Texts::Document).new(claude_path, missing, unreadable) do
          document
        end
        mock(document).run([])
      end

      it('reads the global file in the claude home') { sut.run([]) }
    end
  end

  describe '#section?' do
    before do
      mock(Dude::Texts::Document).new(path, '', '') { document }
      mock(document).found?(%w[git]) { true }
    end

    it('finds the section') { expect(sut.section?(%w[git])).to be true }
  end
end
