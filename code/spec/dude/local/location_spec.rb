require_relative '../../spec_helper'
require_relative '../../../lib/dude/local/location'

module Dude
  module Local
    describe Location do
      let(:sut) { described_class.new(cwd) }
      let(:cwd) { '/fixture/silo' }
      let(:home) { '/fixture/home' }

      before do
        stub(Env).home { home }
        stub(Files).exist?(anything) { false }
        stub(Files).directory?(anything) { false }
        stub(Files).realpath(anything) { |path| path }
      end

      describe '#ancestors' do
        it 'takes the folders from the root down to the cwd' do
          expect(sut.ancestors).to eq %w[/ /fixture /fixture/silo]
        end
      end

      describe '#expand' do
        it 'takes a relative path under the cwd' do
          expect(sut.expand('CLAUDE.local.md')).to eq("#{cwd}/CLAUDE.local.md")
        end

        let(:kent_local) { '/fixture/kent/CLAUDE.local.md' }
        let(:home_local) { "#{home}/kent/CLAUDE.local.md" }

        it 'takes an absolute path as it is' do
          expect(sut.expand(kent_local)).to eq(kent_local)
        end

        it 'takes a tilde path under the home' do
          expect(sut.expand('~/kent/CLAUDE.local.md')).to eq(home_local)
        end

        it 'takes a dollar HOME path under the home' do
          expect(sut.expand('$HOME/kent/CLAUDE.local.md')).to eq(home_local)
        end

        it 'takes a braced HOME path under the home' do
          expect(sut.expand('${HOME}/kent/CLAUDE.local.md')).to eq(home_local)
        end
      end

      describe '#real' do
        let(:path) { '/fixture/kent/CLAUDE.local.md' }

        context 'when the file exists' do
          before do
            stub(Files).exist?(path) { true }
            stub(Files).realpath(path) { '/fixture/real/CLAUDE.local.md' }
          end

          it 'takes the real path of the file' do
            expect(sut.real(path)).to eq('/fixture/real/CLAUDE.local.md')
          end
        end

        let(:home_local) { "#{home}/kent/CLAUDE.local.md" }

        it 'takes a tilde path under the home first' do
          expect(sut.real('~/kent/CLAUDE.local.md')).to eq(home_local)
        end

        context 'when the file is missing in a real directory' do
          before do
            stub(Files).directory?('/fixture/kent') { true }
            stub(Files).realpath('/fixture/kent') { '/fixture/real' }
          end

          it 'takes the real directory with the file name' do
            expect(sut.real(path)).to eq('/fixture/real/CLAUDE.local.md')
          end
        end

        context 'when the parent of the file is not a directory' do
          before do
            stub(Files).realpath('/fixture/kent') { '/fixture/real' }
          end

          it 'takes the path as it is' do
            expect(sut.real(path)).to eq(path)
          end
        end

        context 'when the directory is missing' do
          it 'takes the path as it is' do
            expect(sut.real(path)).to eq(path)
          end
        end
      end
    end
  end
end
