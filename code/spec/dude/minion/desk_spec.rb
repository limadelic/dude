require_relative '../../spec_helper'
require_relative '../../../lib/dude/minion'

module Dude
  class Minion
    describe Desk do
      let(:asked) { nil }
      let(:sut) { described_class.new(asked, '/h') }

      describe '#log' do
        let(:file) { '/t/sid/subagents/agent-a1.jsonl' }
        let(:log) { sut.log('/t/sid.jsonl', 'a1') }

        context 'with a file' do
          before { stub(Files).found(file) { "a\nb" } }

          it('has its lines') { expect(log).to eq ["a\n", 'b'] }
        end

        context 'with no file' do
          before { stub(Files).found(file) { nil } }

          it('is empty') { expect(log).to eq [] }
        end
      end

      describe '#name' do
        let(:session) { Object.new }
        let(:roster) { Object.new }
        let(:parked) { Object.new }
        let(:name) { nil }

        before do
          stub(Local::Session).new('sid', '/h') { session }
          stub(Transcript::DudeRegistry).new('/h/dude/roster.json') { roster }
          stub(Dudes::Sleep::Parked).new('/h/dude/off.json') { parked }
          stub(session).name { name }
          stub(roster).load
          stub(roster).known { ['reed'] }
          stub(parked).read { { 'hare' => {} } }
        end

        it('is nobody with no row') { expect(sut.name('sid')).to be_nil }

        context 'with a dude of the roster' do
          let(:name) { 'reed' }

          it('is the dude') { expect(sut.name('sid')).to eq 'reed' }

          context 'when another is asked' do
            let(:asked) { 'dude' }

            it('is nobody') { expect(sut.name('sid')).to be_nil }
          end
        end

        context 'with a parked dude' do
          let(:name) { 'hare' }

          it('is the dude') { expect(sut.name('sid')).to eq 'hare' }
        end
      end

      describe '#pictures' do
        let(:file) { Object.new }
        let(:read) { { 'pictures' => ['walter'] } }

        before do
          stub(Settings::SettingsFile).new('/h/dude/settings.json') { file }
          stub(file).read { read }
        end

        it('has the dudes of the list') do
          expect(sut.pictures).to eq ['walter']
        end

        context 'with no settings' do
          let(:read) { nil }

          it('has no dude') { expect(sut.pictures).to eq [] }
        end

        context 'with no pictures key' do
          let(:read) { {} }

          it('has no dude') { expect(sut.pictures).to eq [] }
        end
      end

      describe '#limit' do
        let(:file) { Object.new }
        let(:roster) { Object.new }
        let(:timeout) do
          {
            'default' => 7,
            'dudes' => { 'otter' => 3 },
            'doms' => { 'fig' => 10 }
          }
        end
        let(:read) { { 'timeout' => timeout } }
        let(:parents) { Object.new }
        let(:doms) do
          {
            'otter' => 'fig',
            'hare' => 'fig',
            'crow' => nil,
            'otter ⑂ x' => 'fig'
          }
        end

        before do
          stub(Settings::SettingsFile).new('/h/dude/settings.json') { file }
          stub(file).read { read }
          stub(Transcript::DudeRegistry).new('/h/dude/roster.json') { roster }
          mock(roster).load
          stub(roster).parentage { parents }
          stub(parents).dom { |name| doms[name] }
        end

        it('is the time of the dude') { expect(sut.limit('otter')).to eq 3 }

        it('is the dom time for hare') { expect(sut.limit('hare')).to eq 10 }
        it('is the dom time for a fork') do
          expect(sut.limit('otter ⑂ x')).to eq 10
        end
        it('is the default for crow') { expect(sut.limit('crow')).to eq 7 }

        context 'with no settings' do
          let(:read) { nil }

          it('is 5 minutes') { expect(sut.limit('crow')).to eq 5 }
        end
      end

      describe 'the objects of a call' do
        before do
          stub(Own).new('reed') { :own }
          stub(Path).new('x', '/w') { :path }
          stub(Definitions).new('/h', '/w') { :agents }
        end

        it('has the own local') { expect(sut.own('reed')).to eq :own }
        it('has the path') { expect(sut.path('x', '/w')).to eq :path }
        it('has the agents') { expect(sut.definitions('/w')).to eq :agents }
      end
    end
  end
end
