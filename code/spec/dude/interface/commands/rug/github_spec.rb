require_relative '../../../../spec_helper'
require 'dude/interface/commands/rug/github'

module Dude
  module Interface
    module Commands
      describe Rug::Github do
        let(:sut) { described_class.new }
        let(:ok) { Object.new.tap { stub(_1).success? { true } } }
        let(:bad) { failed(22) }
        let(:down) { failed(6) }
        let(:host) { 'https://raw.githubusercontent.com' }
        let(:raw) { "#{host}/walter/rug/HEAD/CLAUDE.md" }
        let(:accept) { 'Accept: application/vnd.github.raw' }
        let(:api) { 'repos/walter/rug/contents/CLAUDE.md' }
        let(:curl) { ['curl', '-fsSL', '--max-time', '10', raw] }
        let(:gh) { ['gh', 'api', '-H', accept, api] }
        let(:text) { sut.file('walter/rug', 'CLAUDE.md') }
        let(:bad_repo) { sut.file('walter rug', 'CLAUDE.md') }

        it('takes no dot user') do
          expect('../x').not_to match(described_class::REPO)
        end

        it('takes no dot repo') do
          expect('a/..').not_to match(described_class::REPO)
        end

        it('takes a dot name') do
          expect('walter/.github').to match(described_class::REPO)
        end

        context 'with curl giving the text' do
          before { mock(Shell).capture3(*curl) { ['text', '', ok] } }

          it('reads the raw file') { expect(text).to eq 'text' }
        end

        context 'with curl failing and gh giving the text' do
          before do
            mock(Shell).capture3(*curl) { ['', '404', bad] }
            mock(Shell).capture3(*gh) { ['private', '', ok] }
          end

          it('asks gh when curl fails') { expect(text).to eq 'private' }
        end

        context 'with no curl and gh giving the text' do
          before do
            mock(Shell).capture3(*curl) { nil }
            mock(Shell).capture3(*gh) { ['private', '', ok] }
          end

          it('asks gh when curl is not there') { expect(text).to eq 'private' }
        end

        context 'with curl and gh failing' do
          before do
            mock(Shell).capture3(*curl) { ['', '404', bad] }
            mock(Shell).capture3(*gh) { ['', '404', bad] }
          end

          it('gives nil when both fail') { expect(text).to be_nil }
        end

        context 'with no curl and no gh' do
          before do
            mock(Shell).capture3(*curl) { nil }
            mock(Shell).capture3(*gh) { nil }
          end

          it('gives nil when no program is there') { expect(text).to be_nil }
        end

        context 'with a bad repo word' do
          before { dont_allow(Shell).capture3 }

          it('asks nothing for a bad repo word') { expect(bad_repo).to be_nil }
        end

        context 'with curl not reaching GitHub' do
          before do
            mock(Shell).capture3(*curl) { ['', '', down] }
            dont_allow(Shell).capture3(*gh)
          end

          it('stops at once') do
            expect { text }.to raise_error(described_class::Unreachable)
          end
        end

        context 'with curl exit 7' do
          before { mock(Shell).capture3(*curl) { ['', '', failed(7)] } }

          it('stops at once') do
            expect { text }.to raise_error(described_class::Unreachable)
          end
        end

        context 'with curl exit 28' do
          before { mock(Shell).capture3(*curl) { ['', '', failed(28)] } }

          it('stops at once') do
            expect { text }.to raise_error(described_class::Unreachable)
          end
        end

        def failed(code)
          Object.new.tap do
            stub(_1).success? { false }
            stub(_1).exitstatus { code }
          end
        end
      end
    end
  end
end
