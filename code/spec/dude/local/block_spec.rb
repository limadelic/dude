require_relative '../../spec_helper'
require 'dude/local/block'

module Dude
  module Local
    describe Block do
      let(:input) { { 'name' => 'pimp', 'cwd' => '/dew' } }
      let(:claude) { '/fig/.claude' }
      let(:resolver) { Object.new }
      let(:text) { Object.new }
      let(:tidy) { Object.new }
      let(:path) { '/dew/CLAUDE.local.md' }
      let(:root) { '/dew' }
      let(:local_name) { 'pimp' }
      let(:base) { 'silo' }
      let(:fork_name) { nil }
      let(:dude_dir) { nil }
      let(:exist) { true }
      let(:tidy_line) { nil }
      let(:line) { 'Your local: /dew/CLAUDE.local.md.' }
      let(:tidied) { 'Your local: /dew/CLAUDE.local.md. Tidy it.' }
      let(:created) do
        'Your local: /dew/.claude/silos/pimp/CLAUDE.local.md ' \
      '(missing, create it).'
      end
      let(:missing) { 'No local for pimp: ask dude to add your row.' }
      let(:missing_moss) { 'No local for moss: ask dude to add your row.' }
      let(:forked) do
        'Your local: /dew/CLAUDE.local.md (fork of silo). ' \
      "Your parent's local is not yours."
      end
      let(:forked_moss) do
        'Your local: /dew/CLAUDE.local.md (fork of moss). ' \
      "Your parent's local is not yours."
      end
      let(:sut) do
        described_class.new(
          input, claude, resolver: resolver, text: text, tidy: tidy
        )
      end

      before do
        stub(resolver).path { path }
        stub(resolver).root { root }
        stub(resolver).name { local_name }
        stub(resolver).base { base }
        stub(resolver).fork { fork_name }
        stub(resolver).dude_dir { dude_dir }
        stub(text).exist?(path) { exist }
        stub(tidy).line(path) { tidy_line }
      end

      describe '#path' do
        it('takes the path of the resolver') { expect(sut.path).to eq(path) }
      end

      describe '#writable?' do
        it('is true when the local exists') do
          expect(sut.writable?).to be(true)
        end

        context 'when there is no path' do
          let(:path) { nil }

          it('is nil') { expect(sut.writable?).to be_nil }
        end

        context 'when the local is missing and there is no dude dir' do
          let(:exist) { false }

          it('is nil') { expect(sut.writable?).to be_nil }
        end

        context 'when the local is missing and is the dude file' do
          let(:exist) { false }
          let(:dude_dir) { '/dew/.claude/silos/pimp' }
          let(:path) { '/dew/.claude/silos/pimp/CLAUDE.local.md' }

          it('is true') { expect(sut.writable?).to be(true) }
        end

        context 'when the local is missing and the path is a folder' do
          let(:exist) { false }
          let(:dude_dir) { '/dew/.claude/silos/pimp' }
          let(:path) { '/dew/.claude/silos/pimp' }

          it('is false') { expect(sut.writable?).to be(false) }
        end
      end

      describe '#header' do
        context 'when the resolver has no root' do
          let(:root) { nil }

          it('is nil') { expect(sut.header).to be_nil }
        end

        context 'when the local is missing' do
          let(:exist) { false }

          it('asks the dude to add the row') do
            expect(sut.header).to eq(missing)
          end

          context 'when the local name is another dude' do
            let(:local_name) { 'moss' }

            it('asks for the row of moss') do
              expect(sut.header).to eq(missing_moss)
            end
          end

          context 'when the local name is empty' do
            let(:local_name) { '' }

            it('is nil') { expect(sut.header).to be_nil }
          end
        end

        context 'when the local exists and there is nothing to tidy' do
          it('gives the path line alone') { expect(sut.header).to eq(line) }
        end

        context 'when the local exists and there is a tidy line' do
          let(:tidy_line) { 'Tidy it.' }

          it('adds the tidy line') { expect(sut.header).to eq(tidied) }
        end

        context 'when the local is of a fork' do
          let(:fork_name) { 'zim' }

          it('names the parent') { expect(sut.header).to eq(forked) }

          context 'when the fork is of another dude' do
            let(:base) { 'moss' }

            it('names that dude') { expect(sut.header).to eq(forked_moss) }
          end
        end

        context 'when the local is missing and is the dude file' do
          let(:exist) { false }
          let(:dude_dir) { '/dew/.claude/silos/pimp' }
          let(:path) { '/dew/.claude/silos/pimp/CLAUDE.local.md' }

          it('says the local is missing') { expect(sut.header).to eq(created) }
        end
      end

      describe 'defaults' do
        context 'when the resolver is left out' do
          let(:sut) do
            described_class.new(input, claude, text: text, tidy: tidy)
          end

          before { mock(Resolver).new(input, claude) { resolver } }

          it('reads the default resolver') { expect(sut.path).to eq(path) }
        end

        context 'when the text is left out' do
          let(:exist) { false }
          let(:sut) do
            described_class.new(input, claude, resolver: resolver, tidy: tidy)
          end

          before { stub(Files).exist?(path) { true } }

          it('reads the default text') { expect(sut.writable?).to be(true) }
        end

        context 'when the tidy is left out' do
          let(:tidy_line) { 'Tidy it.' }
          let(:sut) do
            described_class.new(input, claude, resolver: resolver, text: text)
          end

          before { mock(Tidy).new(input) { tidy } }

          it('reads the default tidy') { expect(sut.header).to eq(tidied) }
        end
      end
    end
  end
end
