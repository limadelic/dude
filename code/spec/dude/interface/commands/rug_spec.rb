require_relative '../../../spec_helper'
require 'dude/interface/commands/rug'

module Dude
  module Interface
    module Commands
      describe Rug do
        Unreachable = Rug::Unreachable
        let(:github) { Object.new }
        let(:sut) { described_class.new }
        let(:no_md) { 'no CLAUDE.md in limadelic/dude' }
        let(:usage) do
          'Usage: dude rug [global] SECTION cp [N...] [local SECTION]'
        end
        let(:own) { Object.new }
        let(:lines) { Object.new }
        let(:global) { %w[global] }
        let(:rug_repo) { 'limadelic/dude' }

        before do
          stub(Rug::Github).new { github }
          stub(Rug::Choice).repo { rug_repo }
        end

        context 'with a repo word that is the rug' do
          let(:rug_repo) { 'walter/rug' }

          before do
            dont_allow(Rug::Choice).save
            mock(Terminal).puts('rug: walter/rug')
          end

          it('prints the rug') { sut.run(%w[walter/rug]) }
        end

        context 'with a repo word that is another repo' do
          before do
            stub(github).file('walter/rug', 'CLAUDE.md') { 'text' }
            mock(Rug::Choice).save('walter/rug')
            mock(Terminal).puts('rug: walter/rug')
          end

          it('keeps the repo and prints it') { sut.run(%w[walter/rug]) }
        end

        context 'with a repo word that has no CLAUDE.md' do
          let(:nope) { 'no CLAUDE.md in walter/nope' }

          before do
            stub(github).file('walter/nope', 'CLAUDE.md') { nil }
            stub(github).file('walter/nope', '.claude/CLAUDE.md') { nil }
            dont_allow(Rug::Choice).save
          end

          it('says no CLAUDE.md and keeps the rug') do
            expect_abort(nope) { sut.run(%w[walter/nope]) }
          end
        end

        context 'with a repo word and GitHub not answering' do
          before do
            stub(github).file { raise Unreachable }
            dont_allow(Rug::Choice).save
          end

          it('says GitHub does not answer') do
            expect_abort('GitHub does not answer') { sut.run(%w[walter/rug]) }
          end
        end

        context 'with the global of the picked repo' do
          let(:rug_repo) { 'walter/rug' }

          before do
            stub(github).file('walter/rug', 'CLAUDE.md') { 'walter' }
            mock(Terminal).print('walter')
          end

          it('prints the global of the picked repo') { sut.run(global) }
        end

        context 'with the cp word and the picked repo' do
          let(:rug_repo) { 'walter/rug' }
          let(:copy) { Object.new }
          let(:src) { Object.new }

          before do
            stub(Rug::Source).new('walter/rug') { src }
            stub(Rug::Copy).new(src, 'no CLAUDE.md in walter/rug') { copy }
            mock(copy).run
          end

          it('copies the global of the picked repo') { sut.run(%w[global cp]) }
        end

        context 'with no words' do
          before { mock(Terminal).puts('rug: limadelic/dude') }

          it('prints the rug repo') { sut.run([]) }
        end

        it('aborts on cp alone') { expect_abort(usage) { sut.run(%w[cp]) } }

        context 'with a section' do
          let(:md) { "# Rules\n\n- one\n- two\n" }

          before do
            stub(github).file('limadelic/dude', 'CLAUDE.md') { md }
            mock(Terminal).puts("# Rules\n\n1  one\n2  two\n")
          end

          it('prints the section numbered') { sut.run(%w[rules]) }
        end

        context 'with the global at the first path' do
          before do
            stub(github).file('limadelic/dude', 'CLAUDE.md') { 'text' }
            mock(Terminal).print('text')
          end

          it('prints the global') { sut.run(global) }
        end

        context 'with a line that is not ascii' do
          before do
            stub(github).file('limadelic/dude', 'CLAUDE.md') { "- ⑂ one\n".b }
            mock(Terminal).print("- ⑂ one\n")
          end

          it('prints the global as utf-8') { sut.run(global) }
        end

        context 'with the global at the second path' do
          before do
            stub(github).file('limadelic/dude', 'CLAUDE.md') { nil }
            stub(github).file('limadelic/dude', '.claude/CLAUDE.md') { 'x' }
            mock(Terminal).print('x')
          end

          it('prints the global') { sut.run(global) }
        end

        context 'with no CLAUDE.md' do
          before do
            stub(github).file('limadelic/dude', 'CLAUDE.md') { nil }
            stub(github).file('limadelic/dude', '.claude/CLAUDE.md') { nil }
          end

          it('says no CLAUDE.md') { expect_abort(no_md) { sut.run(global) } }
        end

        context 'with the cp word' do
          let(:copy) { Object.new }
          let(:src) { Object.new }

          before do
            stub(Rug::Source).new('limadelic/dude') { src }
            stub(Rug::Copy).new(src, no_md) { copy }
            mock(copy).run
          end

          it('copies the global') { sut.run(%w[global cp]) }
        end

        context 'with numbers after the cp word' do
          let(:lines) { Object.new }

          before do
            stub(Rug::Lines).new { lines }
            mock(lines).run(%w[rules], [3, 7])
          end

          it('copies the lines') { sut.run(%w[rules cp 3 7]) }
        end

        context 'with numbers after the cp word of the global' do
          before do
            stub(Rug::Lines).new { lines }
            mock(lines).run(%w[rules], [3, 7])
          end

          it { sut.run(%w[global rules cp 3 7]) }
        end

        context 'with numbers and a local section' do
          let(:to) { { file: '/tmp/t/local.md', section: 'Todo' } }

          before do
            stub(own).path { '/tmp/t/local.md' }
            stub(Local::CallerLocal).new { own }
            stub(Local::Body).heading('todos') { 'Todo' }
            stub(Rug::Lines).new(anything, **to) { lines }
            mock(lines).run(%w[rules], [3, 7])
          end

          it('copies the lines') { sut.run(%w[rules cp 3 7 local todos]) }
        end

        context 'with no numbers and a local section' do
          let(:to) { { file: '/tmp/t/local.md', section: 'Todo' } }

          before do
            stub(own).path { '/tmp/t/local.md' }
            stub(Local::CallerLocal).new { own }
            stub(Local::Body).heading('todos') { 'Todo' }
            stub(Rug::Lines).new(anything, **to) { lines }
            mock(lines).run(%w[rules], [])
          end

          it('copies all lines') { sut.run(%w[rules cp local todos]) }
        end

        context 'with the riley section as the local section' do
          before { stub(Local::Body).heading('riley') { 'Riley' } }

          it('aborts on the usage') do
            expect_abort(usage) { sut.run(%w[rules cp 1 local riley]) }
          end
        end

        context 'with no local for the caller' do
          let(:no_folder) { Local::Block::NO_FOLDER }

          before do
            stub(own).path { nil }
            stub(own).name { nil }
            stub(Local::CallerLocal).new { own }
            stub(Local::Body).heading('todos') { 'Todo' }
          end

          it('says where to start a local') do
            expect_abort(no_folder) { sut.run(%w[rules cp 1 local todos]) }
          end
        end

        it('aborts on a word that is no number') do
          expect_abort(usage) { sut.run(%w[rules cp three]) }
        end

        it { expect_abort(usage) { sut.run(%w[rules cp three local todos]) } }

        context 'with a named caller that has no local' do
          let(:no_folder) { 'no local for walter' }

          before do
            stub(Local::Block).missing('walter') { no_folder }
            stub(own).path { nil }
            stub(own).name { 'walter' }
            stub(Local::CallerLocal).new { own }
          end

          it { expect_abort(no_folder) { sut.run(%w[rules cp 1 local todos]) } }
        end

        context 'with GitHub not answering' do
          before { stub(github).file { raise Unreachable } }

          it('says GitHub does not answer') do
            expect_abort('GitHub does not answer') { sut.run(global) }
          end
        end
      end
    end
  end
end
