require_relative '../../spec_helper'
require_relative '../../../lib/dude/minion'

module Dude
  class Minion
    describe Definitions do
      let(:cwd) { '/fixture/work' }
      let(:sut) { described_class.new('/fixture/.claude', cwd) }
      let(:home) { '/fixture/.claude/agents/walter.md' }
      let(:project) { '/fixture/work/.claude/agents/walter.md' }
      let(:found) { [] }
      let(:name) { 'walter' }
      let(:text) { sut.text(name) }

      before do
        stub(Files).exist? { |path| found.include?(path) }
        stub(Files).text(home) { 'of the home' }
        stub(Files).text(project) { 'of the project' }
      end

      it('is empty with no file') { expect(text).to eq '' }

      context 'when the home has the file' do
        let(:found) { [home] }

        it('is the one of the home') { expect(text).to eq 'of the home' }

        context 'with no cwd' do
          let(:cwd) { nil }

          it('is still of the home') { expect(text).to eq 'of the home' }
        end

        context 'with no name' do
          let(:name) { nil }
          let(:found) { ['/fixture/.claude/agents/.md'] }

          it('is empty') { expect(text).to eq '' }
        end
      end

      context 'when the project has the file too' do
        let(:found) { [home, project] }

        it('is the one of the project') { expect(text).to eq 'of the project' }
      end

      context 'when the file cannot be read' do
        let(:name) { 'broken' }
        let(:broken) { '/fixture/.claude/agents/broken.md' }
        let(:found) { [broken] }

        before { stub(Files).text(broken) { nil } }

        it('is not known') { expect(text).to be_nil }
      end
    end
  end
end
