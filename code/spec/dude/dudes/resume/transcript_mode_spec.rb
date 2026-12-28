require_relative '../../../../lib/dude/env'
require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/resume/transcript_mode'

describe Dude::Dudes::Resume::TranscriptMode do
  include RR::DSL

  let(:session) { '1f23195b-1111-4222-8333-444444444444' }
  let(:home) { '/fixture' }
  let(:pattern) { "#{home}/.claude/projects/*/#{session}.jsonl" }
  let(:older) { "#{home}/.claude/projects/-fixture-a/#{session}.jsonl" }
  let(:newer) { "#{home}/.claude/projects/-fixture-b/#{session}.jsonl" }
  let(:transcripts) { [] }
  let(:mode) { 'bypassPermissions' }
  let(:disk) do
    Object.new.tap do |files|
      stub(files).glob(pattern) { transcripts }
    end
  end
  let(:reader) { Object.new.tap { |read| stub(read).call { mode } } }
  let(:permission) { Object.new }
  let(:sut) { described_class.new(session, disk: disk, permission: permission) }

  before { stub(Dir).home.with_no_args { home } }

  context 'when the transcript is there' do
    let(:transcripts) { [older] }

    before do
      stub(disk).mtime(older) { Time.at(0) }
      stub(permission).new(older) { reader }
    end

    it('gives the mode of the transcript') { expect(sut.mode).to eq(mode) }
  end

  context 'when two folders hold a transcript' do
    let(:transcripts) { [older, newer] }
    let(:mode) { 'default' }

    before do
      stub(disk).mtime(older) { Time.at(1) }
      stub(disk).mtime(newer) { Time.at(2) }
      stub(permission).new(newer) { reader }
    end

    it('gives the mode of the last one') { expect(sut.mode).to eq(mode) }
  end

  context 'when one transcript has no mtime' do
    let(:transcripts) { [older, newer] }
    let(:mode) { 'default' }

    before do
      stub(disk).mtime(older) { raise Errno::ENOENT, older }
      stub(disk).mtime(newer) { Time.at(1) }
      stub(permission).new(newer) { reader }
    end

    it('gives the mode of the timed one') { expect(sut.mode).to eq(mode) }
  end

  context 'when the only transcript has no mtime and no mode' do
    let(:transcripts) { [older] }
    let(:mode) { nil }

    before do
      stub(disk).mtime(older) { raise Errno::ENOENT, older }
      stub(permission).new(older) { reader }
    end

    it('gives no mode') { expect(sut.mode).to be_nil }
  end

  context 'when there is no transcript' do
    before { dont_allow(permission).new }

    it('gives no mode') { expect(sut.mode).to be_nil }
  end

  context 'when it is made with a session and no disk' do
    before { mock(Dude::Dudes::Resume::Disk).new { disk } }

    it('makes its disk') { described_class.new(session, permission:) }
  end

  context 'when it is made with a session and no permission reader' do
    let(:transcripts) { [older] }
    let(:no_reader) { described_class.new(session, disk: disk) }

    before do
      stub(disk).mtime(older) { Time.at(0) }
      mock(Dude::Transcript::PermissionMode).new(older) { reader }
    end

    it('reads the mode with the reader') { expect(no_reader.mode).to eq(mode) }
  end
end
