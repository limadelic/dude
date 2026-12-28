require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/local/recap/disk'

module Dude
  module Local
    module Recap
      describe Disk do
        let(:path) { '/h/CLAUDE.local.md' }
        let(:file) { Object.new }
        let(:stat) { Object.new }
        let(:sut) { described_class.new }
        let(:exists) { true }
        let(:write) { sut.replace(path, 'new') }

        before do
          stub(Files).exist?(path) { exists }
          stub(file).path { '/h/.local.tmp' }
        end

        describe '#read' do
          before { stub(Files).binread(path) { 'old' } }

          it('reads the local as bytes') { expect(sut.read(path)).to eq('old') }

          context 'when the local is missing' do
            let(:exists) { false }

            before { dont_allow(Files).binread }

            it('reads nothing') { expect(sut.read(path)).to eq(''.b) }
          end
        end

        describe '#target' do
          before { stub(Files).realpath(path) { '/r/t' } }

          it('resolves a link') { expect(sut.target(path)).to eq('/r/t') }

          context 'when the local is missing' do
            let(:exists) { false }

            before { dont_allow(Files).realpath }

            it('keeps the path') { expect(sut.target(path)).to eq(path) }
          end
        end

        describe '#replace' do
          before do
            mock(Files).tempfile(['.local', '.tmp'], '/h').yields(file)
            mock(file).binmode
          end

          context 'when the local exists' do
            before do
              stub(Files).stat(path) { stat }
              stub(stat).mode { 0o104600 }
              mock(file).chmod(0o4600)
              mock(file).write('new')
              mock(file).close
              mock(Files).rename('/h/.local.tmp', path)
            end

            it('keeps the mode') { sut.replace(path, 'new') }
          end

          context 'when the local is missing' do
            let(:exists) { false }

            before do
              dont_allow(Files).stat
              mock(file).chmod(0o644)
              mock(file).write('new')
              mock(file).close
              mock(Files).rename('/h/.local.tmp', path)
            end

            it('uses the default mode') { sut.replace(path, 'new') }
          end

          context 'when the rename fails' do
            before do
              stub(Files).stat(path) { stat }
              stub(stat).mode { 0o104600 }
              mock(file).chmod(0o4600)
              mock(file).write('new')
              mock(file).close
              stub(Files).rename('/h/.local.tmp', path) { raise Files::Refused }
            end

            it('raises the error') do
              expect { write }.to raise_error(Files::Refused)
            end
          end

          context 'when the write fails' do
            before do
              stub(Files).stat(path) { stat }
              stub(stat).mode { 0o104600 }
              mock(file).chmod(0o4600)
              mock(file).write('new') { raise Files::Refused }
              dont_allow(file).close
              dont_allow(Files).rename
            end

            it('does not rename') do
              expect { write }.to raise_error(Files::Refused)
            end
          end
        end

        context 'with the default files' do
          let(:sut) { described_class.new }

          before do
            mock(Files).exist?(path) { true }
            mock(Files).realpath(path) { '/r' }
          end

          it('resolves the link') { expect(sut.target(path)).to eq('/r') }
        end

        context 'with the default tempfile' do
          let(:sut) { described_class.new }

          before { mock(Files).tempfile(['.local', '.tmp'], '/h') }

          it('asks the default Tempfile, no yield') { write }
        end
      end
    end
  end
end
