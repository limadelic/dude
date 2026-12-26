require_relative '../../spec_helper'
require_relative '../../../lib/dude/helpers/power/retire_command'

describe Dude::Helpers::Power::RetireCommand do
  include RR::DSL

  let(:sut) { described_class.new(words, registry) }
  let(:words) { %w[@ otter] }
  let(:registry) { Object.new }
  let(:retired) { Object.new }
  let(:selection) { Object.new }
  let(:agents) { Object.new }
  let(:writer) { Object.new }
  let(:park) { Object.new }
  let(:wake) { Object.new }
  let(:names) { ['otter'] }
  let(:caller_id) { nil }
  let(:calls) { [] }
  let(:roster) do
    {
      'otter' => { 'id' => 'o1', 'dom' => 'plum' },
      'gull' => { 'id' => 'g1', 'dom' => 'plum' }
    }
  end
  let(:doms) { { 'plum' => { 'path' => '/fixture/plum' } } }

  before do
    stub(ENV).[]('CLAUDE_CODE_SESSION_ID') { caller_id }
    stub(Dude::Helpers::Selection).new(words, registry) { selection }
    stub(Dude::Helpers::Selection).new(words, retired) { selection }
    stub(selection).dude_names { names }
    stub(selection).all_names { names }
    stub(registry).roster { roster }
    stub(registry).parentage { Dude::Dudes::Parentage.new(roster) }
    stub(registry).doms { doms }
    stub(registry).retired { retired }
    stub(registry).removed_rows { {} }
    stub(retired).roster { roster }
    stub(retired).parentage { Dude::Dudes::Parentage.new(roster) }
    stub(retired).doms { doms }
    stub(Dude::Dudes::Roster).new { writer }
    stub(Dude::Loops::Agents).new { agents }
    stub(agents).rows('--all') { [] }
    stub(writer).remove { |_, name| calls << [:mark, name] }
    stub(writer).restore { |_, name| calls << [:mark, name] }
    stub(Dude::Dudes::Sleep::Park).new { |name, id| calls << [:park, id] && park }
    stub(park).call { true }
    stub(Dude::Dudes::Sleep::Wake).new { |_name, id, folder| calls << [:wake, id, folder] && wake }
    stub(wake).call
  end

  describe '#remove' do
    it 'asks for the shown dudes only' do
      mock(selection).all_names { names }
      sut.remove
    end

    it 'sets aside only the removed dudes that the words name' do
      mock(Dude::Dudes::Aside).takeover(registry, words)
      sut.remove
    end

    it 'marks the dude, then prints it' do
      expect { sut.remove }.to output("removed: otter\n").to_stdout
      expect(calls).to eq([[:park, 'o1'], [:mark, 'otter']])
    end

    context 'when the dude has no live row' do
      before { stub(park).call { nil } }

      it 'marks the dude and prints it' do
        expect { sut.remove }.to output("removed: otter\n").to_stdout
        expect(calls).to eq([[:park, 'o1'], [:mark, 'otter']])
      end
    end

    context 'when the set is empty' do
      let(:names) { [] }

      it 'prints nothing' do
        expect { sut.remove }.not_to output.to_stdout
        expect(calls).to eq([])
      end
    end

    context 'when the fork has no id' do
      let(:names) { ['heron ⑂ kit'] }
      let(:roster) do
        {
          'heron ⑂ kit' => {
            'dom' => 'plum', 'parent' => 'heron', 'fork' => 'kit'
          }
        }
      end

      it 'marks the fork removed and prints it' do
        expect { sut.remove }.to output("removed: heron ⑂ kit\n").to_stdout
        expect(calls).to eq([[:park, nil], [:mark, 'heron ⑂ kit']])
      end
    end

    context 'when the live dude has no job' do
      let(:names) { %w[otter gull] }
      let(:failing) { Object.new }

      before do
        stub(Dude::Dudes::Sleep::Park).new('otter', 'o1', dead: true) do
          calls << [:park, 'o1'] && failing
        end
        stub(failing).call { raise Dude::Dudes::Claude::Failed, 'no job' }
      end

      it 'marks the dude, names it as failed, and goes on' do
        expect do
          expect { sut.remove }.to raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        end.to output("failed: otter: no job\nremoved: gull\n").to_stdout
        expect(calls).to include([:mark, 'otter'], [:mark, 'gull'])
      end
    end

    context 'when the caller is in the set' do
      let(:names) { %w[gull otter] }
      let(:caller_id) { 'g1' }

      it 'parks the caller last' do
        expect { sut.remove }
          .to output("removed: otter\nremoved: gull\n").to_stdout
        expect(calls).to eq(
          [[:park, 'o1'], [:mark, 'otter'], [:park, 'g1'], [:mark, 'gull']]
        )
      end
    end

    context 'when the park of one dude fails' do
      let(:names) { %w[otter gull] }
      let(:failing) { Object.new }

      before do
        stub(Dude::Dudes::Sleep::Park).new('otter', 'o1', dead: true) do
          calls << [:park, 'o1'] && failing
        end
        stub(failing).call { raise Dude::Dudes::Claude::Failed, 'no room' }
        mock(writer).remove('silos', 'otter', 'o1') do
          calls << [:mark, 'otter']
        end
      end

      it 'prints the failure and gives the others their turn' do
        expect do
          expect { sut.remove }.to raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        end.to output("failed: otter: no room\nremoved: gull\n").to_stdout
        expect(calls).to include([:park, 'g1'])
      end
    end

    context 'when the dom is the only filter' do
      let(:words) { %w[dom plum rm] }
      let(:retirement) { Object.new }

      before do
        stub(Dude::Dom::Retirement).new('plum', registry) { retirement }
        stub(retirement).remove { calls << [:dom] }
      end

      it 'marks the dom before the dudes' do
        expect { sut.remove }.to output("removed: otter\n").to_stdout
        expect(calls).to eq([[:dom], [:park, 'o1'], [:mark, 'otter']])
      end

      context 'when the dom has no dudes' do
        let(:names) { [] }

        it 'marks the dom only' do
          sut.remove
          expect(calls).to eq([[:dom]])
        end
      end
    end

    context 'when the dom comes with another filter' do
      let(:words) { %w[dom plum forks rm] }

      before { dont_allow(Dude::Dom::Retirement).new }

      it 'leaves the dom row as it is' do
        expect { sut.remove }.to output("removed: otter\n").to_stdout
        expect(calls).to eq([[:park, 'o1'], [:mark, 'otter']])
      end
    end

    context 'when the dom is taken out by a minus' do
      let(:words) { %w[-dom plum rm] }

      before { dont_allow(Dude::Dom::Retirement).new }

      it 'leaves the dom row as it is' do
        expect { sut.remove }.to output("removed: otter\n").to_stdout
      end
    end

    context 'when the dom is unknown' do
      let(:words) { %w[dom gecko rm] }

      before do
        stub(selection).all_names { abort 'unknown dom: gecko' }
        dont_allow(Dude::Dom::Retirement).new
      end

      it 'marks nothing' do
        expect { expect { sut.remove }.to raise_error(SystemExit) }
          .to output("unknown dom: gecko\n").to_stderr
      end
    end

    context 'when the dom of a dude is marked' do
      let(:doms) { {} }

      it 'takes the dude out without the folder of its dom' do
        expect { sut.remove }.to output("removed: otter\n").to_stdout
      end
    end
  end

  describe '#restore' do
    let(:words) { %w[@ otter -rm] }

    context 'when the set comes from the retired registry' do
      let(:live_set) { Object.new }

      before do
        stub(Dude::Helpers::Selection).new(words, registry) { live_set }
        stub(live_set).dude_names { [] }
      end

      it 'restores the names that the retired registry gives' do
        expect { sut.restore }.to output("back: otter\n").to_stdout
      end

      it 'sets aside only the removed dudes that the words name' do
        mock(Dude::Dudes::Aside).takeover(registry, words)
        expect { sut.restore }.to output("back: otter\n").to_stdout
      end
    end

    context 'when the set is asked for every row' do
      before { mock(selection).dude_names(every: true) { names } }

      it 'restores the rows that no session shows' do
        expect { sut.restore }.to output("back: otter\n").to_stdout
      end
    end

    it 'unmarks the dude, wakes it in its dom folder, then prints it' do
      expect { sut.restore }.to output("back: otter\n").to_stdout
      expect(calls).to eq(
        [[:mark, 'otter'], [:wake, 'o1', '/fixture/plum']]
      )
    end

    context 'when the dude is live and has a parked row' do
      let(:wake) { Object.new }

      before do
        stub(Dude::Dudes::Sleep::Wake).new('otter', 'o1', '/fixture/plum') { wake }
        mock(wake).call { false }
        dont_allow(Dude::Dudes::Claude).run
      end

      it 'wakes it through Wake only, never from the parked row' do
        expect { sut.restore }.to output("back: otter\n").to_stdout
      end
    end

    context 'when the launch of the dude comes up' do
      let(:revival) { Object.new }

      before do
        stub(wake).call { 'j1' }
        stub(Dude::Dudes::Sleep::Revive).new { |launches| calls << [:revive, launches] && revival }
        stub(revival).call { {} }
        stub(revival).failed { {} }
      end

      it 'prints it back and exits 0' do
        expect { sut.restore }.to output("back: otter\n").to_stdout
        expect(calls).to include([:revive, { 'otter' => 'j1' }])
      end
    end

    context 'when the launch of the dude does not come up' do
      let(:revival) { Object.new }

      before do
        stub(wake).call { 'j1' }
        stub(Dude::Dudes::Sleep::Revive).new { |launches| calls << [:revive, launches] && revival }
        stub(revival).call { { 'otter' => 'no job' } }
        stub(revival).failed { {} }
      end

      it 'names the dude as failed, keeps its row and exits 1' do
        expect do
          expect { sut.restore }.to raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        end.to output(
          "failed: otter: not live after 60 s, state no job\n"
        ).to_stdout
      end
    end

    context 'when the dom of the dude is marked' do
      before { stub(registry).doms { {} } }

      it 'wakes the dude in the folder of that dom' do
        expect { sut.restore }.to output("back: otter\n").to_stdout
        expect(calls).to include([:wake, 'o1', '/fixture/plum'])
      end
    end

    context 'when the wake of the dude fails' do
      let(:failing) { Object.new }

      before do
        stub(Dude::Dudes::Sleep::Wake).new('otter', 'o1', '/fixture/plum') { failing }
        stub(failing).call { raise Dude::Dudes::Claude::Failed, 'no room' }
      end

      it 'prints the failure, keeps the mark off, and exits 1' do
        mock(writer).restore('silos', 'otter') { calls << [:mark, 'otter'] }
        expect do
          expect { sut.restore }.to raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        end.to output("failed: otter: no room\n").to_stdout
      end
    end

    context 'when the dude has no session id' do
      let(:roster) { { 'otter' => { 'dom' => 'plum' } } }

      it 'restores the roster row, names the dude and exits 1' do
        expect do
          expect { sut.restore }.to raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        end.to output("failed: no session: otter\n").to_stdout
        expect(calls).to eq([[:mark, 'otter']])
      end

      it 'starts, stops and removes no claude' do
        dont_allow(Dude::Dudes::Claude).run
        dont_allow(Dude::Dudes::Claude).start
        expect { sut.restore }.to raise_error(SystemExit)
      end
    end

    context 'when the dom is the only filter' do
      let(:words) { %w[dom plum -rm] }
      let(:retirement) { Object.new }

      before do
        stub(Dude::Dom::Retirement).new('plum', retired) { retirement }
        stub(retirement).restore { calls << [:dom] }
      end

      it 'unmarks the dom before the dudes' do
        expect { sut.restore }.to output("back: otter\n").to_stdout
        expect(calls).to eq(
          [[:dom], [:mark, 'otter'], [:wake, 'o1', '/fixture/plum']]
        )
      end
    end
  end
end
