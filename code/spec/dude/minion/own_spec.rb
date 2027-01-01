require_relative '../../spec_helper'
require_relative '../../../lib/dude/minion'

module Dude
  describe Minion::Own do
    let(:own) { '/dune/CLAUDE.local.md' }
    let(:sut) { described_class.new('dune') }

    before do
      stub(Local::Resolver).path_of('dune') { own }
    end

    def local?(tool, path) = sut.local?(tool, { 'file_path' => path })
    def edit?(path) = local?('Edit', path)

    it('has no input') { expect(sut.local?('Edit', nil)).to be false }
    it('has no path') { expect(edit?(nil)).to be false }

    context 'when its own is on the disk' do
      before { stub(Files).realdirpath(own) { own } }

      it('can edit its own') { expect(edit?(own)).to be true }
      it('can write its own') { expect(local?('Write', own)).to be true }
      it('can read its own') { expect(local?('Read', own)).to be true }
      it('has no Bash') { expect(local?('Bash', own)).to be false }
      it('has no MCP') { expect(local?('mcp__x__y', own)).to be false }
      it('has no notebook') do
        expect(local?('NotebookEdit', own)).to be false
      end

      context 'when the path is another local' do
        let(:reef) { '/reef/CLAUDE.local.md' }

        before { stub(Files).realdirpath(reef) { reef } }

        it('cannot edit another') { expect(edit?(reef)).to be false }

        context 'when the path is a link to it' do
          before { stub(Files).realdirpath('/dune/link.md') { reef } }

          it('cannot edit it') { expect(edit?('/dune/link.md')).to be false }
        end
      end

      context 'when the path is a file beside its own' do
        let(:beside) { '/dune/notes/.keep' }

        before { stub(Files).realdirpath(beside) { beside } }

        it('cannot edit a file beside') { expect(edit?(beside)).to be false }
      end

      context 'when the path has dots' do
        let(:dots) { '/reef/../dune/CLAUDE.local.md' }

        before { mock(Files).realdirpath(dots) { own } }

        it('is its own with dots') { expect(edit?(dots)).to be true }
      end

      context 'when it is a link to its own' do
        before { mock(Files).realdirpath('/in/x').twice { own } }

        it('is its own through a link') { expect(edit?('/in/x')).to be true }
      end

      context 'when the path is relative' do
        let(:own) { File.expand_path('local.md') }

        before { stub(Files).realdirpath('local.md') { own } }

        it('refuses a relative path') do
          expect(edit?('local.md')).to be false
        end
      end

      context 'when only the expanded path is its own' do
        let(:dots) { '/dune/in/../CLAUDE.local.md' }

        before { stub(Files).realdirpath(dots) { '/reef/CLAUDE.local.md' } }

        it('refuses a real path that differs') do
          expect(edit?(dots)).to be false
        end
      end

      context 'when only the link goes to its own' do
        let(:dots) { '/reef/out/../CLAUDE.local.md' }
        let(:expanded) { '/reef/CLAUDE.local.md' }

        before do
          stub(Files).realdirpath(dots) { own }
          stub(Files).realdirpath(expanded) { expanded }
        end

        it('refuses a dotted link') { expect(edit?(dots)).to be false }
      end

      context 'when the typed path resolves to a file with another name' do
        before { stub(Files).realdirpath('/dune/x') { '/reef/x' } }

        it('refuses another file name') do
          expect(edit?('/dune/x')).to be false
        end
      end
    end

    context 'when its own is behind a link' do
      let(:own) { '/way/x' }

      before do
        stub(Files).realdirpath(own) { '/dune/x' }
        stub(Files).realdirpath('/dune/x') { '/dune/x' }
      end

      it('is its own through its link') do
        expect(edit?('/dune/x')).to be true
      end
    end

    context 'when it is a local not there yet' do
      let(:own) { '/reed/CLAUDE.local.md' }
      let(:sut) { described_class.new('reed') }

      before do
        stub(Local::Resolver).path_of('reed') { own }
        stub(Files).realdirpath(own) { own }
      end

      it('can edit it') { expect(edit?(own)).to be true }
    end

    context 'when it has no local' do
      let(:own) { nil }

      before { stub(Files).realdirpath(nil) { raise TypeError } }

      it('has no own') { expect(edit?('/dune/x')).to be false }
    end
  end
end
