require_relative '../../../../lib/dude/bin'
require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/resume/skip_flag'

describe Dude::Dudes::Resume::SkipFlag do
  include RR::DSL

  let(:session) { '1f23195b-1111-4222-8333-444455556666' }
  let(:skip) { Dude::Dudes::Birth::Start::SKIP }
  let(:broken) { false }
  let(:flags) { nil }
  let(:mode) { 'default' }
  let(:job) do
    Object.new.tap do |state|
      stub(state).broken? { broken }
      stub(state).flags { flags }
    end
  end
  let(:log) { Object.new.tap { |read| stub(read).mode { mode } } }
  let(:sut) { described_class.new(session, job: job, log: log) }
  let(:away) { described_class.new(nil, job: job, log: log) }

  it('gives no flag without a session') { expect(away.call).to eq([]) }

  context 'when its own job file is broken' do
    let(:broken) { true }

    before { dont_allow(job).flags }

    it('gives no flag') { expect(sut.call).to eq([]) }
  end

  context 'when its job has the skip flag' do
    let(:flags) { [skip] }

    it('gives the skip flag') { expect(sut.call).to eq([skip]) }
  end

  context 'when its job has the mode as two words' do
    let(:flags) { ['--permission-mode', 'bypassPermissions'] }

    it('gives the skip flag') { expect(sut.call).to eq([skip]) }
  end

  context 'when its job has the mode with equals' do
    let(:flags) { ['--permission-mode=bypassPermissions'] }

    it('gives the skip flag') { expect(sut.call).to eq([skip]) }
  end

  context 'when its job has another mode and transcript says bypass' do
    let(:flags) { ['--permission-mode', 'acceptEdits'] }
    let(:mode) { 'bypassPermissions' }

    before { dont_allow(log).mode }

    it('gives no flag') { expect(sut.call).to eq([]) }
  end

  context 'when its job has flags with no skip and transcript says bypass' do
    let(:flags) { ['--name', 'robin'] }
    let(:mode) { 'bypassPermissions' }

    before { dont_allow(log).mode }

    it('gives no flag') { expect(sut.call).to eq([]) }
  end

  context 'when its job has no flags and transcript says bypass' do
    let(:mode) { 'bypassPermissions' }

    it('gives the skip flag') { expect(sut.call).to eq([skip]) }
  end

  context 'when its job has no flags and transcript says default' do
    it('gives no flag') { expect(sut.call).to eq([]) }
  end
end
