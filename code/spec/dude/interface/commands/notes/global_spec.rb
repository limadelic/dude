require_relative '../../../../spec_helper'
require 'dude/interface/commands/notes/global'
require 'dude/local/recap/lock'

module Dude
  module Interface
    module Commands
      module Notes
        describe Global do
          let(:texts) { Local::Text }
          let(:path) { '/fixture/home/CLAUDE.md' }
          let(:claude_path) { '/fixture/home/.claude/CLAUDE.md' }
          let(:document) { Object.new }
          let(:sut) { described_class.new(path) }
          let(:doc_path) { Local::Path.new(path) }
          let(:doc_claude) { Local::Path.new(claude_path) }
          let(:missing) do
            'no global yet, write your rules in ~/.claude/CLAUDE.md'
          end
          let(:unreadable) { 'cannot read the global CLAUDE.md' }
          let(:lock) { Object.new }

          before do
            stub(Local::Recap::Lock).key { 'lock/key' }
            stub(Local::Recap::Lock).new { lock }
            stub(lock).call { |&block| block.call }
          end

          def locked
            mock(Local::Recap::Lock).new('lock/key') { lock }
            mock(lock).call { |&block| block.call }
          end

          describe '#run' do
            def numbered_doc(file)
              mock(Document).new(file, missing, unreadable, numbered: true) do
                document
              end
            end

            context 'with no words' do
              before do
                numbered_doc(doc_path)
                mock(document).run([])
              end

              it('prints the whole file') { sut.run([]) }
            end

            context 'with words' do
              before do
                numbered_doc(doc_path)
                mock(document).run(%w[baby steps])
              end

              it('prints the section named by the words') do
                sut.run(%w[baby steps])
              end
            end

            context 'with rm and numbers' do
              before do
                stub(Env).tilde(path) { '~/.claude/CLAUDE.md' }
                numbered_doc(doc_path)
                locked
                mock(document).cut(%w[baby steps], [4, 2, 67]) { 'cut' }
                mock(texts).write(path, 'cut')
                mock(Terminal).puts('~/.claude/CLAUDE.md')
              end

              it('cuts the numbers and puts the file') do
                sut.run(%w[baby steps rm 4 2 67])
              end
            end

            context 'with rm and no number' do
              let(:no_number) do
                'rm takes item numbers, try: dude global baby rm 1'
              end

              it('refuses') { expect_abort(no_number) { sut.run(%w[baby rm]) } }
            end

            context 'with rm and a word that is no number' do
              let(:usage) { 'Usage: dude FILTERS [COMMAND]' }

              def refuse(words)
                expect_abort(usage) { sut.run(words) }
              end

              it('refuses 2abc') { refuse(%w[baby rm 2abc]) }
              it('refuses 1.5') { refuse(%w[baby rm 1.5]) }
              it('refuses x') { refuse(%w[baby rm x]) }
            end

            context 'with rm and no section word' do
              let(:usage) { 'Usage: dude FILTERS [COMMAND]' }

              it('refuses') { expect_abort(usage) { sut.run(%w[rm 1]) } }
            end

            context 'with add and no words' do
              let(:words) { %w[rules add] }
              let(:no_words) do
                'add takes the words, try: dude global rules add WORDS'
              end

              it('refuses') { expect_abort(no_words) { sut.run(words) } }
            end

            context 'with add and words' do
              let(:words) { %w[rules add ask dude] }
              let(:append) { Object.new }
              let(:regions) { Object.new }
              let(:eli) { '/fixture/home/.eli.yml' }

              before do
                stub(Env).tilde(path) { '~/.claude/CLAUDE.md' }
                stub(Files).file?(path) { true }
                stub(Files).binread(path) { "# Rules\n" }
                locked
                mock(Local::Section::Regions).new(eli) { regions }
                mock(Local::Section::Append).new(["# Rules\n"], regions) do
                  append
                end
                mock(append).call('rules', "- ask dude\n") { ['added'] }
                mock(texts).write(path, 'added')
                mock(Terminal).puts('~/.claude/CLAUDE.md')
              end

              it('adds the words as an item') { sut.run(words) }
            end

            context 'with add and a UTF-8 title in the file' do
              let(:words) { %w[café add señor] }
              let(:append) { Object.new }
              let(:regions) { Object.new }
              let(:eli) { '/fixture/home/.eli.yml' }
              let(:lines) { ["# Café\n", "- café\n"] }

              before do
                stub(Env).tilde(path) { '~/.claude/CLAUDE.md' }
                stub(Files).file?(path) { true }
                stub(Files).binread(path) { "# Café\n- café\n".b }
                locked
                mock(Local::Section::Regions).new(eli) { regions }
                mock(Local::Section::Append).new(lines, regions) do
                  append
                end
                mock(append).call('café', "- señor\n") { ['added'] }
                mock(texts).write(path, 'added')
                mock(Terminal).puts('~/.claude/CLAUDE.md')
              end

              it('reads the file as UTF-8') { sut.run(words) }
            end

            context 'with add and no file' do
              let(:words) { %w[rules add x] }

              before { stub(Files).file?(path) { false } }

              it('refuses') { expect_abort(missing) { sut.run(words) } }
            end

            context 'with add and an unreadable file' do
              let(:words) { %w[rules add x] }

              before do
                stub(Files).file?(path) { true }
                stub(Files).binread(path) { raise Files::Refused }
              end

              it('refuses') { expect_abort(unreadable) { sut.run(words) } }
            end

            context 'with no path given' do
              let(:sut) { described_class.new }

              before do
                stub(Env).home { '/fixture/home' }
                numbered_doc(doc_claude)
                mock(document).run([])
              end

              it('reads the global file in the claude home') { sut.run([]) }
            end
          end

          describe '#section?' do
            before do
              mock(Document).new(doc_path, '', '') { document }
              mock(document).found?(%w[git], whole: false) { true }
            end

            it('finds the section') { expect(sut.section?(%w[git])).to be true }
          end

          describe 'the file' do
            let(:text) { "# Rules\n\n- one\n" }
            let(:edited) { "# Rules\n\n- one\n\n# Added\n\n- two\n" }

            before { stub(Files).file?(path) { true } }

            context 'when only read' do
              before do
                mock(Files).binread(path) { text }
                mock(Terminal).print(text)
                dont_allow(texts).write
                dont_allow(Files).binwrite
                dont_allow(Files).open
                dont_allow(Files).mkdir_p
              end

              it('never changes the file') { sut.run([]) }
            end

            context 'when only read as a section' do
              before do
                mock(Files).binread(path) { text }
                mock(Terminal).puts("# Rules\n\n1  one\n")
                dont_allow(texts).write
                dont_allow(Files).binwrite
                dont_allow(Files).open
                dont_allow(Files).mkdir_p
              end

              it('puts nothing in home') { sut.run(%w[rules]) }
            end

            context 'when read again after an edit' do
              before do
                mock(Files).binread(path) { text }
                mock(Files).binread(path) { edited }
              end

              def reads_twice
                [sut.section?(%w[added]), sut.section?(%w[added])]
              end

              it('reads an edit') { expect(reads_twice).to eq [false, true] }
            end
          end
        end
      end
    end
  end
end
