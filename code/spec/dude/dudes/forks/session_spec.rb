require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/forks/session'

describe Dude::Dudes::Forks::Session do
  include RR::DSL

  let(:dude) { Object.new }
  let(:registry) { Object.new }
  let(:fresh_registry) { Object.new }
  let(:jobs) { Object.new }
  let(:start) { Object.new }
  let(:waiter) { Object.new }
  let(:failed) { Dude::Dudes::Claude::Failed }
  let(:no_own) { 'otter ⑂ kit got no own session' }
  let(:no_transcript) { 'no transcript for otter ⑂ kit' }
  let(:sut) { described_class.new('otter ⑂ kit', dude, registry) }

  before do
    stub(dude).name { 'otter' }
    stub(dude).id { 'o1' }
    stub(dude).dom { 'fig' }
    stub(Dude::Dudes::FreshJobs).ids { ['job0'] }
    stub(Dude::Dudes::FreshJobs).new('otter ⑂ kit', ['job0']) { jobs }
  end

  describe '#start' do
    let(:folder) { '/fixture/fig' }
    let(:id) { 'k9' }

    before do
      stub(Dude::Dudes::ResumeFlags).loaded { fresh_registry }
      stub(start).call { id }
      stub(Dude::Dudes::Birth::StartFolder).of('otter', 'fig', registry) { folder }
      stub(Dude::Dudes::Forks::Start)
        .new('otter ⑂ kit', folder, dude, fresh_registry) { start }
    end

    it 'starts in the folder of the parent and gives the id' do
      expect(sut.start).to eq('k9')
    end

    context 'when there is no folder' do
      let(:folder) { nil }

      it { expect { sut.start }.to raise_error(failed, 'no folder') }
    end

    context 'when the session is the one of the parent' do
      let(:id) { 'o1' }

      it { expect { sut.start }.to raise_error(failed, no_own) }
    end
  end

  describe '#start with the registry it loads' do
    let(:roster) { Object.new }

    before do
      stub(Dude::Transcript::DudeRegistry).new { roster }
      stub(roster).load
      stub(Dude::Dudes::Birth::StartFolder).of('otter', 'fig', registry) { '/fixture/fig' }
      mock(Dude::Dudes::Forks::Start).new('otter ⑂ kit', '/fixture/fig', dude, roster) { start }
      stub(start).call { 'k9' }
    end

    it('starts with the registry it loads') { expect(sut.start).to eq('k9') }
  end

  describe '#wait' do
    before { stub(Dude::Dudes::Birth::TranscriptWait).new('k9') { waiter } }

    context 'when the transcript is not there' do
      before { stub(waiter).call { false } }

      it { expect { sut.wait('k9') }.to raise_error(failed, no_transcript) }
    end

    context 'when the transcript is there' do
      before { stub(waiter).call { true } }

      it { expect { sut.wait('k9') }.not_to raise_error }
    end
  end

  describe '#drop' do
    it 'drops the jobs' do
      mock(jobs).drop
      sut.drop
    end
  end
end
