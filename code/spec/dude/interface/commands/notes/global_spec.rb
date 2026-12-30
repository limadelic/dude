require_relative '../../../../spec_helper'
require 'dude/interface/commands/notes/global'

module Dude
  module Interface
    module Commands
      module Notes
        describe Global do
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

          describe '#run' do
            context 'with no words' do
              before do
                mock(Document).new(doc_path, missing, unreadable) { document }
                mock(document).run([])
              end

              it('prints the whole file') { sut.run([]) }
            end

            context 'with words' do
              before do
                mock(Document).new(doc_path, missing, unreadable) { document }
                mock(document).run(%w[baby steps])
              end

              it('prints the section named by the words') do
                sut.run(%w[baby steps])
              end
            end

            context 'with no path given' do
              let(:sut) { described_class.new }

              before do
                stub(Env).home { '/fixture/home' }
                mock(Document).new(doc_claude, missing, unreadable) do
                  document
                end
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
                dont_allow(Files).write
                dont_allow(Files).binwrite
                dont_allow(Files).open
                dont_allow(Files).mkdir_p
              end

              it('never changes the file') { sut.run([]) }
            end

            context 'when only read as a section' do
              before do
                mock(Files).binread(path) { text }
                mock(Terminal).puts(text)
                dont_allow(Files).write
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
