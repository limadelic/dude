require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/moves/rename'
require_relative '../../../../lib/dude/helpers/move_target'

describe Dude::Dudes::Moves::Rename do
  include RR::DSL

  let(:sut) { described_class.new(dudes, new_name, registry) }
  let(:dudes) { [Dude::Helpers::MoveTarget.new('otter', 'o1', 'fig')] }
  let(:new_name) { 'wren' }
  let(:home) { '/fixture/fig/.claude/silos/otter' }
  let(:target) { '/fixture/fig/.claude/silos/wren' }
  let(:folders) { [home] }
  let(:registry) { Object.new }
  let(:retired) { Object.new }
  let(:rows) do
    {
      'otter' => { 'id' => 'o1', 'dom' => 'fig', 'home' => home },
      'otter ⑂ dew' => {
        'id' => 'd1', 'dom' => 'fig', 'parent' => 'otter', 'fork' => 'dew'
      },
      'otter ⑂ heron' => {
        'id' => 'h1', 'dom' => 'fig', 'parent' => 'otter', 'fork' => 'heron',
        'removed' => true
      }
    }
  end
  let(:roster) { rows.reject { |_, row| row['removed'] } }
  let(:removed) { rows.select { |_, row| row['removed'] }.keys }
  let(:live) { [{ 'name' => 'otter ⑂ crow', 'sessionId' => 'c1' }] }
  let(:names) do
    {
      'otter' => 'wren', 'otter ⑂ dew' => 'wren ⑂ dew',
      'otter ⑂ heron' => 'wren ⑂ heron', 'otter ⑂ crow' => 'wren ⑂ crow'
    }
  end
  let(:homes) { { home => target } }
  let(:agents) { { 'otter' => 'wren' } }
  let(:folder) { Object.new }
  let(:shared) { false }
  let(:writer) { Object.new }
  let(:parked) { Object.new }
  let(:agents_source) { Object.new }
  let(:session) { Object.new }
  let(:calls) { [] }

  before do
    stub(registry).roster { roster }
    stub(registry).removed { removed }
    stub(registry).retired { retired }
    stub(retired).known_rows { rows }
    stub(Dude::Loops::Agents).new { agents_source }
    stub(agents_source).rows('--all') { live }
    stub(File).exist? { |path| folders.include?(path) }
    stub(Dude::Dudes::Moves::HomeRename).new(home, names, shared) { folder }
    stub(folder).homes { homes }
    stub(folder).agents { agents }
    stub(folder).call { calls << :folder }
    stub(Dude::Dudes::Roster).new { writer }
    stub(writer).rename(names, homes) { calls << :roster }
    stub(Dude::Dudes::Sleep::Parked).new { parked }
    stub(parked).rename(names, homes, agents) { calls << :parked }
    stub(parked).read { {} }
    stub(session).call
    session_for('o1', 'wren')
    session_for('d1', 'wren ⑂ dew')
    session_for('h1', 'wren ⑂ heron')
    session_for('c1', 'wren ⑂ crow')
  end

  def session_for(id, name)
    stub(Dude::Dudes::Moves::SessionRename).new(id, name, homes, agents) do
      calls << [:session, id, name]
      session
    end
  end

  shared_examples 'a rename without a folder step' do
    it 'renames the sessions and the roster and moves no folder' do
      dont_allow(Dude::Dudes::Moves::HomeRename).new
      sut.call
      expect(calls).to eq(
        [
          :parked,
          [:session, 'o1', 'wren'], [:session, 'd1', 'wren ⑂ dew'],
          [:session, 'h1', 'wren ⑂ heron'], [:session, 'c1', 'wren ⑂ crow'],
          :roster
        ]
      )
    end
  end

  shared_examples 'a name that is taken' do
    it 'prints the taken name and exits 1' do
      expect do
        expect { sut.call }.to raise_error(SystemExit) do |error|
          expect(error.status).to eq(1)
        end
      end.to output("failed: #{taken} is there already\n").to_stdout
    end

    it 'changes nothing' do
      expect { sut.call }.to raise_error(SystemExit)
      expect(calls).to eq([])
    end

    it 'says no dude is in a new name' do
      expect do
        expect { sut.call }.to raise_error(SystemExit)
      end.not_to output(/ now\n/).to_stdout
    end
  end

  describe '#call' do
    it 'renames the parked rows first, then the rest' do
      sut.call
      expect(calls).to eq(
        [
          :parked,
          [:session, 'o1', 'wren'], [:session, 'd1', 'wren ⑂ dew'],
          [:session, 'h1', 'wren ⑂ heron'], [:session, 'c1', 'wren ⑂ crow'],
          :roster, :folder
        ]
      )
    end

    it 'renames the parked rows of the dudes and forks with homes and agents' do
      mock(parked).rename(names, homes, agents) { calls << :parked }
      sut.call
    end

    it 'says the dude is in its new name' do
      expect { sut.call }.to output(
        "otter is wren now\n" \
        "otter ⑂ crow is wren ⑂ crow now\n" \
        "otter ⑂ dew is wren ⑂ dew now\n" \
        "otter ⑂ heron is wren ⑂ heron now\n"
      ).to_stdout
    end

    context 'when the set is a fork alone' do
      let(:dudes) do
        [Dude::Helpers::MoveTarget.new('otter ⑂ dew', 'd1', 'fig')]
      end
      let(:new_name) { 'otter ⑂ fog' }
      let(:names) { { 'otter ⑂ dew' => 'otter ⑂ fog' } }
      let(:homes) { {} }
      let(:agents) { {} }
      let(:shared) { true }

      before { session_for('d1', 'otter ⑂ fog') }

      it 'renames only that fork, with the home of its parent' do
        sut.call
        expect(calls).to eq(
          [:parked, [:session, 'd1', 'otter ⑂ fog'], :roster, :folder]
        )
      end
    end

    context 'when a clone of an idol is renamed and the idol keeps the home' do
      let(:idol) { '/fixture/fig/.claude/silos/plum' }
      let(:rows) do
        {
          'plum' => { 'id' => 'p1', 'dom' => 'fig', 'home' => idol },
          'plum.rolo' => { 'id' => 'r1', 'dom' => 'fig', 'home' => idol }
        }
      end
      let(:dudes) { [Dude::Helpers::MoveTarget.new('plum.rolo', 'r1', 'fig')] }
      let(:new_name) { 'plum.zed' }
      let(:names) { { 'plum.rolo' => 'plum.zed' } }
      let(:home) { idol }
      let(:folders) { [idol] }
      let(:homes) { {} }
      let(:agents) { {} }
      let(:shared) { true }

      before { session_for('r1', 'plum.zed') }

      it 'renames the clone and leaves the folder of the idol' do
        sut.call
        expect(calls).to eq(
          [:parked, [:session, 'r1', 'plum.zed'], :roster, :folder]
        )
      end
    end

    context 'when a fork has a name without the mark' do
      let(:rows) do
        super().merge(
          'plum' => {
            'id' => 'p1', 'dom' => 'fig', 'parent' => 'otter', 'fork' => 'plum'
          }
        )
      end
      let(:names) { super().merge('plum' => 'plum') }

      before { session_for('p1', 'plum') }

      it 'keeps its name and renames its session, then the roster' do
        sut.call
        expect(calls).to eq(
          [
            :parked,
            [:session, 'o1', 'wren'], [:session, 'd1', 'wren ⑂ dew'],
            [:session, 'h1', 'wren ⑂ heron'], [:session, 'p1', 'plum'],
            [:session, 'c1', 'wren ⑂ crow'], :roster, :folder
          ]
        )
      end
    end

    context 'when the new name is the name of the dude' do
      let(:new_name) { 'otter' }
      let(:names) do
        {
          'otter' => 'otter', 'otter ⑂ dew' => 'otter ⑂ dew',
          'otter ⑂ heron' => 'otter ⑂ heron', 'otter ⑂ crow' => 'otter ⑂ crow'
        }
      end
      let(:taken) { 'otter' }

      it_behaves_like 'a name that is taken'
    end

    context 'when the dude has no home' do
      let(:rows) do
        super().merge('otter' => { 'id' => 'o1', 'dom' => 'fig' })
      end
      let(:homes) { {} }
      let(:agents) { {} }

      it_behaves_like 'a rename without a folder step'
    end

    context 'when the home folder is not on disk' do
      let(:folders) { [] }
      let(:homes) { {} }
      let(:agents) { {} }

      it_behaves_like 'a rename without a folder step'
    end

    context 'when the set has two dudes' do
      let(:dudes) do
        [
          Dude::Helpers::MoveTarget.new('otter', 'o1', 'fig'),
          Dude::Helpers::MoveTarget.new('dew', 'd1', 'fig')
        ]
      end
      it 'prints one name for 2 dudes and exits 1' do
        expect do
          expect { sut.call }.to raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        end.to output("failed: one name for 2 dudes\n").to_stdout
      end

      it 'changes nothing' do
        expect { sut.call }.to raise_error(SystemExit)
        expect(calls).to eq([])
      end
    end

    context 'when the roster has the new name' do
      let(:rows) do
        super().merge('wren' => { 'id' => 'w1', 'dom' => 'fig' })
      end
      let(:taken) { 'wren' }

      it_behaves_like 'a name that is taken'
    end

    context 'when a removed dude has the new name' do
      let(:rows) do
        super().merge(
          'wren' => { 'id' => 'w1', 'dom' => 'fig', 'removed' => true }
        )
      end
      let(:taken) { 'wren' }

      it_behaves_like 'a name that is taken'
    end

    context 'when a live session has the new name' do
      let(:live) { [{ 'name' => 'wren', 'sessionId' => 'w1' }] }
      let(:taken) { 'wren' }

      it_behaves_like 'a name that is taken'
    end

    context 'when a fork of the new name is in the roster' do
      let(:rows) do
        super().merge('wren ⑂ dew' => { 'id' => 'x1', 'dom' => 'fig' })
      end
      let(:taken) { 'wren ⑂ dew' }

      it_behaves_like 'a name that is taken'
    end

    context 'when the target folder is on disk' do
      let(:folders) { [home, target] }
      let(:taken) { 'wren' }

      it_behaves_like 'a name that is taken'
    end

    context 'when the home moves to a folder that is on disk' do
      let(:dudes) { [Dude::Helpers::MoveTarget.new('fig.otter', 'o1', 'fig')] }
      let(:new_name) { 'fig.wren' }
      let(:rows) do
        { 'fig.otter' => { 'id' => 'o1', 'dom' => 'fig', 'home' => home } }
      end
      let(:names) { { 'fig.otter' => 'fig.wren' } }
      let(:folders) { [home, target] }
      let(:taken) { 'fig.wren' }

      it_behaves_like 'a name that is taken'
    end

    context 'when the home does not move and a folder is next to it' do
      let(:folders) { [home, target] }
      let(:homes) { {} }
      let(:agents) { {} }

      it 'renames the sessions, then the roster, then the folder' do
        expect { sut.call }.not_to raise_error
        expect(calls).to eq(
          [
            :parked,
            [:session, 'o1', 'wren'], [:session, 'd1', 'wren ⑂ dew'],
            [:session, 'h1', 'wren ⑂ heron'], [:session, 'c1', 'wren ⑂ crow'],
            :roster, :folder
          ]
        )
      end
    end

    it 'reads the homes and the agents before the first write' do
      stub(folder).homes do
        calls << :homes
        homes
      end
      stub(folder).agents do
        calls << :agents
        agents
      end
      sut.call
      expect(calls).to eq(
        [
          :homes, :agents, :homes, :agents, :parked, :homes, :agents,
          [:session, 'o1', 'wren'], [:session, 'd1', 'wren ⑂ dew'],
          [:session, 'h1', 'wren ⑂ heron'], [:session, 'c1', 'wren ⑂ crow'],
          :roster, :folder
        ]
      )
    end

    context 'when a sibling dude starts with the same name' do
      let(:rows) do
        super().merge('otter2' => { 'id' => 'o2', 'dom' => 'fig' })
      end
      let(:live) do
        super() + [{ 'name' => 'otter2', 'sessionId' => 'o2' }]
      end

      it 'renames no sibling, only the dude and its forks' do
        sut.call
        expect(calls).to eq(
          [
            :parked,
            [:session, 'o1', 'wren'], [:session, 'd1', 'wren ⑂ dew'],
            [:session, 'h1', 'wren ⑂ heron'], [:session, 'c1', 'wren ⑂ crow'],
            :roster, :folder
          ]
        )
      end
    end

    context 'when two live forks have no roster row' do
      let(:live) do
        super() + [{ 'name' => 'otter ⑂ fog', 'sessionId' => 'f1' }]
      end
      let(:names) { super().merge('otter ⑂ fog' => 'wren ⑂ fog') }

      before { session_for('f1', 'wren ⑂ fog') }

      it 'renames each fork with its own session id' do
        sut.call
        expect(calls).to eq(
          [
            :parked,
            [:session, 'o1', 'wren'], [:session, 'd1', 'wren ⑂ dew'],
            [:session, 'h1', 'wren ⑂ heron'], [:session, 'c1', 'wren ⑂ crow'],
            [:session, 'f1', 'wren ⑂ fog'], :roster, :folder
          ]
        )
      end
    end
  end
end
