require_relative '../../spec_helper'
require_relative '../../../lib/dude/dudes/fork_creation'

describe Dude::Dudes::ForkCreation do
  include RR::DSL

  let(:sut) { described_class.new(steps, undo, words) }
  let(:steps) { Object.new }
  let(:undo) { Object.new }
  let(:words) { Object.new }
  let(:exited) { an_instance_of(SystemExit).and(having_attributes(status: 1)) }

  before { stub(Dude::Dudes::Hush).run { |&work| work.call } }

  context 'when the steps are done' do
    before do
      stub(undo).call do |&work|
        work.call
        nil
      end
      stub(words).made { 'made: otter' }
      mock(steps).call.ordered
      mock($stdout).puts('made: otter').ordered
    end

    it 'says made after the steps' do
      sut.call
    end

    it 'returns true' do
      expect(sut.call).to be true
    end
  end

  context 'when a step fails' do
    let(:error) { RuntimeError.new('no paint') }

    before do
      stub(undo).call { error }
      stub(words).failed(error) { 'failed: otter' }
      stub(Warning).warn
    end

    it 'says why' do
      mock(Warning).warn("failed: otter\n", category: nil)
      sut.call
    end

    it 'returns false' do
      expect(sut.call).to be false
    end
  end

  context 'when the human stops a step' do
    let(:error) { SignalException.new('TERM') }

    before do
      stub(undo).call { error }
      stub(words).failed(error) { 'failed: interrupted' }
      stub(Warning).warn
    end

    it 'says why' do
      mock(Warning).warn("failed: interrupted\n", category: nil)
      expect { sut.call }.to raise_error(SystemExit)
    end

    it 'exits 1' do
      mock(Warning).warn("failed: interrupted\n", category: nil)
      expect { sut.call }.to raise_error(exited)
    end
  end

  context 'when claude is missing' do
    let(:error) { Dude::Dudes::Claude::Missing.new }

    before { stub(undo).call { error } }

    it 'raises it again' do
      expect { sut.call }.to raise_error(Dude::Dudes::Claude::Missing)
    end
  end
end
