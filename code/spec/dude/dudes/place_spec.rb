require_relative '../../spec_helper'
require_relative '../../../lib/dude/dudes/place'

module Dude
  module Dudes
    describe Place do
      let(:folder) { '/fixture/fig' }
      let(:old) { '/fixture/fig/.claude/silos/robin' }
      let(:dudes) { '/fixture/fig/.claude/dudes/robin' }

      describe '.make' do
        subject { described_class.make(folder, 'robin') }

        it('is the dudes home of the name') { is_expected.to eq(dudes) }
      end

      describe '.all' do
        subject { described_class.all(folder, 'robin') }

        it('is the silos home, then the dudes') do
          is_expected.to eq([old, dudes])
        end
      end

      describe '.existing' do
        subject { described_class.existing(folder, 'robin') }

        let(:old_disk) { false }
        let(:new_disk) { false }

        before do
          stub(Files).exist?(old) { old_disk }
          stub(Files).exist?(dudes) { new_disk }
        end

        describe 'with neither home on disk' do
          it('is the dudes home') { is_expected.to eq(dudes) }
        end

        describe 'with only the silos home on disk' do
          let(:old_disk) { true }

          it('is the silos home') { is_expected.to eq(old) }
        end

        describe 'with both homes on disk' do
          let(:old_disk) { true }
          let(:new_disk) { true }

          it('is the dudes home') { is_expected.to eq(dudes) }
        end
      end

      describe '.start' do
        subject { described_class.start(path) }

        describe 'of a silos home' do
          let(:path) { old }

          it('is the folder above it') { is_expected.to eq(folder) }
        end

        describe 'of a dudes home' do
          let(:path) { dudes }

          it('is the folder above it') { is_expected.to eq(folder) }
        end

        describe 'of a cwd inside a home' do
          let(:path) { "#{old}/src" }

          it('is the folder above the home') { is_expected.to eq(folder) }
        end

        describe 'of a home with an empty name' do
          let(:path) { '/fixture/fig/.claude/silos/' }

          it('is the path itself') { is_expected.to eq(path) }
        end

        describe 'of a folder that is no home' do
          let(:path) { folder }

          it('is the path itself') { is_expected.to eq(folder) }
        end
      end

      describe '.home?' do
        subject { described_class.home?(path) }

        describe 'of a path in the silos folder' do
          let(:path) { old }

          it('is true') { is_expected.to be true }
        end

        describe 'of a path in the dudes folder' do
          let(:path) { dudes }

          it('is true') { is_expected.to be true }
        end

        describe 'of the dudes folder itself' do
          let(:path) { '/fixture/fig/.claude/dudes' }

          it('is false') { is_expected.to be false }
        end

        describe 'of a folder with no home parent' do
          let(:path) { folder }

          it('is false') { is_expected.to be false }
        end
      end
    end
  end
end
