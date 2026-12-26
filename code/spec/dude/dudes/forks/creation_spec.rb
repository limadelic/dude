require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/forks/creation'

describe Dude::Dudes::Forks::Creation do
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

    it 'prints the made line after the steps' do
      sut.call
    end

    it 'returns true' do
      expect(sut.call).to be true
    end

    it 'prints nothing to stderr' do
      expect { sut.call }.not_to output.to_stderr
    end
  end

  context 'when a step fails' do
    let(:error) { RuntimeError.new('no paint') }

    before do
      stub(undo).call { error }
      stub(words).failed(error) { 'failed: otter' }
    end

    it 'prints the failed line' do
      expect { sut.call }.to output("failed: otter\n").to_stderr
    end

    context 'with a quiet screen' do
      before { stub(Warning).warn }

      it 'returns false' do
        expect(sut.call).to be false
      end

      context 'when it was stopped by a signal' do
        let(:error) { SignalException.new('TERM') }

        it 'exits 1' do
          expect { sut.call }.to raise_error(exited)
        end
      end
    end
  end

  context 'when claude is missing' do
    let(:error) { Dude::Dudes::Claude::Missing.new }

    before { stub(undo).call { error } }

    it 'raises it again' do
      expect { sut.call }.to raise_error(Dude::Dudes::Claude::Missing)
    end
  end

  describe '.of' do
    let(:dude) { Object.new }
    let(:registry) { Object.new }
    let(:parts) { [Object.new, Object.new, Object.new] }
    let(:name) { 'otter ⑂ kit' }
    let(:look) { Object.new }

    before do
      stub(dude).name { 'otter' }
      stub(Dude::Dudes::Forks::Row).new(name, dude, 'kit') { parts[0] }
      stub(Dude::Dudes::Forks::Local).new(name) { parts[1] }
      stub(Dude::Dudes::Forks::Session).new(name, dude, registry) { parts[2] }
      stub(Dude::Dudes::Forks::Look).new(dude) { look }
    end

    it 'gives the parts and the look to the steps and the parts to the undo' do
      mock(Dude::Dudes::Forks::Steps).new(look, *parts) { steps }
      mock(Dude::Dudes::Forks::Undo).new(*parts) { undo }
      mock(Dude::Dudes::Forks::Words).new(name) { words }
      described_class.of(dude, 'kit', registry)
    end
  end
end
