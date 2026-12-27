require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/forks/creation'

describe Dude::Dudes::Forks::Creation do
  include RR::DSL

  let(:sut) { described_class.new('otter ⑂ kit', row, local, session, look) }
  let(:row) { Object.new }
  let(:local) { Object.new }
  let(:session) { Object.new }
  let(:look) { Object.new }
  let(:undo) { Object.new }
  let(:exited) { an_instance_of(SystemExit).and(having_attributes(status: 1)) }

  before do
    stub(Dude::Dudes::Hush).run { |&work| work.call }
    stub(Dude::Dudes::Forks::Undo).new(row, local, session) { undo }
  end

  context 'when the steps are done' do
    before do
      stub(undo).call do |&work|
        work.call
        nil
      end
      mock(Dude::Dudes::Hush).run { |&work| work.call }
      mock(row).hold.ordered
      mock(local).make.ordered
      mock(session).start { 'k9' }.ordered
      mock(row).seat('k9').ordered
      mock(session).wait('k9').ordered
      mock(look).call('k9').ordered
      mock($stdout).puts('made: otter ⑂ kit').ordered
    end

    it 'runs the steps in their order' do
      sut.call
    end

    it 'runs the steps in a hush' do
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

    before { stub(undo).call { error } }

    it 'prints the failed line' do
      expect { sut.call }.to output("failed: otter ⑂ kit: no paint\n").to_stderr
    end

    context 'with a quiet screen' do
      before { stub(Warning).warn }

      it 'returns false' do
        expect(sut.call).to be false
      end
    end

    context 'when it was stopped by a signal' do
      let(:error) { SignalException.new('TERM') }

      before { mock(Warning).warn("failed: interrupted\n", category: nil) }

      it 'prints the interrupted line and exits 1' do
        expect { sut.call }.to raise_error(exited)
      end
    end
  end

  context 'when claude is missing' do
    let(:error) do
      raise Dude::Dudes::Claude::Missing, 'claude is not on PATH'
    rescue Dude::Dudes::Claude::Missing => e
      e
    end

    before { stub(undo).call { error } }

    it 'raises it again' do
      expect { sut.call }.to raise_error(Dude::Dudes::Claude::Missing)
    end
  end

  describe '.of' do
    let(:dude) { Object.new }
    let(:registry) { Object.new }
    let(:name) { 'otter ⑂ kit' }

    before do
      stub(dude).name { 'otter' }
      stub(Dude::Dudes::Forks::Row).new(name, dude, 'kit') { row }
      stub(Dude::Dudes::Forks::Local).new(name) { local }
      stub(Dude::Dudes::Forks::Session).new(name, dude, registry) { session }
      stub(Dude::Dudes::Forks::Look).new(dude) { look }
      stub(undo).call do |&work|
        work.call
        nil
      end
      mock(row).hold.ordered
      mock(local).make.ordered
      mock(session).start { 'k9' }.ordered
      mock(row).seat('k9').ordered
      mock(session).wait('k9').ordered
      mock(look).call('k9').ordered
      mock($stdout).puts('made: otter ⑂ kit').ordered
    end

    it 'makes the fork from its parts and the look' do
      described_class.of(dude, 'kit', registry).call
    end
  end
end
