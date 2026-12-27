require_relative '../../../../lib/dude/bin'
require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/resume/transcript_mode'

describe Dude::Dudes::Resume::TranscriptMode do
  include RR::DSL

  let(:session) { '1f23195b-1111-4222-8333-444444444444' }
  let(:claude) { '/fixture' }
  let(:pattern) { "#{claude}/.claude/projects/*/#{session}.jsonl" }
  let(:older) { "#{claude}/.claude/projects/-fixture-a/#{session}.jsonl" }
  let(:newer) { "#{claude}/.claude/projects/-fixture-b/#{session}.jsonl" }
  let(:transcripts) { [] }
  let(:mode) { 'bypassPermissions' }
  let(:disk) do
    Object.new.tap do |files|
      stub(files).glob(pattern) { transcripts }
      stub(files).mtime { Time.at(0) }
    end
  end
  let(:reader) do
    Object.new.tap { |read| stub(read).call { mode } }
  end
  let(:permission) { Object.new }
  let(:sut) { described_class.new(session, disk: disk, permission: permission) }

  before { stub(Dir).home { claude } }

  context 'when the transcript is there' do
    let(:transcripts) { [older] }

    before { stub(permission).new(older) { reader } }

    it('gives the mode of the transcript') { expect(sut.mode).to eq(mode) }
  end

  context 'when two folders hold a transcript of the session' do
    let(:transcripts) { [older, newer] }
    let(:mode) { 'default' }

    before do
      stub(disk).mtime(older) { Time.at(1) }
      stub(disk).mtime(newer) { Time.at(2) }
      stub(permission).new(newer) { reader }
    end

    it('gives the mode of the last one') { expect(sut.mode).to eq(mode) }
  end

  context 'when a transcript has no mtime' do
    let(:transcripts) { [older, newer] }
    let(:mode) { 'default' }

    before do
      stub(disk).mtime(older) { raise Errno::ENOENT, older }
      stub(disk).mtime(newer) { Time.at(1) }
      stub(permission).new(newer) { reader }
    end

    it('gives the mode of the timed one') { expect(sut.mode).to eq(mode) }
  end

  context 'when there is no transcript' do
    it('gives no mode') { expect(sut.mode).to be_nil }
  end
end
