require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/talk/jobs'

describe Dude::Dudes::Talk::Jobs do
  include RR::DSL

  before { stub(Dir).home.with_no_args { '/fixture/home' } }

  let(:id) { 'abcd1234' }
  let(:path) { "/fixture/home/.claude/jobs/#{id}/state.json" }
  let(:text) { '{"respawnFlags":[]}' }
  let(:sut) { described_class.new }

  context 'when the state file is there' do
    before { stub(File).read(path) { text } }

    it('gives the text of the state file') { expect(sut.read(id)).to eq text }
  end

  context 'when the state file is missing' do
    before { stub(File).read(path) { raise Errno::ENOENT } }

    it('gives nil') { expect(sut.read(id)).to be_nil }
  end

  context 'when the state file cannot be read' do
    before { stub(File).read(path) { raise Errno::EACCES } }

    it('gives nil') { expect(sut.read(id)).to be_nil }
  end

  context 'when the read fails with a bug' do
    before { stub(File).read(path) { raise 'bug' } }

    it('raises it') { expect { sut.read(id) }.to raise_error('bug') }
  end
end
