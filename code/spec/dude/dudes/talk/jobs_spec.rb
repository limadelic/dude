require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/talk/jobs'

module Dude
  module Dudes
    module Talk
      describe Jobs do
        before { stub(env).home.with_no_args { '/fixture/home' } }

        let(:id) { 'abcd1234' }
        let(:path) { "/fixture/home/.claude/jobs/#{id}/state.json" }
        let(:text) { '{"respawnFlags":[]}' }
        let(:sut) { described_class.new }

        context 'when the state file is there' do
          before { stub(files).text(path) { text } }

          it('gives the text of the state file') do
            expect(sut.read(id)).to eq text
          end
        end

        context 'when the state file is missing' do
          before { stub(files).text(path) { nil } }

          it('gives nil') { expect(sut.read(id)).to be_nil }
        end

        context 'when the state file cannot be read' do
          before { stub(files).read(path) { raise files.refused } }

          it('gives nil') { expect(sut.read(id)).to be_nil }
        end

        context 'when the read fails with a bug' do
          before { stub(files).text(path) { raise 'bug' } }

          it('raises it') { expect { sut.read(id) }.to raise_error('bug') }
        end
      end
    end
  end
end
