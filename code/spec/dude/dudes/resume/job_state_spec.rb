require_relative '../../../../lib/dude/bin'
require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/resume/job_state'

describe Dude::Dudes::Resume::JobState do
  include RR::DSL

  let(:session) { '1f23195b-1111-4222-8333-444455556666' }
  let(:home) { '/fixture' }
  let(:own_path) { "#{home}/.claude/jobs/1f23195b/state.json" }
  let(:job_path) { "#{home}/.claude/jobs/1a2b3c4d/state.json" }
  let(:resume_path) { "#{home}/.claude/jobs/9f8e7d6c/state.json" }
  let(:id_found) { nil }
  let(:resume_found) { nil }
  let(:flags) { ['--name', 'robin'] }
  let(:json) { JSON.generate('respawnFlags' => flags) }
  let(:present) { false }
  let(:disk) do
    Object.new.tap do |files|
      stub(files).file?(own_path) { present }
    end
  end
  let(:by_id) do
    Object.new.tap { |lookup| stub(lookup).call { id_found } }
  end
  let(:by_resume) do
    Object.new.tap { |lookup| stub(lookup).call { resume_found } }
  end
  let(:finder) { Object.new }
  let(:sut) { described_class.new(session, disk: disk, finder: finder) }

  before do
    stub(Dir).home.with_no_args { home }
    stub(finder).new('sessionId', session) { by_id }
    stub(finder).new('resumeSessionId', session) { by_resume }
  end

  context 'when the job has respawn flags' do
    let(:id_found) { job_path }

    before { stub(disk).read(job_path) { json } }

    it('gives the flags of the job') { expect(sut.flags).to eq(flags) }
  end

  context 'when the job has no respawn flags' do
    let(:id_found) { job_path }
    let(:json) { '{}' }

    before { stub(disk).read(job_path) { json } }

    it('gives no flags') { expect(sut.flags).to be_nil }
  end

  context 'when the respawn flags are null' do
    let(:id_found) { job_path }
    let(:json) { '{"respawnFlags":null}' }

    before { stub(disk).read(job_path) { json } }

    it('gives an empty list') { expect(sut.flags).to eq([]) }
  end

  context 'when the job file is not json' do
    let(:id_found) { job_path }
    let(:json) { '{ broken' }

    before { stub(disk).read(job_path) { json } }

    it('gives no flags') { expect(sut.flags).to be_nil }
  end

  context 'when the job file cannot be read' do
    let(:id_found) { job_path }

    before { stub(disk).read(job_path) { raise Errno::EACCES, job_path } }

    it('gives no flags') { expect(sut.flags).to be_nil }
  end

  context 'when no job is found by session id' do
    let(:resume_found) { resume_path }
    let(:flags) { ['--permission-mode', 'plan'] }

    before { stub(disk).read(resume_path) { json } }

    it('gives the flags of the resume job') { expect(sut.flags).to eq(flags) }
  end

  context 'when the own job and the resume job have flags' do
    let(:id_found) { job_path }
    let(:resume_found) { resume_path }
    let(:resume_json) { JSON.generate('respawnFlags' => ['--model', 'opus']) }

    before do
      stub(disk).read(job_path) { json }
      stub(disk).read(resume_path) { resume_json }
    end

    it('takes the own job flags first') { expect(sut.flags).to eq(flags) }
  end

  context 'when no job is found' do
    it('gives no flags') { expect(sut.flags).to be_nil }
  end

  context 'when no job is found and the own job file is broken' do
    let(:present) { true }
    let(:json) { '{ broken' }

    before { stub(disk).read(own_path) { json } }

    it('is broken') { expect(sut.broken?).to be(true) }
  end

  context 'when no job is found and the own job file is fine' do
    let(:present) { true }

    before { stub(disk).read(own_path) { json } }

    it('is not broken') { expect(sut.broken?).to be(false) }
  end

  context 'when no job is found and there is no own job file' do
    it('is not broken') { expect(sut.broken?).to be(false) }
  end

  context 'when no job is found and the own job file cannot be read' do
    let(:present) { true }

    before { stub(disk).read(own_path) { raise Errno::EACCES, own_path } }

    it('is broken when unreadable') { expect(sut.broken?).to be(true) }
  end

  context 'when a job is found and the own job file is broken' do
    let(:id_found) { job_path }
    let(:present) { true }
    let(:json) { '{ broken' }

    it('is not broken') { expect(sut.broken?).to be(false) }
  end

  context 'when it is made with a session and no disk' do
    before { mock(Dude::Dudes::Resume::Disk).new { disk } }

    it('makes its disk') { described_class.new(session, finder: finder) }
  end

  context 'when it is made with a session and no finder' do
    let(:id_found) { job_path }
    let(:no_finder) { described_class.new(session, disk: disk) }

    before do
      mock(Dude::Job::Find).new('sessionId', session) { by_id }
      stub(disk).read(job_path) { json }
    end

    it('finds the job with Job::Find') { expect(no_finder.flags).to eq(flags) }
  end
end
