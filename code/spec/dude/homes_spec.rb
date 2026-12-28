require_relative '../spec_helper'
require_relative '../../lib/dude/homes'

module Dude
  describe Homes do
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
        stub(files).exist?(old) { old_disk }
        stub(files).exist?(dudes) { new_disk }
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

    describe '.tilde' do
      let(:home) { '/fixture/fig' }

      before { stub(env).home { home } }

      {
        'is a tilde for a path in the home' =>
          ['/fixture/fig/.claude/dudes/robin', '~/.claude/dudes/robin'],
        'keeps a folder that only starts like the home' =>
          ['/fixture/fig-other/x', '/fixture/fig-other/x'],
        'keeps a path outside the home' => ['/elsewhere/x', '/elsewhere/x'],
        'keeps a home in the middle of a path' =>
          ['/elsewhere/fixture/fig/x', '/elsewhere/fixture/fig/x'],
        'is a tilde for a home after a space' =>
          ['at /fixture/fig/x', 'at ~/x'],
        'is a tilde for a home after a quote' => ['"/fixture/fig/y"', '"~/y"'],
        'is a tilde for a home after a bracket' =>
          ['(/fixture/fig/z)', '(~/z)'],
        'is a tilde for a home after a colon' => ['a:/fixture/fig/w', 'a:~/w'],
        'is a tilde for a home after an equals sign' =>
          ['file=/fixture/fig/x', 'file=~/x'],
        'is a tilde for a home after a comma' => ['a,/fixture/fig/y', 'a,~/y'],
        'is a tilde for a home after a semicolon' =>
          ['a;/fixture/fig/z', 'a;~/z'],
        'is a tilde for a home at a line start' => [
          "one\n/fixture/fig/x\n/fixture/fig-other/y",
          "one\n~/x\n/fixture/fig-other/y"
        ],
        'is a tilde for a home after a colour code' =>
          ["\e[31m/fixture/fig/x", "\e[31m~/x"],
        'is a tilde for a home after a colour code with a semicolon' =>
          ["\e[31;1m/fixture/fig/x", "\e[31;1m~/x"],
        'is a tilde for every home in a text' =>
          ['/fixture/fig/x and /fixture/fig/y', '~/x and ~/y'],
        'keeps a home right after a slash' =>
          ['file:///fixture/fig/x', 'file:///fixture/fig/x'],
        'keeps a home after a dash' => ['a-/fixture/fig/x', 'a-/fixture/fig/x'],
        'keeps a home in a longer path of a text' => [
          'see /elsewhere/fixture/fig/x and /fixture/fig/y',
          'see /elsewhere/fixture/fig/x and ~/y'
        ]
      }.each do |name, (text, wanted)|
        it(name) { expect(described_class.tilde(text)).to eq(wanted) }
      end

      describe 'with a dot in the home' do
        let(:home) { '/fix.ture' }
        let(:text) { '/fixXture/x' }

        subject { described_class.tilde(text) }

        it('keeps a folder that a dot would match') { is_expected.to eq(text) }
      end
    end
  end
end
