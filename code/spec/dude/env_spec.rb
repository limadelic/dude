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

    describe 'gems' do
      let(:folder) { '/gems' }

      subject(:gems) { described_class.gems }

      before { stub(Gem).bindir { folder } }

      it('is the bin folder of the gems') { expect(gems).to eq folder }
    end

    describe 'claude' do
      let(:folder) { '/h' }

      subject(:claude) { described_class.claude }

      before { stub(Dir).home { folder } }

      it('is the .claude of home') { expect(claude).to eq '/h/.claude' }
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

    describe 'version' do
      let(:spec) { Gem::Specification.new('duder', '1.2.3') }

      subject(:version) { described_class.version }

      context 'when the gem is loaded' do
        before { stub(Gem).loaded_specs { { 'duder' => spec } } }

        it('is the version of the gem') { expect(version).to eq '1.2.3' }
      end

      context 'when the gem is not loaded' do
        before do
          stub(Gem).loaded_specs { {} }
          stub(Gem::Specification).load(Env::GEMSPEC) { spec }
        end

        it('is the version of the gemspec') { expect(version).to eq '1.2.3' }
      end
    end
  end
end
