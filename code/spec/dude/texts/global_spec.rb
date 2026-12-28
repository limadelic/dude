require_relative '../../spec_helper'
require 'dude/texts/global'

describe Dude::Texts::Global do
  include RR::DSL

  let(:path) { '/fixture/home/CLAUDE.md' }
  let(:claude_path) { '/fixture/home/.claude/CLAUDE.md' }
  let(:document) { Object.new }
  let(:sut) { described_class.new(path) }
  let(:missing) { 'failed: no global CLAUDE.md' }
  let(:unreadable) { 'failed: cannot read the global CLAUDE.md' }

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
        stub(Dir).home { '/fixture/home' }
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

  describe 'the file' do
    let(:text) { "# Rules\n\n- one\n" }
    let(:edited) { "# Rules\n\n- one\n\n# Added\n\n- two\n" }

    before { stub(File).file?(path) { true } }

    def prints(words) = expect { sut.run(words) }

    context 'when only read' do
      before do
        mock(File).binread(path) { text }
        dont_allow(File).write
        dont_allow(File).binwrite
        dont_allow(File).open
        dont_allow(Dir).mkdir
      end

      it('never changes the file') { prints([]).to output(text).to_stdout }
      it('puts nothing in home') { prints(%w[rules]).to output(text).to_stdout }
    end

    context 'when read again after an edit' do
      before do
        mock(File).binread(path) { text }
        mock(File).binread(path) { edited }
      end

      def reads_twice = [sut.section?(%w[added]), sut.section?(%w[added])]

      it('reads an edit') { expect(reads_twice).to eq [false, true] }
    end
  end
end
