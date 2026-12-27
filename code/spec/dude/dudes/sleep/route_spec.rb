require_relative '../../../spec_helper'
require 'dude/dudes/sleep/route'

describe Dude::Dudes::Sleep::Route do
  include RR::DSL

  let(:agents) { Object.new }
  let(:session) { 'roster-session' }
  let(:folder) { nil }
  let(:sut) { described_class.new('walter', session, folder, agents) }
  let(:live) { [] }
  let(:all) { [] }
  let(:job) do
    {
      'name' => 'walter', 'sessionId' => 'other', 'id' => 's1',
      'cwd' => '/fixture/job', 'state' => 'stopped'
    }
  end

  before do
    stub(agents).rows { live }
    stub(agents).rows('--all') { all }
  end

  describe '#live' do
    context 'when the name has another session' do
      let(:live) { [{ 'name' => 'walter', 'sessionId' => 'other' }] }

      it('finds the row by name') { expect(sut.live).to eq live.first }
    end

    context 'when the session has another name' do
      let(:live) { [{ 'name' => 'donny', 'sessionId' => session }] }

      it('finds the row by session') { expect(sut.live).to eq live.first }
    end

    context 'when no row is live' do
      it('finds nothing') { expect(sut.live).to be_nil }
    end
  end

  describe '#stopped' do
    context 'when the name has another session' do
      let(:all) { [job] }

      it('finds the row by name') { expect(sut.stopped).to eq job }
    end

    context 'when two rows have the name' do
      let(:mine) { job.merge('sessionId' => session, 'id' => 's2') }
      let(:all) { [job, mine] }

      it('finds the row of the session') { expect(sut.stopped).to eq mine }
    end

    context 'when two rows have the name and none the session' do
      let(:all) { [job, job.merge('id' => 's2')] }
      let(:failed) { Dude::Dudes::Claude::Failed }

      it 'raises both ids' do
        expect { sut.stopped }.to raise_error(failed, '2 sessions: s1, s2')
      end
    end

    context 'when the row has no id' do
      let(:all) { [job.except('id')] }

      it('finds nothing') { expect(sut.stopped).to be_nil }
    end

    context 'when the row is of another dude' do
      let(:all) { [job.merge('name' => 'donny')] }

      it('finds nothing') { expect(sut.stopped).to be_nil }
    end
  end

  describe '#cwd' do
    context 'when a job is stopped' do
      let(:all) { [job] }
      let(:folder) { '/fixture/walter' }

      it('is the folder of the job') { expect(sut.cwd).to eq '/fixture/job' }
    end

    context 'when only a folder is given' do
      let(:folder) { '/fixture/job/../given' }

      it('is the given folder') { expect(sut.cwd).to eq '/fixture/given' }
    end

    context 'when nothing is known' do
      it('is empty') { expect(sut.cwd).to be_nil }
    end
  end
end
