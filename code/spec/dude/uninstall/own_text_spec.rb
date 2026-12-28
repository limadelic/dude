require_relative '../../spec_helper'
require 'dude/uninstall/own_text'

module Dude
  class Uninstall
    describe OwnText do
      let(:home) { '/fixture/ann' }
      let(:dom) { nil }
      let(:sut) { described_class.new(home, 'ann', dom) }
      let(:claude) { "You are ann.\n" }
      let(:local) { "# ann\n" }
      let(:files) { { 'CLAUDE.md' => claude, 'CLAUDE.local.md' => local } }
      let(:disk) { files }
      let(:children) { %w[CLAUDE.md CLAUDE.local.md] }
      let(:regular) { %w[CLAUDE.md CLAUDE.local.md] }
      let(:links) { [] }
      let(:dudes_home) { Object.new }

      before do
        stub(Dudes).home { dudes_home }
        stub(dudes_home).files('ann', dom) { files }
        stub(Files).children(home) { children }
        disk.each do |file, text|
          stub(Files).file?(path(file)) { regular.include?(file) }
          stub(Files).symlink?(path(file)) { links.include?(file) }
          stub(Files).binread(path(file)) { text.b }
        end
      end

      def path(file) = File.join(home, file)

      it('is true for the two files dude writes') do
        expect(sut.dude?).to be true
      end

      context 'with a dom' do
        let(:dom) { 'fig' }
        let(:claude) { "You are ann, a solo of fig.\n" }

        it('is true with the solo line of a dom') do
          expect(sut.dude?).to be true
        end
      end

      context 'with a local that is edited' do
        let(:disk) { files.merge('CLAUDE.local.md' => "# ann\nmine\n") }

        it('is false when the local is edited') do
          expect(sut.dude?).to be false
        end
      end

      context 'with one file missing' do
        let(:children) { %w[CLAUDE.md] }

        it('is false when one file is missing') do
          expect(sut.dude?).to be false
        end
      end

      context 'with one more hidden entry' do
        let(:children) { %w[CLAUDE.md CLAUDE.local.md .notes] }

        it('is false with one more hidden entry') do
          expect(sut.dude?).to be false
        end
      end

      context 'with one more visible entry' do
        let(:children) { %w[CLAUDE.md CLAUDE.local.md notes.md] }

        it('is false with one more visible entry') do
          expect(sut.dude?).to be false
        end
      end

      context 'with a file that is a link' do
        let(:links) { %w[CLAUDE.local.md] }

        it('is false for a link to the same text') do
          expect(sut.dude?).to be false
        end
      end

      context 'with a file that is not a file' do
        let(:regular) { %w[CLAUDE.md] }

        it('is false when a file is not a file') do
          expect(sut.dude?).to be false
        end
      end

      context 'with a text that is not ASCII' do
        let(:local) { "# ann 🌞\n" }

        it('is true when the text is not ASCII') do
          expect(sut.dude?).to be true
        end
      end
    end
  end
end
