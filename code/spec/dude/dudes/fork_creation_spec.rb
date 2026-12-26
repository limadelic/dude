require_relative '../../spec_helper'
require_relative '../../../lib/dude/dudes/fork_creation'

describe Dude::Dudes::ForkCreation do
  include RR::DSL

  let(:dude) { Object.new }
  let(:registry) { Object.new }
  let(:sut) { described_class.new(dude, 'kit', registry) }
  let(:order) do
    [[:add], [:local], [:start], [:add, 'k9'], [:wait], [:place]]
  end
  let(:undo) { [[:drop], [:drop_local], [:drop_session]] }
  let(:failed_start) { [[:add], [:local], [:start], *undo] }
  let(:failed_wait) do
    [[:add], [:local], [:start], [:add, 'k9'], [:wait], *undo]
  end
  let(:failed_place) do
    [[:add], [:local], [:start], [:add, 'k9'], [:wait], [:place], *undo]
  end
  let(:made) { "made: otter ⑂ kit\n" }
  let(:no_own) do
    "failed: otter ⑂ kit: otter ⑂ kit got no own session\n"
  end
  let(:no_paint) { "failed: otter ⑂ kit: no paint\n" }
  let(:no_transcript) { "failed: otter ⑂ kit: no transcript for otter ⑂ kit\n" }
  let(:interrupted) { "failed: interrupted\n" }
  let(:row) { Object.new }
  let(:local) { Object.new }
  let(:session) { Object.new }
  let(:place) { Object.new }
  let(:calls) { [] }
  let(:start_error) { nil }
  let(:wait_error) { nil }
  let(:place_error) { nil }
  let(:status) do
    sut.call
  rescue SystemExit => error
    error.status
  end

  before do
    $stdout = StringIO.new
    $stderr = StringIO.new
  end

  after do
    $stdout = STDOUT
    $stderr = STDERR
  end

  before do
    stub(dude).name { 'otter' }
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
    stub(Dude::Dudes::ForkSession).new('otter ⑂ kit', dude, registry) do
      session
    end
    stub(session).start do
      calls << [:start]
      raise start_error if start_error

      'k9'
    end
    stub(session).wait('k9') do
      calls << [:wait]
      raise wait_error if wait_error
    end
    stub(session).drop { calls << [:drop_session] }
  end

  before do
    stub(Dude::Dudes::ForkPlace).new('k9', dude) { place }
    stub(place).call do
      calls << [:place]
      raise place_error if place_error
    end
    stub(Dude::Dudes::Hush).run { |&block| block.call }
    stub(Dude::Dudes::Hush).quiet
    stub(Dude::Dudes::Hush).each { |items, &block| items.each(&block) }
  end

  describe '#call' do
    it 'prints that the fork is made' do
      expect { sut.call }.to output(made).to_stdout
    end

    it 'adds the row, makes the local, starts, then waits and places' do
      sut.call
      expect(calls).to eq(order)
    end

    it 'returns true when the fork is made' do
      expect(sut.call).to be true
    end

    it 'prints nothing to stderr when the fork is made' do
      expect { sut.call }.not_to output.to_stderr
    end

    context 'when the start fails' do
      let(:start_error) do
        Dude::Dudes::Claude::Failed.new('otter ⑂ kit got no own session')
      end

      it 'prints the failed line to stderr' do
        expect { sut.call }.to output(no_own).to_stderr
      end

      it 'returns false' do
        expect(sut.call).to be false
      end

      it 'undoes the row, the local and the session' do
        sut.call
        expect(calls).to eq(failed_start)
      end
    end

    context 'when the wait fails' do
      let(:wait_error) do
        Dude::Dudes::Claude::Failed.new('no transcript for otter ⑂ kit')
      end

      it 'prints no transcript' do
        expect { sut.call }.to output(no_transcript).to_stderr
      end

      it 'undoes everything' do
        sut.call
        expect(calls).to eq(failed_wait)
      end
    end

    context 'when the place fails' do
      let(:place_error) { Dude::Dudes::Claude::Failed.new('no paint') }

      it 'prints no paint' do
        expect { sut.call }.to output(no_paint).to_stderr
      end

      it 'undoes everything' do
        sut.call
        expect(calls).to eq(failed_place)
      end
    end

    context 'when claude is not on the path' do
      let(:start_error) { Dude::Dudes::Claude::Missing.new }

      let(:missed) do
        sut.call
      rescue Dude::Dudes::Claude::Missing
        nil
      end

      it 'raises Claude::Missing' do
        expect { sut.call }.to raise_error(Dude::Dudes::Claude::Missing)
      end

      it 'undoes everything' do
        missed
        expect(calls).to eq(failed_start)
      end
    end

    context 'when the human stops the start' do
      let(:start_error) { Interrupt.new }

      it 'prints that it was interrupted' do
        expect { status }.to output(interrupted).to_stderr
      end

      it 'prints nothing to stdout' do
        expect { status }.not_to output.to_stdout
      end

      it 'exits 1' do
        expect(status).to eq(1)
      end

      it 'undoes everything' do
        status
        expect(calls).to eq(failed_start)
      end
    end
  end
end
