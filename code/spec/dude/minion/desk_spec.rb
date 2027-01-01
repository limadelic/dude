require_relative '../../spec_helper'
require_relative '../../../lib/dude/minion'

module Dude
  describe Minion::Desk do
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

    describe '#jobs' do
      let(:file) { '/t/sid/subagents/agent-a1.jsonl' }
      let(:head) { '{"message":{"content":"cut"}}' }
      let(:prompt) { 'cut' }
      let(:found) { "a\nb" }
      subject(:jobs) { sub; sut.jobs('/t/sid.jsonl', prompt) }

      def sub
        stub(Files).glob('/t/sid/subagents/agent-*.jsonl') { [file] }
        stub(Files).head(file) { head }
        stub(Files).found(file) { found }
      end

      it('has the lines') { expect(jobs).to eq [["a\n", 'b']] }

      context 'with another prompt' do
        let(:prompt) { 'read' }

        it('is empty') { expect(jobs).to eq [] }
      end

      context 'with a file that is gone' do
        let(:found) { nil }

        it('is empty') { expect(jobs).to eq [] }
      end

      context 'with a head that is no row' do
        let(:head) { '[]' }

        it('is empty') { expect(jobs).to eq [] }
      end

      context 'with no prompt' do
        let(:prompt) { nil }
        let(:head) { raise 'read' }

        it('reads no file') { expect(jobs).to eq [] }
      end

      context 'with no transcript' do
        subject(:jobs) { sut.jobs(nil, prompt) }

        it('is empty') { expect(jobs).to eq [] }
      end
    end

    describe '#name' do
      let(:session) { Object.new }
      let(:roster) { Object.new }
      let(:parked) { Object.new }
      let(:name) { nil }

      before do
        stub(Claude::Session).new('sid', '/h') { session }
        stub(Dudes::Roster::Reader).new('/h/dude/roster.json') { roster }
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
        stub(Claude::Settings::SettingsFile)
          .new('/h/dude/settings.json') { file }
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

    describe '#cards' do
      let(:file) { Object.new }

      before do
        stub(Claude::Settings::SettingsFile)
          .new('/h/dude/settings.json') { file }
        stub(file).read { { 'cards' => 'robin' } }
      end

      it('is the owner of the cards') { expect(sut.cards).to eq 'robin' }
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
        stub(Claude::Settings::SettingsFile)
          .new('/h/dude/settings.json') { file }
        stub(file).read { read }
        stub(Dudes::Roster::Reader).new('/h/dude/roster.json') { roster }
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

      describe '#left' do
        let(:stint) { Object.new }

        before do
          stub(Files).found('/t/sid/subagents/agent-a1.jsonl') { '' }
          stub(Minion::Stint).new([], 3) { stint }
          stub(stint).seconds_left { 42 }
        end

        it('is the seconds left of the minion') do
          expect(sut.left('otter', '/t/sid.jsonl', 'a1')).to eq 42
        end
      end
    end

    describe '#home' do
      it('is the home') { expect(sut.home).to eq '/h' }
    end
  end
end
