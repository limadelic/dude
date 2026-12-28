require_relative '../../spec_helper'
require_relative '../../../lib/dude/local/block'

module Dude
  module Local
    describe Block do
      let(:path) { '/dew/CLAUDE.local.md' }
      let(:resolver) { Object.new }
      let(:text) { Object.new }
      let(:tidy) { Object.new }
      let(:block) do
        described_class.new(
          {}, '/fig',
          resolver: resolver, text: text, tidy: tidy
        )
      end

      before do
        stub(resolver).root { '/dew' }
        stub(resolver).fork { nil }
        stub(resolver).path { path }
        stub(text).exist?(path) { true }
      end

      context 'when there is an order to tidy' do
        before { mock(tidy).line(path) { 'Tidy it.' } }

        it 'puts it after the path' do
          expect(block.header).to eq("Your local: #{path}. Tidy it.")
        end
      end

      context 'when the local is of a fork' do
        let(:forked) do
          "Your local: #{path} (fork of silo). " \
          "Your parent's local is not yours."
        end

        before do
          stub(resolver).fork { 'zim' }
          stub(resolver).base { 'silo' }
          stub(tidy).line(path) { nil }
        end

        it('names the parent') { expect(block.header).to eq(forked) }
      end

      context 'when the cwd is missing' do
        before { stub(resolver).root { nil } }

        it('gives nothing') { expect(block.header).to be_nil }
      end

      context 'when there is no local' do
        let(:name) { 'pimp' }
        let(:missing) { 'No local for pimp: ask dude to add your row.' }

        before do
          stub(resolver).name { name }
          stub(resolver).dude_dir { nil }
          stub(text).exist?(path) { false }
        end

        it('asks for the row') { expect(block.header).to eq(missing) }

        context 'when the session has no name' do
          let(:name) { '' }

          it('gives nothing') { expect(block.header).to be_nil }
        end
      end

      context 'when there is nothing to tidy' do
        before { mock(tidy).line(path) { nil } }

        it 'gives only the path' do
          expect(block.header).to eq("Your local: #{path}.")
        end

        context 'when the local is of an idol' do
          let(:path) { '/dew/.claude/silos/pimp/CLAUDE.local.md' }
          let(:header) do
            'Your local: /dew/.claude/silos/pimp/CLAUDE.local.md.'
          end

          it('gives the path of the idol') do
            expect(block.header).to eq(header)
          end
        end
      end
    end
  end
end
