require_relative '../../spec_helper'
require_relative '../../../lib/dude/dudes/fork_session'

describe Dude::Dudes::ForkSession do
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
  end

  before do
    stub(Dude::Dudes::FreshJobs).ids { ['job0'] }
    stub(Dude::Dudes::FreshJobs).new('otter ⑂ kit', ['job0']) { jobs }
    stub(Dude::Dudes::ResumeFlags).default_registry { fresh_registry }
  end

  describe '#start' do
    let(:folder) { '/fixture/fig' }
    let(:id) { 'k9' }

    before do
      stub(start).call { id }
      stub(Dude::Dudes::StartFolder).of('otter', 'fig', registry) { folder }
      stub(Dude::Dudes::ForkStart)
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

  describe '#wait' do
    before { stub(Dude::Dudes::TranscriptWait).new('k9') { waiter } }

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
    it 'drops the jobs made with the ids read before the start' do
      mock(jobs).drop
      sut.drop
    end
  end
end
