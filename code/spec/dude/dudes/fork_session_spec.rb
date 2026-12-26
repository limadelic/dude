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
  let(:args) { ['otter ⑂ kit', '/fixture/fig', dude, fresh_registry] }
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
    before { stub(start).call { 'k9' } }

    it 'gives the id of the fork' do
      stub(Dude::Dudes::StartFolder).of('otter', 'fig', registry) { '/fixture/fig' }
      stub(Dude::Dudes::ForkStart).new(*args) { start }
      expect(sut.start).to eq('k9')
    end

    it 'starts the fork with the fresh registry' do
      stub(Dude::Dudes::StartFolder).of('otter', 'fig', registry) { '/fixture/fig' }
      mock(Dude::Dudes::ForkStart).new(*args) { start }
      sut.start
    end

    it 'gets the folder from the given registry' do
      mock(Dude::Dudes::StartFolder).of('otter', 'fig', registry) { '/fixture/fig' }
      stub(Dude::Dudes::ForkStart).new(*args) { start }
      sut.start
    end

    context 'when there is no folder' do
      before { stub(Dude::Dudes::StartFolder).of('otter', 'fig', registry) { nil } }

      it { expect { sut.start }.to raise_error(failed, 'no folder') }
    end

    context 'when the session is the one of the parent' do
      before do
        stub(Dude::Dudes::StartFolder).of('otter', 'fig', registry) { '/fixture/fig' }
        stub(Dude::Dudes::ForkStart).new(*args) { start }
        stub(start).call { 'o1' }
      end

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
