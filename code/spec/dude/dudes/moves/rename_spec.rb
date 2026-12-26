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
  let(:sessions) do
    {
      'o1' => 'wren', 'd1' => 'wren ⑂ dew',
      'h1' => 'wren ⑂ heron', 'c1' => 'wren ⑂ crow'
    }
  end
  let(:homes) { { home => target } }
  let(:agents) { { 'otter' => 'wren' } }
  let(:folder) { Object.new }
  let(:shared) { false }
  let(:writer) { Object.new }
  let(:parked) { Object.new }
  let(:live_source) { Object.new }
  let(:session) { Object.new }
  let(:quit) { an_object_having_attributes(class: SystemExit, status: 1) }

  before do
    stub(registry).roster { roster }
    stub(registry).removed { removed }
    stub(registry).retired { retired }
    stub(retired).known_rows { rows }
    stub(Dude::Loops::Agents).new { live_source }
    stub(live_source).rows('--all') { live }
    stub(File).exist? { |path| folders.include?(path) }
    stub(Dude::Dudes::Moves::HomeRename).new(home, names, shared) { folder }
    stub(folder).homes { homes }
    stub(folder).agents { agents }
    stub(Dude::Dudes::Roster).new { writer }
    stub(Dude::Dudes::Sleep::Parked).new { parked }
    stub(parked).read { {} }
    stub(session).call
  end

  def steps
    mock(parked).rename(names, homes, agents).ordered
    sessions.each do |id, name|
      mock(Dude::Dudes::Moves::SessionRename)
        .new(id, name, homes, agents) { session }.ordered
    end
  end

  def renames
    steps
    mock(writer).rename(names, homes).ordered
    mock(folder).call.ordered
  end

  def bare_renames
    dont_allow(Dude::Dudes::Moves::HomeRename).new
    steps
    mock(writer).rename(names, homes).ordered
  end

  def no_writes
    dont_allow(parked).rename
    dont_allow(writer).rename
    dont_allow(folder).call
    dont_allow(Dude::Dudes::Moves::SessionRename).new
  end

  shared_examples 'a name that is taken' do
    let(:failure) { "failed: #{taken} is there already\n" }

    before { no_writes }

    it('prints the taken name and exits 1') do
      expect { sut.call }.to raise_error(quit).and output(failure).to_stdout
    end

    it('changes nothing') { expect { sut.call }.to raise_error(quit) }
  end

  describe '#call' do
    let(:said) do
      "otter is wren now\n" \
      "otter ⑂ crow is wren ⑂ crow now\n" \
      "otter ⑂ dew is wren ⑂ dew now\n" \
      "otter ⑂ heron is wren ⑂ heron now\n"
    end

    context 'when the rename is free' do
      before { renames }

      it('renames parked, sessions, roster, folder') { sut.call }

      it('says each new name') { expect { sut.call }.to output(said).to_stdout }
    end

    context 'when the set is a fork alone' do
      let(:dudes) do
        [Dude::Helpers::MoveTarget.new('otter ⑂ dew', 'd1', 'fig')]
      end
      let(:new_name) { 'otter ⑂ fog' }
      let(:names) { { 'otter ⑂ dew' => 'otter ⑂ fog' } }
      let(:sessions) { { 'd1' => 'otter ⑂ fog' } }
      let(:homes) { {} }
      let(:agents) { {} }
      let(:shared) { true }

      before { renames }

      it('renames only that fork, with the home of its parent') { sut.call }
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
      let(:sessions) { { 'r1' => 'plum.zed' } }
      let(:home) { idol }
      let(:folders) { [idol] }
      let(:homes) { {} }
      let(:agents) { {} }
      let(:shared) { true }

      before { renames }

      it('renames the clone and leaves the folder of the idol') { sut.call }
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
      let(:sessions) do
        {
          'o1' => 'wren', 'd1' => 'wren ⑂ dew', 'h1' => 'wren ⑂ heron',
          'p1' => 'plum', 'c1' => 'wren ⑂ crow'
        }
      end

      before { renames }

      it('keeps the name of the fork and renames its session') { sut.call }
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

      before { bare_renames }

      it('renames the sessions and the roster, no folder') { sut.call }
    end

    context 'when the home folder is not on disk' do
      let(:folders) { [] }
      let(:homes) { {} }
      let(:agents) { {} }

      before { bare_renames }

      it('renames the sessions and the roster, no folder') { sut.call }
    end

    context 'when the set has two dudes' do
      let(:dudes) do
        [
          Dude::Helpers::MoveTarget.new('otter', 'o1', 'fig'),
          Dude::Helpers::MoveTarget.new('dew', 'd1', 'fig')
        ]
      end

      let(:failure) { "failed: one name for 2 dudes\n" }

      before { no_writes }

      it('prints one name for 2 dudes and exits 1') do
        expect { sut.call }.to raise_error(quit).and output(failure).to_stdout
      end

      it('changes nothing') { expect { sut.call }.to raise_error(quit) }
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

      before { renames }

      it('renames the sessions, then the roster, then the folder') { sut.call }
    end

    context 'when the homes and agents are read before the first write' do
      before do
        mock(folder).homes.ordered { homes }
        mock(folder).agents.ordered { agents }
        mock(parked).rename(names, homes, agents).ordered do
          stub(folder).homes { homes }
          stub(folder).agents { agents }
        end
        sessions.each do |id, name|
          mock(Dude::Dudes::Moves::SessionRename)
            .new(id, name, homes, agents) { session }.ordered
        end
        mock(writer).rename(names, homes).ordered
        mock(folder).call.ordered
      end

      it('reads them first, then renames') { sut.call }
    end

    context 'when a sibling dude starts with the same name' do
      let(:rows) do
        super().merge('otter2' => { 'id' => 'o2', 'dom' => 'fig' })
      end
      let(:live) do
        super() + [{ 'name' => 'otter2', 'sessionId' => 'o2' }]
      end

      before { renames }

      it('renames no sibling, only the dude and its forks') { sut.call }
    end

    context 'when two live forks have no roster row' do
      let(:live) do
        super() + [{ 'name' => 'otter ⑂ fog', 'sessionId' => 'f1' }]
      end
      let(:names) { super().merge('otter ⑂ fog' => 'wren ⑂ fog') }
      let(:sessions) { super().merge('f1' => 'wren ⑂ fog') }

      before { renames }

      it('renames each fork with its own session id') { sut.call }
    end
  end
end
