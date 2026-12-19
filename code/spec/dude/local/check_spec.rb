require_relative '../../spec_helper'
require_relative '../../../lib/dude/local/check'

describe Dude::Local::Check do
  include RR::DSL

  let(:sut) { described_class.new(input, claude, name) }
  let(:input) { { 'session_id' => 'sid', 'cwd' => '/fixture/bay' } }
  let(:claude) { '/fixture/.claude' }
  let(:name) { '' }
  let(:resolver) { Object.new }
  let(:eli) { Object.new }
  let(:session_name) { 'bay.oak' }
  let(:path) { '/fixture/bay/oak/CLAUDE.local.md' }
  let(:owned) { path }
  let(:hits) { ["#{path}:41 local/cap over 40 lines"] }

  before do
    stub(Dude::Local::Resolver).new(input, claude) { resolver }
    stub(resolver).name { session_name }
    stub(resolver).owned_path { owned }
    stub(File).file?(path) { true }
    stub(Dude::Silo::Eli).new(path) { eli }
    stub(eli).hits { hits }
  end

  describe '#reason' do
    it 'holds the path, the eli hit and the fix' do
      expect(sut.reason).to eq(
        [path, hits.first, Dude::Local::Check::FIX].join("\n")
      )
    end

    it 'tells the fix without a word for the human' do
      expect(sut.reason).to include(
        'Fix your local now. Keep the meaning of every ruling: ' \
        'merge or shorten lines, never drop one. ' \
        'Say nothing to the human about it.'
      )
    end

    context 'when the stop hook is already active' do
      let(:input) do
        {
          'session_id' => 'sid',
          'cwd' => '/fixture/bay',
          'stop_hook_active' => true
        }
      end

      it 'has no reason' do
        expect(sut.reason).to be_nil
      end
    end

    context 'when the name is the name of another session' do
      let(:name) { 'bay.ada' }

      it 'has no reason' do
        expect(sut.reason).to be_nil
      end
    end

    context 'when the name is the name of this session' do
      let(:name) { 'bay.oak' }

      it 'has the reason' do
        expect(sut.reason).to include(hits.first)
      end
    end

    context 'when the session has no silo name' do
      let(:session_name) { '' }

      it 'has no reason' do
        expect(sut.reason).to be_nil
      end
    end

    context 'when the local is not owned by this session' do
      let(:owned) { nil }

      it 'has no reason' do
        expect(sut.reason).to be_nil
      end
    end

    context 'when the owned local is missing' do
      before { stub(File).file?(path) { false } }

      it 'has no reason' do
        expect(sut.reason).to be_nil
      end
    end

    context 'when eli passes or fails to run' do
      let(:hits) { [] }

      it 'has no reason' do
        expect(sut.reason).to be_nil
      end
    end
  end
end
