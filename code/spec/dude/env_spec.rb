require_relative '../spec_helper'
require 'dude/env'

module Dude
  describe Env do
    describe '[]' do
      before { stub(ENV)['KEY'] { 'value' } }

      it('reads a key of ENV') { expect(described_class['KEY']).to eq 'value' }
    end

    describe '[]=' do
      before { mock(ENV).[]=('KEY', 'value') { 'value' } }

      def store = described_class.[]=('KEY', 'value')

      it('sets a key of ENV') { expect(store).to eq 'value' }
    end

    describe 'fetch' do
      before { stub(ENV).fetch('KEY', 'd') { 'value' } }

      it('fetches a key of ENV') do
        expect(described_class.fetch('KEY', 'd')).to eq 'value'
      end
    end

    describe 'key?' do
      before { stub(ENV).key?('KEY') { true } }

      it('tells a key of ENV is there') do
        expect(described_class.key?('KEY')).to be(true)
      end
    end

    describe 'delete' do
      before { mock(ENV).delete('KEY') { 'value' } }

      it('deletes a key') { expect(Env.delete('KEY')).to eq 'value' }
    end

    describe 'forks' do
      let(:folder) { "#{described_class.claude}/dude/forks" }

      it('is the forks folder of the dude') { expect(Env.forks).to eq(folder) }
    end

    describe 'rug' do
      let(:file) { "#{described_class.claude}/dude/rug.json" }

      it('is the rug file of the dude') { expect(Env.rug).to eq(file) }
    end

    describe 'home' do
      let(:folder) { '/home/robin' }

      subject(:home) { described_class.home }

      before { stub(Dir).home { folder } }

      it('is the home folder') { expect(home).to eq folder }
    end

    describe 'here' do
      let(:folder) { '/dom/fig' }

      subject(:here) { described_class.here }

      before { stub(Dir).pwd { folder } }

      it('is the working folder') { expect(here).to eq folder }
    end

    describe 'claude' do
      let(:folder) { '/h' }

      subject(:claude) { described_class.claude }

      before { stub(Dir).home { folder } }

      it('is the .claude of home') { expect(claude).to eq '/h/.claude' }
    end

    describe 'expand' do
      it('expands a path') { expect(Env.expand('/a/../b')).to eq '/b' }

      it('expands from a base') { expect(Env.expand('b', '/a')).to eq '/a/b' }
    end

    describe 'session' do
      subject(:session) { described_class.session }

      before { stub(ENV)['CLAUDE_CODE_SESSION_ID'] { 's1' } }

      it('is the session id from ENV') { expect(session).to eq 's1' }
    end

    describe 'bin' do
      let(:path) { File.expand_path($PROGRAM_NAME) }

      subject(:bin) { described_class.bin }

      it('is the full path of the program') { expect(bin).to eq path }
    end

    describe '.tilde' do
      let(:home) { '/fixture/fig' }

      before { stub(Dir).home { home } }

      {
        'is a tilde for a path in the home' =>
          ['/fixture/fig/.claude/dudes/robin', '~/.claude/dudes/robin'],
        'is a tilde for the home itself' => ['/fixture/fig', '~'],
        'keeps a name that only starts like the home' =>
          ['/fixture/figx', '/fixture/figx'],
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
