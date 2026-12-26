require_relative '../../spec_helper'
require_relative '../../../lib/dude/dudes/fork_refusal'

describe Dude::Dudes::ForkRefusal do
  include RR::DSL

  let(:sut) { described_class.new(dude, 'otter ⑂ kit', registry, live) }
  let(:dude) { Object.new }
  let(:registry) { Object.new }
  let(:roster) { {} }
  let(:live) { [] }
  let(:id) { 'o1' }
  let(:forked) { false }
  let(:transcript) { true }
  let(:taken) { false }
  let(:parentage) { Object.new }
  let(:transcript_file) { Object.new }
  let(:name_taken) { Object.new }

  before do
    stub(dude).name { 'otter' }
    stub(dude).id { id }
    stub(registry).roster { roster }
    stub(Dude::Dudes::Parentage).new(roster) { parentage }
    stub(parentage).fork?('otter') { forked }
    stub(Dude::Dudes::TranscriptFile).new(id) { transcript_file }
    stub(transcript_file).exist? { transcript }
    stub(Dude::Dudes::NameTaken)
      .new('otter ⑂ kit', registry, live) { name_taken }
    stub(name_taken).call { taken }
  end

  describe '#call' do
    context 'when the dude can be forked' do
      it { expect(sut.call).to be_nil }
    end

    context 'when the dude is a fork' do
      let(:forked) { true }

      it { expect(sut.call).to eq('otter is a fork') }
    end

    context 'when the dude has no id' do
      let(:id) { nil }

      it { expect(sut.call).to eq('no session: otter') }
    end

    context 'when the transcript of the dude is not there' do
      let(:transcript) { false }

      it { expect(sut.call).to eq('no session: otter') }
    end

    context 'when the fork name is taken in the registry' do
      let(:taken) { true }

      it { expect(sut.call).to eq('otter ⑂ kit is there already') }
    end

    context 'when a live agent has the fork name' do
      let(:live) { [{ 'name' => 'otter ⑂ kit' }] }
      let(:taken) { true }

      it { expect(sut.call).to eq('otter ⑂ kit is there already') }
    end

    context 'when the dude is a fork and has no id' do
      let(:forked) { true }
      let(:id) { nil }

      it { expect(sut.call).to eq('otter is a fork') }
    end

    context 'when the dude is a fork and the name is taken' do
      let(:forked) { true }
      let(:taken) { true }

      it { expect(sut.call).to eq('otter is a fork') }
    end

    context 'when there is no session and the name is taken' do
      let(:id) { nil }
      let(:taken) { true }

      it { expect(sut.call).to eq('no session: otter') }
    end
  end
end
