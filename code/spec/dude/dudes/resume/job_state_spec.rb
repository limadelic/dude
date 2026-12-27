require_relative '../../../../lib/dude/bin'
require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/resume/job_state'

describe Dude::Dudes::Resume::JobState do
  include RR::DSL

  let(:session) { '1f23195b-1111-4222-8333-444455556666' }
  let(:claude) { '/fixture' }
  let(:own) { "#{claude}/.claude/jobs/1f23195b/state.json" }
  let(:path) { "#{claude}/.claude/jobs/1a2b3c4d/state.json" }
  let(:other) { "#{claude}/.claude/jobs/9f8e7d6c/state.json" }
  let(:found) { nil }
  let(:next_found) { nil }
  let(:flags) { ['--name', 'robin'] }
  let(:state) { JSON.generate('respawnFlags' => flags) }
  let(:exists) { [] }
  let(:disk) do
    Object.new.tap do |files|
      stub(files).file? { |file| exists.include?(file) }
    end
  end
  let(:by_id) { Object.new.tap { |lookup| stub(lookup).call { found } } }
  let(:by_resume) do
    Object.new.tap { |lookup| stub(lookup).call { next_found } }
  end
  let(:finder) { Object.new }
  let(:sut) { described_class.new(session, disk: disk, finder: finder) }

  before do
    stub(Dir).home { claude }
    stub(finder).new('sessionId', session) { by_id }
    stub(finder).new('resumeSessionId', session) { by_resume }
  end

  context 'when the job has respawn flags' do
    let(:found) { path }

    before { stub(disk).read(path) { state } }

    it('gives the flags of the job') { expect(sut.flags).to eq(flags) }
  end

  context 'when the job has no respawn flags' do
    let(:found) { path }
    let(:state) { '{}' }

    before { stub(disk).read(path) { state } }

    it('gives no flags') { expect(sut.flags).to be_nil }
  end

  context 'when the respawn flags are null' do
    let(:found) { path }
    let(:state) { '{"respawnFlags":null}' }

    before { stub(disk).read(path) { state } }

    it('gives an empty list') { expect(sut.flags).to eq([]) }
  end

  context 'when the job file is not json' do
    let(:found) { path }
    let(:state) { '{ broken' }

    before { stub(disk).read(path) { state } }

    it('gives no flags') { expect(sut.flags).to be_nil }
  end

  context 'when the job file cannot be read' do
    let(:found) { path }

    before { stub(disk).read(path) { raise Errno::EACCES, path } }

    it('gives no flags') { expect(sut.flags).to be_nil }
  end

  context 'when no job is found by session id' do
    let(:next_found) { other }

    before { stub(disk).read(other) { JSON.generate('respawnFlags' => [1]) } }

    it('gives the flags of the resume job') { expect(sut.flags).to eq([1]) }
  end

  context 'when no job is found' do
    it('gives no flags') { expect(sut.flags).to be_nil }
  end

  context 'when no job is found and the own job file is broken' do
    let(:exists) { [own] }
    let(:state) { '{ broken' }

    before { stub(disk).read(own) { state } }

    it('is broken') { expect(sut.broken?).to be(true) }
  end

  context 'when no job is found and the own job file is fine' do
    let(:exists) { [own] }

    before { stub(disk).read(own) { state } }

    it('is not broken') { expect(sut.broken?).to be(false) }
  end

  context 'when no job is found and there is no own job file' do
    it('is not broken') { expect(sut.broken?).to be(false) }
  end

  context 'when no job is found and the own job file cannot be read' do
    let(:exists) { [own] }

    before { stub(disk).read(own) { raise Errno::EACCES, own } }

    it('is broken when unreadable') { expect(sut.broken?).to be(true) }
  end

  context 'when a job is found and the own job file is broken' do
    let(:found) { path }
    let(:exists) { [own] }
    let(:state) { '{ broken' }

    it('is not broken') { expect(sut.broken?).to be(false) }
  end

  context 'when it is made with a session and no disk' do
    before { mock(Dude::Dudes::Resume::Disk).new { disk } }

    it('makes its disk') { described_class.new(session, finder: finder) }
  end

  context 'when it is made with a session and no finder' do
    let(:found) { path }
    let(:made) { described_class.new(session, disk: disk) }

    before do
      mock(Dude::Job::Find).new('sessionId', session) { by_id }
      stub(disk).read(path) { JSON.generate('respawnFlags' => flags) }
    end

    it('finds the job with Job::Find') { expect(made.flags).to eq(flags) }
  end
end
