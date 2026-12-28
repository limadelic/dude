require_relative '../../spec_helper'
require_relative '../../../lib/dude/minion'

describe Dude::Minion::Desk do
  include RR::DSL

  let(:files) { Object.new }
  let(:asked) { nil }
  let(:sut) { described_class.new(asked, '/h', files) }

  describe '#log' do
    let(:file) { '/t/sid/subagents/agent-a1.jsonl' }
    let(:log) { sut.log('/t/sid.jsonl', 'a1') }

    context 'with a file' do
      before { stub(files).foreach(file) { %w[a b] } }

      it('has its lines') { expect(log).to eq %w[a b] }
    end

    context 'with no file' do
      before { stub(files).foreach(file) { raise Errno::ENOENT } }

      it('is empty') { expect(log).to eq [] }
    end
  end

  describe '#name' do
    let(:session) { Object.new }
    let(:roster) { Object.new }
    let(:parked) { Object.new }
    let(:name) { nil }

    before do
      stub(Dude::Local::Session).new('sid', '/h') { session }
      stub(Dude::Transcript::DudeRegistry).new('/h/dude/roster.json') { roster }
      stub(Dude::Dudes::Sleep::Parked).new('/h/dude/off.json') { parked }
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
      stub(Dude::Settings::SettingsFile).new('/h/dude/settings.json') { file }
      stub(file).read { read }
    end

    it('has the dudes of the list') { expect(sut.pictures).to eq ['walter'] }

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
    let(:timeout) {
      { 'default' => 7, 'dudes' => { 'otter' => 3 }, 'doms' => { 'fig' => 10 } }
    }
    let(:read) { { 'timeout' => timeout } }
    let(:parents) { Object.new }
    let(:doms) {
      { 'otter' => 'fig', 'hare' => 'fig', 'crow' => nil, 'otter ⑂ x' => 'fig' }
    }

    before do
      stub(Dude::Settings::SettingsFile).new('/h/dude/settings.json') { file }
      stub(file).read { read }
      stub(Dude::Transcript::DudeRegistry).new('/h/dude/roster.json') { roster }
      mock(roster).load
      stub(roster).parentage { parents }
      stub(parents).dom { |name| doms[name] }
    end

    it('is the time of the dude') { expect(sut.limit('otter')).to eq 3 }

    it('is the dom time for hare') { expect(sut.limit('hare')).to eq 10 }
    it('is the dom time for a fork') { expect(sut.limit('otter ⑂ x')).to eq 10 }
    it('is the default for crow') { expect(sut.limit('crow')).to eq 7 }

    context 'with no settings' do
      let(:read) { nil }

      it('is 5 minutes') { expect(sut.limit('crow')).to eq 5 }
    end
  end

  describe 'the objects of a call' do
    before do
      stub(Dude::Minion::Own).new('reed') { :own }
      stub(Dude::Minion::Path).new('x', '/w') { :path }
      stub(Dude::Minion::Definitions).new('/h', '/w') { :agents }
    end

    it('has the own local') { expect(sut.own('reed')).to eq :own }
    it('has the path') { expect(sut.path('x', '/w')).to eq :path }
    it('has the agents') { expect(sut.definitions('/w')).to eq :agents }
  end

  describe 'the default files' do
    include RR::DSL

    let(:file) { '/t/sid/subagents/agent-a1.jsonl' }
    let(:log) { described_class.new(nil, '/h').log('/t/sid.jsonl', 'a1') }

    before { mock(Dude::Files).foreach(file) { %w[a b] } }

    it('has its lines off the disk') { expect(log).to eq %w[a b] }
  end
end
