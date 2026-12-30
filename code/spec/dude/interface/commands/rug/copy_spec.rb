require_relative '../../../../spec_helper'
require 'dude/interface/commands/rug/copy'

module Dude
  module Interface
    module Commands
      describe Rug::Copy do
        let(:dir) { '/fixture/home/.claude' }
        let(:path) { '/fixture/home/.claude/CLAUDE.md' }
        let(:source) { Object.new }
        let(:no_md) { 'no CLAUDE.md in limadelic/dude' }
        let(:have) { 'there is a global already, nothing copied' }
        let(:sut) { described_class.new(source, no_md) }

        before do
          stub(Env).claude { dir }
          stub(Files).exist?(path) { false }
          stub(Files).symlink?(path) { false }
        end

        context 'when a global file is there' do
          before do
            stub(Files).exist?(path) { true }
            dont_allow(Files).replace
          end

          it('says so') { expect_abort(have) { sut.run } }
        end

        context 'when a global link is there' do
          before do
            stub(Files).symlink?(path) { true }
            dont_allow(Files).replace
          end

          it('says so') { expect_abort(have) { sut.run } }
        end

        context 'when the repo has no CLAUDE.md' do
          before do
            stub(source).present? { false }
            dont_allow(Files).replace
          end

          it('says no CLAUDE.md') { expect_abort(no_md) { sut.run } }
        end

        context 'when the repo has a CLAUDE.md' do
          before do
            stub(source).present? { true }
            stub(source).text { 'rules' }
            mock(Files).mkdir_p(dir)
            mock(Files).replace(path, 'rules')
            mock(Terminal).puts('copied: global')
          end

          it('copies the global') { sut.run }
        end
      end
    end
  end
end
