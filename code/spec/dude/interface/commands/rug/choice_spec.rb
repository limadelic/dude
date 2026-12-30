require_relative '../../../../spec_helper'
require 'dude/interface/commands/rug/choice'

module Dude
  module Interface
    module Commands
      describe Rug::Choice do
        let(:path) { '/t/.claude/dude/rug.json' }
        let(:walter) { 'walter/rug' }

        before { stub(Env).rug { path } }

        describe 'repo' do
          subject(:repo) { described_class.repo }

          context 'with a file that keeps a repo' do
            before { stub(Files).text(path) { '{"repo":"walter/rug"}' } }

            it('is the repo of the file') { expect(repo).to eq walter }
          end

          context 'with no file' do
            before { stub(Files).text(path) { nil } }

            it('is the default repo') { expect(repo).to eq 'limadelic/dude' }
          end

          context 'with a file that is no json' do
            before { stub(Files).text(path) { '{"repo":' } }

            it('is the default repo') { expect(repo).to eq 'limadelic/dude' }
          end
        end

        describe 'save' do
          subject(:save) { described_class.save(walter) }

          before { mock(Files).save(path, { repo: walter }) { 'saved' } }

          it('keeps the repo in the file') { expect(save).to eq 'saved' }
        end
      end
    end
  end
end
