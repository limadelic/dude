require_relative '../../spec_helper'
require_relative '../../../lib/dude/dudes/fork_creation'

describe Dude::Dudes::ForkCreation do
  include RR::DSL

  let(:dude) { Object.new }
  let(:dom) { 'fig' }
  let(:registry) { Object.new }
  let(:sut) { described_class.new(dude, 'kit', registry) }
  let(:order) do
    [[:add], [:local], [:start], [:add, 'k9'], [:wait], [:sort]]
  end
  let(:undo) { [[:drop], [:drop_local], [:drop_session]] }
  let(:failed_start) { [[:add], [:local], [:start], *undo] }
  let(:failed_wait) do
    [[:add], [:local], [:start], [:add, 'k9'], [:wait], *undo]
  end
  let(:made) { "made: otter ⑂ kit\n" }
  let(:no_room) { "failed: otter ⑂ kit: no room\n" }
  let(:no_transcript) { "failed: otter ⑂ kit: no transcript for otter ⑂ kit\n" }
  let(:interrupted) { "failed: interrupted\n" }
  let(:row) { Object.new }
  let(:local) { Object.new }
  let(:session) { Object.new }
  let(:sorter) { Object.new }
  let(:calls) { [] }

  before do
    stub(dude).name { 'otter' }
    stub(dude).id { 'o1' }
    stub(dude).dom { dom }
  end

  before do
    stub(Dude::Dudes::ForkRow).new('otter ⑂ kit', dude, 'kit') { row }
    stub(row).add { |*args| calls << [:add, *args] }
    stub(row).drop { calls << [:drop] }
    stub(Dude::Dudes::ForkLocal).new('otter ⑂ kit') { local }
    stub(local).make { calls << [:local] }
    stub(local).drop { calls << [:drop_local] }
  end

  before do
    stub(Dude::Dudes::ForkSession).new('otter ⑂ kit', dude, registry) { session }
    stub(session).start do
      calls << [:start]
      'k9'
    end
    stub(session).wait('k9') { calls << [:wait] }
    stub(session).drop { calls << [:drop_session] }
  end

  before do
    stub(Dude::Dudes::Paint).job_of('o1') { nil }
    stub(Dude::Dom::Sort).new(dom) { sorter }
    stub(sorter).call { calls << [:sort] }
    stub(Dude::Dudes::Hush).run { |&block| block.call }
    stub(Dude::Dudes::Hush).quiet
    stub(Dude::Dudes::Hush).each { |items, &block| items.each(&block) }
  end

  describe '#call' do
    it 'prints that the fork is made' do
      expect { sut.call }.to output(made).to_stdout
    end

    it 'adds the row, makes the local, starts, then waits and sorts' do
      expect { sut.call }.to output(made).to_stdout
      expect(calls).to eq(order)
    end

    it 'returns true when the fork is made' do
      expect { expect(sut.call).to be true }.not_to output.to_stderr
    end

    context 'when the parent has a color' do
      let(:paint) { Object.new }

      before do
        stub(Dude::Dudes::Paint).job_of('o1') { { color: 'blue' } }
      end

      it 'paints the fork in the color of the parent' do
        mock(Dude::Dudes::Paint).new('k9', 'blue') { paint }
        mock(paint).call
        expect { sut.call }.to output(made).to_stdout
      end
    end

    context 'when the parent has no dom' do
      let(:dom) { nil }

      it 'does not sort and still makes the fork' do
        dont_allow(Dude::Dom::Sort).new
        expect { sut.call }.to output(made).to_stdout
      end
    end

    context 'when the start fails' do
      before do
        stub(session).start do
          calls << [:start]
          raise Dude::Dudes::Claude::Failed, 'no room'
        end
      end

      it 'prints the failed line to stderr and returns false' do
        expect { expect(sut.call).to be false }.to output(no_room).to_stderr
      end

      it 'undoes the row, the local and the session' do
        expect { sut.call }.to output(no_room).to_stderr
        expect(calls).to eq(failed_start)
      end
    end

    context 'when the wait fails' do
      before do
        stub(session).wait('k9') do
          calls << [:wait]
          raise Dude::Dudes::Claude::Failed, 'no transcript for otter ⑂ kit'
        end
      end

      it 'prints the failed line and undoes everything' do
        expect { sut.call }.to output(no_transcript).to_stderr
        expect(calls).to eq(failed_wait)
      end
    end

    context 'when claude is not on the path' do
      before do
        stub(session).start do
          calls << [:start]
          raise Dude::Dudes::Claude::Missing
        end
      end

      it 'undoes everything, then raises again' do
        expect { sut.call }.to raise_error(Dude::Dudes::Claude::Missing)
        expect(calls).to eq(failed_start)
      end
    end

    context 'when the human stops the start' do
      let(:exit_error) do
        sut.call
        nil
      rescue SystemExit => error
        error
      end

      before do
        stub(session).start do
          calls << [:start]
          raise Interrupt
        end
      end

      it 'prints that it was interrupted' do
        expect { exit_error }.to output(interrupted).to_stderr
      end

      it 'exits 1' do
        expect { expect(exit_error.status).to eq(1) }
          .to output(interrupted).to_stderr.and output('').to_stdout
      end

      it 'undoes everything' do
        expect { sut.call }.to raise_error(SystemExit)
        expect(calls).to eq(failed_start)
      end
    end
  end
end
