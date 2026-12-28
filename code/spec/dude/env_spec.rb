require_relative '../spec_helper'
require 'dude/env'

module Dude
  module Env
    describe Env do
      let(:sut) { described_class }

      describe '[]' do
        before { stub(ENV)['KEY'] { 'value' } }

        it('reads a key of ENV') { expect(sut['KEY']).to eq 'value' }
      end

      describe '[]=' do
        before { mock(ENV).[]=('KEY', 'value') { 'value' } }

        def store = sut.[]=('KEY', 'value')

        it('sets a key of ENV') { expect(store).to eq 'value' }
      end

      describe 'fetch' do
        before { stub(ENV).fetch('KEY', 'd') { 'value' } }

        it('fetches a key of ENV') do
          expect(sut.fetch('KEY', 'd')).to eq 'value'
        end
      end

      describe 'key?' do
        before { stub(ENV).key?('KEY') { true } }

        it('tells a key of ENV is there') do
          expect(sut.key?('KEY')).to be(true)
        end
      end

      describe 'home' do
        before { stub(Dir).home { '/home/robin' } }

        it('is the home folder') { expect(sut.home).to eq '/home/robin' }
      end

      describe 'here' do
        before { stub(Dir).pwd { '/dom/fig' } }

        it('is the working folder') { expect(sut.here).to eq '/dom/fig' }
      end

      describe 'gems' do
        before { stub(Gem).bindir { '/gems' } }

        it('is the bin folder of the gems') { expect(sut.gems).to eq '/gems' }
      end

      describe 'claude' do
        before { stub(Dir).home { '/h' } }

        it('is the .claude of home') { expect(sut.claude).to eq '/h/.claude' }
      end

      describe 'session' do
        before { stub(ENV)['CLAUDE_CODE_SESSION_ID'] { 's1' } }

        it('is the session id from ENV') { expect(sut.session).to eq 's1' }
      end

      describe 'bin' do
        let(:path) { File.expand_path($PROGRAM_NAME) }

        it('is the full path of the program') { expect(sut.bin).to eq path }
      end

      describe 'version' do
        let(:spec) { Gem::Specification.new('duder', '1.2.3') }

        context 'when the gem is loaded' do
          before { stub(Gem).loaded_specs { { 'duder' => spec } } }

          it('is the version of the gem') { expect(sut.version).to eq '1.2.3' }
        end

        context 'when the gem is not loaded' do
          before do
            stub(Gem).loaded_specs { {} }
            stub(Gem::Specification).load(GEMSPEC) { spec }
          end

          it('is the version of the gemspec') do
            expect(sut.version).to eq '1.2.3'
          end
        end
      end
    end
  end
end
