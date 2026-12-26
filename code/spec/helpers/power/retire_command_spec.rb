require_relative '../../spec_helper'
require_relative '../../../lib/dude/helpers/power/retire_command'

describe Dude::Helpers::Power::RetireCommand do
  include RR::DSL

  let(:sut) { described_class.new(words, registry) }
  let(:words) { %w[@ otter] }
  let(:registry) { Object.new }
  let(:targets) { Object.new }
  let(:retirement) { Object.new }
  let(:park) { Object.new }
  let(:writer) { Object.new }
  let(:dudes) { [Dude::Helpers::MoveTarget.new('otter', 'o1', 'plum')] }

  def remove
    sut.remove
  rescue SystemExit => e
    raise "unexpected exit #{e.status}"
  end

  def exit_status
    sut.remove
    nil
  rescue SystemExit => e
    e.status
  end

  before do
    stub(Dude::Helpers::Targets).new(words, registry) { targets }
    stub(targets).call { dudes }
    stub(Dude::Dudes::Sleep::Park).new('otter', 'o1', dead: true) { park }
    stub(park).call
    stub(Dude::Dudes::Roster).new { writer }
    stub(writer).remove
  end

  describe '#remove' do
    it 'parks the dude, then marks it, then prints it' do
      mock(park).call.ordered
      mock(writer).remove('silos', 'otter', 'o1').ordered
      expect { remove }.to output("removed: otter\n").to_stdout
    end

    it 'parks the dude dead' do
      mock(Dude::Dudes::Sleep::Park).new('otter', 'o1', dead: true) { park }
      expect { remove }.to output("removed: otter\n").to_stdout
    end

    it 'marks the dude in the silos group by its own id' do
      mock(writer).remove('silos', 'otter', 'o1')
      expect { remove }.to output("removed: otter\n").to_stdout
    end

    context 'when the park finds no live row' do
      before { stub(park).call { nil } }

      it 'marks the dude and prints it' do
        mock(writer).remove('silos', 'otter', 'o1')
        expect { remove }.to output("removed: otter\n").to_stdout
      end
    end

    context 'when the fork has no id' do
      let(:dudes) { [Dude::Helpers::MoveTarget.new('otter ⑂ kit', nil, 'plum')] }

      it 'marks the fork removed and prints it' do
        mock(Dude::Dudes::Sleep::Park).new('otter ⑂ kit', nil, dead: true) { park }
        mock(writer).remove('silos', 'otter ⑂ kit', nil)
        expect { remove }.to output("removed: otter ⑂ kit\n").to_stdout
      end
    end

    context 'when the set is empty' do
      let(:dudes) { [] }

      it 'prints nothing' do
        dont_allow(writer).remove
        expect { remove }.not_to output.to_stdout
      end
    end

    context 'when the dude has a live fork' do
      it 'parks and marks only the named dude' do
        stub(registry).roster { { 'heron ⑂ dew' => { 'id' => 'd1' } } }
        dont_allow(Dude::Dudes::Sleep::Park).new('heron ⑂ dew', anything, anything)
        dont_allow(writer).remove('silos', 'heron ⑂ dew', anything)
        expect { remove }.to output("removed: otter\n").to_stdout
      end
    end

    context 'when the park of the dude fails' do
      let(:gull) { Dude::Helpers::MoveTarget.new('gull', 'g1', 'plum') }
      let(:gull_park) { Object.new }
      let(:dudes) { [Dude::Helpers::MoveTarget.new('otter', 'o1', 'plum'), gull] }

      before do
        stub(park).call { raise Dude::Dudes::Claude::Failed, 'no room' }
        stub(Dude::Dudes::Sleep::Park).new('gull', 'g1', dead: true) { gull_park }
        stub(gull_park).call
      end

      it 'marks the failed dude' do
        mock(writer).remove('silos', 'otter', 'o1')
        exit_status
      end

      it 'prints the failure and gives the next dude its turn' do
        mock(writer).remove('silos', 'gull', 'g1')
        expect { exit_status }.to output("failed: otter: no room\nremoved: gull\n").to_stdout
      end

      it 'exits 1 at the end' do
        expect(exit_status).to eq 1
      end
    end

    context 'when the park of the dude is busy' do
      before { stub(park).call { raise Dude::Dudes::Claude::Busy, 'busy' } }

      it 'does not mark the dude' do
        dont_allow(writer).remove
        exit_status
      end

      it 'prints the failure' do
        expect { exit_status }.to output("failed: otter: busy\n").to_stdout
      end

      it 'exits 1' do
        expect(exit_status).to eq 1
      end
    end

    context 'when the only filter is the dom' do
      let(:words) { %w[dom plum rm] }

      before do
        stub(Dude::Dom::Retirement).new('plum', registry) { retirement }
      end

      it 'marks the dom before the dudes' do
        mock(retirement).remove.ordered
        mock(park).call.ordered
        mock(writer).remove('silos', 'otter', 'o1').ordered
        expect { remove }.to output("removed: otter\n").to_stdout
      end

      context 'when the dom has no dudes' do
        let(:dudes) { [] }

        it 'marks the dom only' do
          mock(retirement).remove
          expect { remove }.not_to output.to_stdout
        end
      end
    end

    context 'when the words name a dude and no dom' do
      let(:words) { %w[otter rm] }

      it 'removes the dude and leaves the dom row as it is' do
        dont_allow(Dude::Dom::Retirement).new
        mock(writer).remove('silos', 'otter', 'o1')
        expect { remove }.to output("removed: otter\n").to_stdout
      end
    end

    context 'when the dom comes with another filter' do
      let(:words) { %w[dom plum forks rm] }

      it 'removes the dude and leaves the dom row as it is' do
        dont_allow(Dude::Dom::Retirement).new
        mock(writer).remove('silos', 'otter', 'o1')
        expect { remove }.to output("removed: otter\n").to_stdout
      end
    end

    context 'when the dom is taken out by a minus' do
      let(:words) { %w[-dom plum rm] }

      it 'removes the dude and leaves the dom row as it is' do
        dont_allow(Dude::Dom::Retirement).new
        mock(writer).remove('silos', 'otter', 'o1')
        expect { remove }.to output("removed: otter\n").to_stdout
      end
    end

    context 'when Targets refuses the set' do
      let(:words) { %w[dom gecko rm] }

      before { stub(targets).call { raise Dude::Refusal, 'unknown dom: gecko' } }

      it 'marks nothing and goes up' do
        dont_allow(writer).remove
        dont_allow(Dude::Dom::Retirement).new
        expect { sut.remove }.to raise_error(SystemExit)
      end
    end
  end
end
