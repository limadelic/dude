require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/dom/folder'

module Dude
  module Dudes
    module Dom
      describe Folder do
        let(:sut) { described_class.new }

        describe '#path' do
          before { stub(Env).here { '/fixture/zulu' } }

          it('is where you are') { expect(sut.path).to eq('/fixture/zulu') }
        end

        describe '#link' do
          let(:links) { [%w[/fixture/zulu zulu], ['zulu', 'zulu  🦓']] }

          before do
            stub(Env).home { '/h' }
            mock(Files).mkdir_p('/h/dom').ordered
            mock(Files).symlink('/fixture/zulu', '/h/dom/zulu').ordered
            mock(Files).symlink('zulu', '/h/dom/zulu  🦓').ordered
          end

          it('makes the dom folder, then each link') { sut.link(links) }
        end

        describe '#target' do
          before do
            stub(Env).home { '/h' }
            stub(Files).readlink('/h/dom/zulu') { '/fixture/old' }
          end

          it('is where the dom link points') do
            expect(sut.target('zulu')).to eq('/fixture/old')
          end
        end

        describe '#target with no link' do
          before do
            stub(Env).home { '/h' }
            stub(Files).readlink('/h/dom/zulu') { raise Files::Gone }
          end

          it('is nil') { expect(sut.target('zulu')).to be_nil }
        end

        describe '#real' do
          before do
            stub(Env).home { '/h' }
            stub(Files).real('/h/dom/zulu') { '/h/zulu' }
          end

          it('is the folder the link leads to') do
            expect(sut.real('zulu')).to eq('/h/zulu')
          end
        end

        describe '#pointing?' do
          let(:path) { '/fixture/new' }
          let(:target) { path }

          before do
            stub(Env).home { '/h' }
            stub(Files).symlink?('/h/dom/zulu') { true }
            stub(Files).readlink('/h/dom/zulu') { target }
          end

          it('is true') { expect(sut.pointing?('zulu', path)).to be true }

          describe 'at another path' do
            let(:target) { '/fixture/old' }

            it('is false') { expect(sut.pointing?('zulu', path)).to be false }
          end

          describe 'with no link' do
            before { stub(Files).symlink?('/h/dom/zulu') { false } }

            it('is false') { expect(sut.pointing?('zulu', path)).to be false }
          end
        end

        describe '#point' do
          before do
            stub(Env).home { '/h' }
            stub(Shell).pid { 42 }
            stub(Files).directory?('/h/dom/zulu') { false }
            mock(Files).mkdir_p('/h/dom').ordered
            mock(Files).symlink('/fixture/new', '/h/dom/zulu.tmp.42').ordered
            mock(Files).rename('/h/dom/zulu.tmp.42', '/h/dom/zulu').ordered
          end

          it('makes a link beside the dom link, then renames it over') do
            sut.point('zulu', '/fixture/new')
          end
        end

        describe '#point over a folder' do
          let(:message) { '~/dom/zulu is a folder, not a link' }

          before do
            stub(Env).home { '/h' }
            stub(Files).mkdir_p('/h/dom')
            stub(Files).exist?('/h/dom/zulu') { true }
            stub(Files).directory?('/h/dom/zulu') { true }
            stub(Files).symlink?('/h/dom/zulu') { false }
            dont_allow(Files).symlink
            dont_allow(Files).rename
          end

          def point = sut.point('zulu', '/fixture/new')

          it('refuses') { expect { point }.to raise_error(Refusal, message) }
        end

        describe '#point over a file' do
          let(:message) { '~/dom/zulu is a file, not a link' }

          before do
            stub(Env).home { '/h' }
            stub(Files).mkdir_p('/h/dom')
            stub(Files).exist?('/h/dom/zulu') { true }
            stub(Files).directory?('/h/dom/zulu') { false }
            stub(Files).symlink?('/h/dom/zulu') { false }
            dont_allow(Files).symlink
            dont_allow(Files).rename
          end

          def point = sut.point('zulu', '/fixture/new')

          it('refuses') { expect { point }.to raise_error(Refusal, message) }
        end

        describe '#aim' do
          before do
            stub(Env).home { '/h' }
            stub(Shell).pid { 42 }
            stub(Files).symlink?('/h/dom/zulu  🦓') { true }
            mock(Files).symlink('/fixture/new', '/h/dom/zulu  🦓.tmp.42').ordered
            mock(Files).rename('/h/dom/zulu  🦓.tmp.42', '/h/dom/zulu  🦓')
              .ordered
          end

          it('points the label link by a rename') do
            sut.aim('zulu  🦓', '/fixture/new')
          end
        end

        describe '#aim with no link' do
          before do
            stub(Env).home { '/h' }
            stub(Files).symlink?('/h/dom/zulu  🦓') { false }
            dont_allow(Files).symlink
            dont_allow(Files).rename
          end

          it('does nothing') { sut.aim('zulu  🦓', '/fixture/new') }
        end

        describe '#link of a fork' do
          before do
            stub(Env).home { '/h' }
            stub(Files).mkdir_p
            mock(Files).symlink('fig', '/h/dom/fig ⑂ feat')
          end

          let(:fork) { 'fig ⑂ feat' }

          it('makes the fork link on the disk') { sut.link([['fig', fork]]) }
        end
      end
    end
  end
end
