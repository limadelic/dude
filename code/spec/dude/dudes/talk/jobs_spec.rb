require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/talk/jobs'

describe Dude::Dudes::Talk::Jobs do
  include RR::DSL

  before { stub(Dir).home { '/fixture/home' } }

  let(:disk) { Object.new }
  let(:id) { 'abcd1234' }
  let(:path) { "/fixture/home/.claude/jobs/#{id}/state.json" }
  let(:text) { '{"respawnFlags":[]}' }
  let(:sut) { described_class.new(disk) }
  let(:plain) { described_class.new }

  context 'when the state file is there' do
    before { stub(disk).read(path) { text } }

    it('gives the text of the state file') { expect(sut.read(id)).to eq text }
  end

  context 'when no disk is given' do
    before { mock(File).read(path) { text } }

    it('reads the file under home') { expect(plain.read(id)).to eq text }
  end

  context 'when the state file is missing' do
    before { stub(disk).read(path) { raise Errno::ENOENT } }

    it('gives nil') { expect(sut.read(id)).to be_nil }
  end

  context 'when the state file cannot be read' do
    before { stub(disk).read(path) { raise Errno::EACCES } }

    it('gives nil') { expect(sut.read(id)).to be_nil }
  end

  context 'when the disk fails with a bug' do
    before { stub(disk).read(path) { raise 'bug' } }

    it('raises it') { expect { sut.read(id) }.to raise_error('bug') }
  end
end
