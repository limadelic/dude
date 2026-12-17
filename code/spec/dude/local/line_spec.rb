require_relative '../../spec_helper'
require_relative '../../../lib/dude/local/line'

describe Dude::Local::Line do
  include RR::DSL

  let(:sut) { described_class.new(input, claude) }
  let(:input) { { 'session_id' => 'sid', 'cwd' => '/fixture/silo' } }
  let(:claude) { '/fixture/.claude' }
  let(:path) { '/fixture/silo/CLAUDE.local.local.md' }
  let(:resolver) { Object.new }

  before do
    stub(Dude::Local::Resolver).new(input, claude) { resolver }
    stub(resolver).path { path }
    stub(File).exist?(path) { true }
  end

  describe '#call' do
    it 'names the local and what goes in it' do
      expect(sut.call).to eq(
        "Your local: #{path}. " \
          'Each ruling and the riley go there, word for word with the date.'
      )
    end

    context 'when the local is missing' do
      before { stub(File).exist?(path) { false } }

      it 'says so at the end of the line' do
        expect(sut.call).to end_with('with the date. (missing, create it)')
      end
    end
  end
end
