require_relative '../../../../spec_helper'
require 'dude/interface/commands/rug/lines'
require 'dude/interface/commands/notes/document'
require 'dude/local/recap/lock'

module Dude
  module Interface
    module Commands
      describe Rug::Lines do
        Heading = Notes::Document::Heading
        Recap = Local::Recap
        Lock = Recap::Lock
        let(:doc) { Object.new }
        let(:lock) { Object.new }
        let(:head) { Heading.new(0, 1, 'Rules') }
        let(:part) { ["# Rules\n", "- one\n", "- two\n"] }
        let(:path) { '/tmp/claude/CLAUDE.md' }
        let(:text) { nil }
        let(:real) { path }
        let(:numbers) { [2] }
        let(:sut) { described_class.new(doc) }
        subject { sut.run(%w[rules], numbers) }

        before do
          stub(doc).take(%w[rules]) { [head, part] }
          stub(Env).claude { '/tmp/claude' }
          stub(Files).mkdir_p
          stub(Files).found(path, encoding: 'UTF-8') { text }
          stub(Files).real(path) { real }
          stub(Lock).key { 'lock/key' }
          stub(Lock).new { lock }
          stub(lock).call { |&block| block.call }
        end

        context 'with the section there' do
          let(:text) { "# Rules\n- old\n" }

          before do
            mock(Files).write(path, "# Rules\n- old\n- two\n")
            mock(Terminal).puts('copied: 2')
          end

          it('copies the line to the end') { subject }
        end

        context 'with no file' do
          before do
            mock(Files).write(path, "# Rules\n- two\n")
            mock(Terminal).puts('copied: 2')
          end

          it('makes the section') { subject }
        end

        context 'with a number given twice' do
          let(:numbers) { [2, 2] }

          before do
            mock(Files).write(path, "# Rules\n- two\n")
            mock(Terminal).puts('copied: 2')
          end

          it('copies the line once') { subject }
        end

        context 'with the line there' do
          let(:text) { "# Rules\n- two\n" }

          before do
            dont_allow(Files).write
            mock(Terminal).puts('there already: 2')
          end

          it('says it is there already') { subject }
        end

        context 'with the same key there' do
          let(:part) { ["# Rules\n", "- key: a\n"] }
          let(:text) { "# Rules\n- key: b\n" }
          let(:numbers) { [1] }

          before do
            dont_allow(Files).write
            mock(Terminal).puts('there already: 1')
          end

          it('keeps the line with the key') { subject }
        end

        context 'with the same key in another section' do
          let(:part) { ["# Rules\n", "- key: a\n"] }
          let(:text) { "# Other\n- key: b\n" }
          let(:numbers) { [1] }
          let(:wrote) { "# Other\n- key: b\n\n# Rules\n- key: a\n" }

          before do
            mock(Files).write(path, wrote)
            mock(Terminal).puts('copied: 1')
          end

          it('copies it to its own section') { subject }
        end

        context 'with a line of a subsection' do
          let(:part) { ["# Rules\n", "- one\n", "## Sub\n", "- two\n"] }
          let(:text) { "# Rules\n- one\n" }

          before do
            mock(Files).write(path, "# Rules\n- one\n\n## Sub\n- two\n")
            mock(Terminal).puts('copied: 2')
          end

          it('copies it to the subsection') { subject }
        end

        context 'with a subsection and its parent in the home' do
          let(:part) { ["# Rules\n", "- one\n", "## Sub\n", "- two\n"] }
          let(:text) { "# Rules\n- one\n\n# Other\n- x\n" }
          let(:wrote) { "# Rules\n- one\n\n## Sub\n- two\n\n# Other\n- x\n" }

          before do
            mock(Files).write(path, wrote)
            mock(Terminal).puts('copied: 2')
          end

          it('copies it to the end of the parent') { subject }
        end

        context 'with a sub line and no parent in the home' do
          let(:part) { ["# Rules\n", "## Sub\n", "- two\n"] }
          let(:text) { "# Zed\n- z\n" }
          let(:numbers) { [1] }
          let(:wrote) { "# Zed\n- z\n\n# Rules\n\n## Sub\n- two\n" }

          before do
            mock(Files).write(path, wrote)
            mock(Terminal).puts('copied: 1')
          end

          it('makes the parent above the sub') { subject }
        end

        context 'with other text around the section' do
          let(:text) { "Words\n\n# Rules\n- old\n\n# Other\n- x\n" }
          let(:wrote) { "Words\n\n# Rules\n- old\n- two\n\n# Other\n- x\n" }

          before do
            mock(Files).write(path, wrote)
            mock(Terminal).puts('copied: 2')
          end

          it('keeps the other text') { subject }
        end

        context 'with other text and no section' do
          let(:text) { "# Other\n- x\n" }

          before do
            mock(Files).write(path, "# Other\n- x\n\n# Rules\n- two\n")
            mock(Terminal).puts('copied: 2')
          end

          it('keeps the other text above the new section') { subject }
        end

        context 'with no newline at the end of the file' do
          let(:text) { "# Rules\n- old" }

          before do
            mock(Files).write(path, "# Rules\n- old\n- two\n")
            mock(Terminal).puts('copied: 2')
          end

          it('ends the old text with a newline first') { subject }
        end

        context 'with a part with no newline at its end' do
          let(:part) { ["# Rules\n", "- two"] }
          let(:text) { "# Rules\n- old\n# Other\n" }
          let(:numbers) { [1] }

          before do
            mock(Files).write(path, "# Rules\n- old\n- two\n# Other\n")
            mock(Terminal).puts('copied: 1')
          end

          it('ends the line with a newline') { subject }
        end

        context 'with an empty line at the end of the file' do
          let(:text) { "# Rules\n- old\n\n" }

          before do
            mock(Files).write(path, "# Rules\n- old\n- two\n")
            mock(Terminal).puts('copied: 2')
          end

          it('leaves no empty line at the end') { subject }
        end

        context 'with a home that is not ascii' do
          let(:text) { "# Rules\n- ⑂ old\n" }

          before do
            mock(Files).write(path, "# Rules\n- ⑂ old\n- two\n")
            mock(Terminal).puts('copied: 2')
          end

          it('keeps the utf-8 text') { subject }
        end

        context 'with the global a link' do
          let(:text) { "# Rules\n- old\n" }
          let(:real) { '/tmp/dotfiles/CLAUDE.md' }

          before do
            mock(Files).write(real, "# Rules\n- old\n- two\n")
            mock(Terminal).puts('copied: 2')
          end

          it('writes the real file') { subject }
        end

        context 'with a file it cannot read' do
          let(:found) { raise Files::Refused }

          before do
            stub(Files).found(path, encoding: 'UTF-8') { found }
            dont_allow(Files).write
          end

          it 'raises and writes nothing' do
            expect { subject }.to raise_error(Files::Refused)
          end
        end

        context 'with a heading in a code block of the rug' do
          let(:part) { ["# Rules\n", "```\n", "# Fake\n", "```\n", "- two\n"] }
          let(:numbers) { [1] }

          before do
            mock(Files).write(path, "# Rules\n- two\n")
            mock(Terminal).puts('copied: 1')
          end

          it('copies it under the section') { subject }
        end

        context 'with a heading in a code block of the home' do
          let(:text) { "```\n# Rules\n```\n" }

          before do
            mock(Files).write(path, "```\n# Rules\n```\n\n# Rules\n- two\n")
            mock(Terminal).puts('copied: 2')
          end

          it('makes the section below the block') { subject }
        end

        context 'with a sub line first and a parent line' do
          let(:part) { ["# Rules\n", "- one\n", "## Sub\n", "- two\n"] }
          let(:text) { "# Zed\n- z\n" }
          let(:numbers) { [2, 1] }
          let(:wrote) { "# Zed\n- z\n\n# Rules\n- one\n\n## Sub\n- two\n" }

          before do
            mock(Files).write(path, wrote)
            mock(Terminal).puts('copied: 2 1')
          end

          it('keeps the parent line above the sub') { subject }
        end

        context 'with a parent line and an old sub below it' do
          let(:part) { ["# Rules\n", "- one\n", "## Sub\n", "- two\n"] }
          let(:text) { "# Rules\n- old\n\n## Sub\n- s\n" }
          let(:numbers) { [1] }

          before do
            mock(Files).write(path, "# Rules\n- old\n- one\n\n## Sub\n- s\n")
            mock(Terminal).puts('copied: 1')
          end

          it('puts the line under the old parent line') { subject }
        end

        context 'with a key of a sub that the home lacks' do
          let(:part) { ["# Rules\n", "## Sub\n", "- key: b\n"] }
          let(:text) { "# Rules\n- key: a\n" }
          let(:numbers) { [1] }
          let(:wrote) { "# Rules\n- key: a\n\n## Sub\n- key: b\n" }

          before do
            mock(Files).write(path, wrote)
            mock(Terminal).puts('copied: 1')
          end

          it('copies the line to the new sub') { subject }
        end

        context 'with a key only in the sub of the parent' do
          let(:part) { ["# Rules\n", "- key: a\n", "## Sub\n", "- two\n"] }
          let(:text) { "# Rules\n- old\n\n## Sub\n- key: b\n" }
          let(:numbers) { [1] }
          let(:wrote) { "# Rules\n- old\n- key: a\n\n## Sub\n- key: b\n" }

          before do
            mock(Files).write(path, wrote)
            mock(Terminal).puts('copied: 1')
          end

          it('counts only the own lines of the parent') { subject }
        end

        context 'with no numbers' do
          let(:numbers) { [] }

          before do
            mock(Files).write(path, "# Rules\n- one\n- two\n")
            mock(Terminal).puts('copied: 1 2')
          end

          it('copies all the lines') { subject }
        end

        context 'with a local section' do
          let(:sut) { described_class.new(doc, file: path, section: 'Todo') }
          let(:text) { "## Todo\n- old\n" }

          before do
            mock(Files).write(path, "## Todo\n- old\n- two\n")
            mock(Terminal).puts('copied: 2')
          end

          it('copies the line to that section') { subject }
        end

        context 'with a local section that is not there' do
          let(:sut) { described_class.new(doc, file: path, section: 'Todo') }

          before do
            mock(Files).write(path, "## Todo\n- two\n")
            mock(Terminal).puts('copied: 2')
          end

          it('makes the section at the end') { subject }
        end

        context 'with two sub sections of the same level' do
          let(:part) { ["# Rules\n", "## One\n", "## Two\n", "- two\n"] }
          let(:text) { "# Rules\n- one\n" }
          let(:numbers) { [1] }

          before do
            mock(Files).write(path, "# Rules\n- one\n\n## Two\n- two\n")
            mock(Terminal).puts('copied: 1')
          end

          it('copies it under the later sub section') { subject }
        end

        context 'with a heading of the path in another section' do
          let(:part) { ["# Rules\n", "## How\n", "- two\n"] }
          let(:text) { "# Other\n## How\n- x\n\n# Rules\n- r\n" }
          let(:numbers) { [1] }
          let(:wrote) { "#{text}\n## How\n- two\n" }

          before do
            mock(Files).write(path, wrote)
            mock(Terminal).puts('copied: 1')
          end

          it('searches each heading under its parent') { subject }
        end

        context 'with a heading of the same title at another level' do
          let(:part) { ["# Rules\n", "- two\n"] }
          let(:text) { "# Other\n## Rules\n- x\n\n# Rules\n- r\n" }
          let(:numbers) { [1] }

          before do
            mock(Files).write(path, "#{text}- two\n")
            mock(Terminal).puts('copied: 1')
          end

          it('takes the heading of the same level') { subject }
        end

        context 'with a deep heading and no parent in the home' do
          let(:part) { ["# Rules\n", "## Sub\n", "### Deep\n", "- two\n"] }
          let(:text) { "# Rules\n- r\n\n# Zed\n- z\n" }
          let(:numbers) { [1] }
          let(:added) { "\n## Sub\n\n### Deep\n- two\n" }
          let(:wrote) { "# Rules\n- r\n#{added}\n# Zed\n- z\n" }

          before do
            mock(Files).write(path, wrote)
            mock(Terminal).puts('copied: 1')
          end

          it('makes the missing headings under the parent') { subject }
        end

        context 'with a local section and the line in another section' do
          let(:sut) { described_class.new(doc, file: path, section: 'Todo') }
          let(:part) { ["# Rules\n", "- two\n"] }
          let(:text) { "## Rules\n- two\n\n## Todo\n- old\n" }
          let(:numbers) { [1] }
          let(:wrote) { "## Rules\n- two\n\n## Todo\n- old\n- two\n" }

          before do
            mock(Files).write(path, wrote)
            mock(Terminal).puts('copied: 1')
          end

          it('copies it to that section') { subject }
        end

        context 'with no numbers and no items' do
          let(:part) { ["# Rules\n", "Words\n"] }
          let(:numbers) { [] }

          it('aborts') { expect_abort('no items in Rules') { subject } }
        end

        context 'with a lock on the file' do
          before do
            mock(Lock).new('lock/key') { lock }
            mock(lock).call { |&block| block.call }
            mock(Files).write(path, "# Rules\n- old\n- two\n")
            mock(Terminal).puts('copied: 2')
          end

          let(:text) { "# Rules\n- old\n" }

          it('reads and writes inside the lock') { subject }
        end

        context 'when the lock does not yield' do
          before do
            stub(lock).call { [[], []] }
            dont_allow(Files).found
            dont_allow(Files).write
          end

          it('reads and writes only in the lock') { subject }
        end

        context 'with a number not there' do
          let(:numbers) { [9] }

          it('aborts') { expect_abort('no item 9 in Rules') { subject } }
        end
      end
    end
  end
end
