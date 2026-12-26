require_relative '../../spec_helper'
require 'tmpdir'
require_relative '../../../lib/dude/dudes/aside'
require_relative '../../../lib/dude/dudes/moves/mv_names'
require_relative '../../../lib/dude/helpers/power/switch_command'
require_relative '../../../lib/dude/dudes/sleep/scratch'
require_relative '../../../lib/dude/helpers/selection'
require_relative '../../../lib/dude/dom/assignment'

describe Dude::Dudes::Aside do
  include RR::DSL

  let(:registry) { Object.new }
  let(:agents) { Object.new }
  let(:writer) { Object.new }
  let(:rename) { Object.new }
  let(:sut) { described_class.new('dude', registry) }

  before do
    stub(Dude::Loops::Agents).new { agents }
    stub(agents).rows('--all') { [] }
    stub(registry).removed_rows { {} }
    stub(rename).shared_home? { false }
    stub(Dude::Dudes::Moves::MvNames).removed_home { nil }
  end

  describe '#call' do
    let(:taken) { Object.new }

    before do
      stub(Dude::Dudes::Birth::NameTaken).new('dude1', registry, []) { taken }
      stub(taken).call { false }
      stub(Dude::Dudes::Moves::Rename).new(anything, 'dude1', registry) { rename }
      stub(rename).call
      stub(Dude::Dudes::Roster).new { writer }
    end

    it 'renames the dude to the first free number and marks its old name' do
      mock(rename).call
      mock(writer).mark_was('dude1', 'dude')
      expect(sut.call).to eq('dude1')
    end

    it 'skips a number that is taken' do
      taken1 = Object.new
      stub(Dude::Dudes::Birth::NameTaken).new('dude1', registry, []) { taken1 }
      stub(taken1).call { true }
      stub(Dude::Dudes::Birth::NameTaken).new('dude2', registry, []) { taken }
      stub(Dude::Dudes::Moves::Rename).new(anything, 'dude2', registry) { rename }
      mock(writer).mark_was('dude2', 'dude')
      expect(sut.call).to eq('dude2')
    end

    it 'counts up from the name with its number cut off' do
      numbered = described_class.new('dude1', registry)
      taken1 = Object.new
      stub(Dude::Dudes::Birth::NameTaken).new('dude1', registry, []) { taken1 }
      stub(taken1).call { true }
      stub(Dude::Dudes::Birth::NameTaken).new('dude2', registry, []) { taken }
      stub(Dude::Dudes::Moves::Rename).new(anything, 'dude2', registry) { rename }
      mock(writer).mark_was('dude2', 'dude1')
      expect(numbered.call).to eq('dude2')
    end

    it 'skips a number whose folder is there' do
      Dir.mktmpdir do |dir|
        FileUtils.mkdir_p(File.join(dir, 'dude1'))
        home = File.join(dir, 'dude')
        stub(registry).removed_rows { { 'dude' => { 'home' => home } } }
        stub(Dude::Dudes::Birth::NameTaken).new('dude2', registry, []) { taken }
        stub(Dude::Dudes::Moves::Rename).new(anything, 'dude2', registry) { rename }
        mock(writer).mark_was('dude2', 'dude')
        expect(sut.call).to eq('dude2')
      end
    end
  end

  describe 'the home of a set-aside dude' do
    let(:home) { Dir.mktmpdir }
    let(:taken) { Object.new }

    def read = File.read(File.join(home, 'CLAUDE.md'))

    before do
      stub(Dude::Dudes::Birth::NameTaken).new('dude1', registry, []) { taken }
      stub(taken).call { false }
      stub(Dude::Dudes::Moves::Rename).new(anything, 'dude1', registry) { rename }
      stub(rename).call
      stub(rename).shared_home? { false }
      stub(Dude::Dudes::Roster).new { writer }
      stub(writer).mark_was
      stub(registry).removed_rows { { 'dude' => { 'home' => home } } }
      stub(Dude::Dudes::Moves::MvNames).removed_home { home }
      File.write(File.join(home, 'CLAUDE.md'), "You are dude.\n")
    end

    it 'leaves both files as they were when the rename is refused' do
      local = File.join(home, 'CLAUDE.local.md')
      File.write(local, "# dude\n")
      stub(rename).call { raise SystemExit }
      expect { sut.call }.to raise_error(SystemExit)
      expect(read).to eq("You are dude.\n")
      expect(File.read(local)).to eq("# dude\n")
    end

    it 'keeps the first line when another dude shares the home' do
      stub(rename).shared_home? { true }
      sut.call
      expect(read).to eq("You are dude.\n")
    end

    it 'gives the first line the new name when set aside by mv' do
      sut.call
      expect(read).to eq("You are dude1.\n")
    end

    it 'gives the first line the new name when set aside by dude new' do
      described_class.new('dude', registry).call
      expect(read).to eq("You are dude1.\n")
    end

    it 'keeps a first line that a person changed' do
      File.write(File.join(home, 'CLAUDE.md'), "You are dude, a fan.\n")
      sut.call
      expect(read).to eq("You are dude, a fan.\n")
    end

    it 'gives the first line the new name when the dude has a dom' do
      stub(registry).removed_rows do
        { 'dude' => { 'home' => home, 'dom' => 'fig' } }
      end
      File.write(File.join(home, 'CLAUDE.md'), "You are dude, a solo of fig.\n")
      sut.call
      expect(read).to eq("You are dude1, a solo of fig.\n")
    end

    it 'does nothing and keeps the number when the row has no home' do
      stub(Dude::Dudes::Moves::MvNames).removed_home { nil }
      expect(sut.call).to eq('dude1')
      expect(read).to eq("You are dude.\n")
    end
  end

  describe '.takeover' do
    let(:aside) { Object.new }
    let(:taken_no) { Object.new }

    before do
      stub(registry).removed_rows { { 'dude' => { 'id' => 'd1' } } }
      stub(Dude::Dudes::Birth::NameTaken).new(anything, registry, anything) { taken_no }
      stub(taken_no).call { false }
    end

    it 'sets aside a removed dude that a live session holds' do
      stub(agents).rows('--all') do
        [{ 'name' => 'dude', 'sessionId' => 'x9', 'state' => 'running' }]
      end
      stub(aside).call
      mock(described_class).new('dude', registry) { aside }
      described_class.takeover(registry, %w[dude])
    end

    it 'keeps a removed dude whose only session is its own' do
      stub(agents).rows('--all') do
        [{ 'name' => 'dude', 'sessionId' => 'd1', 'state' => 'running' }]
      end
      dont_allow(described_class).new
      described_class.takeover(registry, %w[dude])
    end

    it 'ignores a stopped session' do
      stub(agents).rows('--all') do
        [{ 'name' => 'dude', 'sessionId' => 'x9', 'state' => 'stopped' }]
      end
      dont_allow(described_class).new
      described_class.takeover(registry, %w[dude])
    end

    it 'leaves a held removed dude alone when the words do not name him' do
      stub(agents).rows('--all') do
        [{ 'name' => 'dude', 'sessionId' => 'x9', 'state' => 'running' }]
      end
      dont_allow(described_class).new
      described_class.takeover(registry, %w[dude.code])
    end
  end

  describe '.taken?' do
    let(:home) { Struct.new(:path).new('/nowhere/dude') }

    before do
      stub(registry).removed_rows do
        { 'dude' => { 'id' => 'd1', 'home' => '/nowhere/dude' } }
      end
    end

    it 'is not taken by his own job while it works' do
      rows = [{ 'name' => 'dude', 'sessionId' => 'd1', 'state' => 'busy' }]
      expect(described_class.taken?('dude', registry, rows, home)).to be(false)
    end

    it 'is not taken by his own job while it is stopped' do
      rows = [{ 'name' => 'dude', 'sessionId' => 'd1', 'state' => 'stopped' }]
      expect(described_class.taken?('dude', registry, rows, home)).to be(false)
    end

    it 'is taken by a live job of another session' do
      rows = [{ 'name' => 'dude', 'sessionId' => 'x9', 'state' => 'idle' }]
      expect(described_class.taken?('dude', registry, rows, home)).to be(true)
    end
  end

  describe 'the live dude named dude is kept' do
    let(:retired) { Object.new }
    let(:parked) { Object.new }
    let(:roster) { Object.new }

    before do
      stub(registry).retired { retired }
      stub(retired).known_rows { { 'dude' => { 'id' => 'd1' } } }
      stub(registry).removed_rows { { 'dude' => { 'id' => 'd1' } } }
      stub(agents).rows('--all') do
        [{ 'name' => 'dude', 'sessionId' => 'x9', 'state' => 'running' }]
      end
      stub(Dude::Dudes::Birth::NameTaken).new(anything, registry, anything) { taken_no }
      stub(Dude::Dudes::Sleep::Parked).new { parked }
      stub(parked).rename
      stub(parked).read { {} }
      stub(Dude::Dudes::Roster).new { roster }
      stub(roster).rename
      stub(roster).mark_was
      stub(Dude::Dudes::Moves::SessionRename).new(anything, anything, anything, anything) { session }
      stub(session).call
    end

    let(:taken_no) { Object.new }
    let(:session) { Object.new }

    it 'gives the name dude1 to the removed session, not to the live one' do
      stub(taken_no).call { false }
      mock(Dude::Dudes::Moves::SessionRename).new('d1', 'dude1', {}, {}) { session }
      described_class.takeover(registry, %w[dude])
    end
  end

  describe 'dude off after the takeover' do
    let(:parked) { @parked ||= Dude::Dudes::Sleep::Parked.new(File.join(Dir.mktmpdir, 'off.json')) }
    let(:live) do
      [
        {
          'name' => 'dude', 'sessionId' => 'x9', 'id' => 'j9',
          'cwd' => '/fixture/dude', 'state' => 'running'
        }
      ]
    end
    let(:stops) { [] }
    let(:finder) { Object.new }
    let(:scratch) { Object.new }
    let(:rename) { Object.new }
    let(:roster) { Object.new }
    let(:seat) { Object.new }
    let(:taken_no) { Object.new }

    before do
      parked
      stub(registry).removed { ['dude'] }
      stub(registry).removed_rows { { 'dude' => { 'id' => 'd1' } } }
      stub(registry).roster { {} }
      stub(registry).retired { Object.new }
      stub(agents).rows { live }
      stub(agents).rows('--all') { live }
      stub(Dude::Dudes::Birth::NameTaken).new(anything, registry, anything) { taken_no }
      stub(taken_no).call { false }
      stub(Dude::Dudes::Moves::Rename).new(anything, 'dude1', registry) { rename }
      stub(rename).call
      stub(Dude::Dudes::Roster).new { roster }
      stub(roster).mark_was
      stub(Dude::Dudes::Sleep::Seat).new { seat }
      stub(seat).call
      stub(Dude::Dudes::Sleep::Parked).new { parked }
      stub(Dude::Job::Find).new(anything, anything) { finder }
      stub(finder).call { nil }
      stub(Dude::Dudes::Sleep::Scratch).new(anything) { scratch }
      stub(scratch).park
      stub(Dude::Dudes::Claude).run { |*args| stops << args }
      stub(Dude::Helpers::Selection).new(anything, registry) { selection }
      stub(selection).all_names { ['dude'] }
      stub(Dude::Dom::Store).new(registry) { store }
      stub(store).load { nil }
      stub(Dude::Dom::Assignment).new(nil) { assignment }
      stub(assignment).dom_of { nil }
    end

    let(:selection) { Object.new }
    let(:assignment) { Object.new }
    let(:store) { Object.new }

    it 'parks the live dude with its own session and stops that one' do
      sut = Dude::Helpers::Power::SwitchCommand.new(%w[dude off], registry)
      expect { sut.off }.to output("off: dude\n").to_stdout
      expect(parked.read.dig('dude', 'id')).to eq('x9')
      expect(stops).to eq([['stop', 'j9'], ['rm', 'j9']])
      expect(parked.read.values.map { |row| row['id'] }).not_to include('d1')
    end
  end

  describe '.hidden?' do
    let(:own) { { 'name' => 'dude', 'sessionId' => 'own' } }
    let(:other) { { 'name' => 'dude', 'sessionId' => 'x9' } }

    before do
      stub(registry).removed { ['dude'] }
      stub(registry).removed_rows { { 'dude' => { 'id' => 'own' } } }
    end

    it 'hides the row of the removed session' do
      expect(described_class.hidden?(registry, [own], own)).to be(true)
    end

    it 'shows the row of another session with the same name' do
      expect(described_class.hidden?(registry, [other], other)).to be(false)
    end

    it 'hides the removed row even when another session holds the name' do
      expect(described_class.hidden?(registry, [own, other], own)).to be(true)
    end

    context 'when the removed row has no id' do
      let(:bare) { { 'name' => 'dude' } }
      let(:running) do
        { 'name' => 'dude', 'sessionId' => 'x9', 'state' => 'running' }
      end

      before do
        stub(registry).removed_rows { { 'dude' => {} } }
      end

      it 'hides a row with no session id' do
        expect(described_class.hidden?(registry, [bare], bare)).to be(true)
      end

      it 'shows a running row with a session id while the name is held' do
        expect(described_class.hidden?(registry, [running], running))
          .to be(false)
      end
    end
  end

  describe 'the takeover on the real registry' do
    let(:dir) { Dir.mktmpdir }
    let(:path) { File.join(dir, 'roster.json') }
    let(:real) { Dude::Transcript::DudeRegistry.new(path).tap(&:load) }
    let(:parked) { Dude::Dudes::Sleep::Parked.new(File.join(dir, 'off.json')) }
    let(:session) { Object.new }
    let(:live) { Object.new }

    before do
      @saved = Dude::Transcript::DudeRegistry.instance_variable_get(:@path)
      Dude::Transcript::DudeRegistry.path = path
      Dude::Dudes::Roster.new(path).remove('silos', 'dude', 'd1')
      parked
      stub(Dude::Dudes::Sleep::Parked).new { parked }
      stub(Dude::Loops::Agents).new { live }
      stub(live).rows('--all') do
        [{ 'name' => 'dude', 'sessionId' => 'x9', 'state' => 'running' }]
      end
      stub(Dude::Dudes::Moves::SessionRename).new(anything, anything, anything, anything) { session }
      stub(session).call
    end

    after { Dude::Transcript::DudeRegistry.instance_variable_set(:@path, @saved) }

    it 'marks dude1 as removed with the id of the removed dude' do
      described_class.takeover(real, %w[dude])
      fresh = Dude::Transcript::DudeRegistry.new(path).tap(&:load)
      expect(fresh.removed).to eq(['dude1'])
      expect(fresh.removed_rows.dig('dude1', 'id')).to eq('d1')
      expect(fresh.removed_rows).not_to have_key('dude')
    end

    it 'lets off pick the live dude named dude after the takeover' do
      rows = [
        { 'name' => 'dude', 'sessionId' => 'd1', 'state' => 'running' },
        { 'name' => 'dude', 'sessionId' => 'x9', 'state' => 'running' }
      ]
      selection = Object.new
      store = Object.new
      assignment = Object.new
      stub(live).rows('--all') { rows }
      stub(Dude::Dudes::Moves::SessionRename).new('d1', 'dude1', anything, anything) { session }
      stub(session).call { rows.first['name'] = 'dude1' }
      described_class.takeover(real, %w[dude])
      stub(Dude::Helpers::Selection).new(anything, real) { selection }
      stub(selection).all_names { ['dude'] }
      stub(Dude::Dom::Store).new(anything) { store }
      stub(store).load { [] }
      stub(Dude::Dom::Assignment).new(anything) { assignment }
      stub(assignment).dom_of { nil }
      targets = Dude::Helpers::Targets.new(%w[dude], real, takeover: false).call
      expect(targets.map(&:id)).to eq(['x9'])
    end
  end

  describe '.plan' do
    let(:parked) { Object.new }

    before do
      stub(Dude::Dudes::Sleep::Parked).new { parked }
      stub(parked).read { {} }
      stub(registry).roster { {} }
      stub(registry).removed { ['dude'] }
      stub(registry).removed_rows { { 'dude' => { 'id' => 'd1' } } }
      stub(agents).rows('--all') do
        [{ 'name' => 'dude', 'sessionId' => 'x9', 'state' => 'running' }]
      end
    end

    it 'plans one row with the first free number' do
      expect(described_class.plan(registry, %w[dude]))
        .to eq([['dude', 'dude1']])
    end

    it 'plans no row when only its own session holds the name' do
      stub(agents).rows('--all') do
        [{ 'name' => 'dude', 'sessionId' => 'd1', 'state' => 'running' }]
      end
      expect(described_class.plan(registry, %w[dude])).to eq([])
    end

    it 'skips a number that a live dude holds' do
      stub(agents).rows('--all') do
        [
          { 'name' => 'dude', 'sessionId' => 'x9', 'state' => 'running' },
          { 'name' => 'dude1', 'sessionId' => 'x8', 'state' => 'running' }
        ]
      end
      expect(described_class.plan(registry, %w[dude]))
        .to eq([['dude', 'dude2']])
    end

    it 'gives the second row the new name of the first' do
      stub(registry).removed { %w[dude dude1] }
      stub(registry).removed_rows do
        { 'dude' => { 'id' => 'd1' }, 'dude1' => { 'id' => 'd2' } }
      end
      stub(agents).rows('--all') do
        [
          { 'name' => 'dude', 'sessionId' => 'x9', 'state' => 'running' },
          { 'name' => 'dude1', 'sessionId' => 'x8', 'state' => 'running' }
        ]
      end
      expect(described_class.plan(registry, %w[dude dude1]))
        .to eq([['dude', 'dude2'], ['dude1', 'dude3']])
    end
  end

  describe '.plan on the real files' do
    let(:dir) { Dir.mktmpdir }
    let(:path) { File.join(dir, 'roster.json') }
    let(:real) { Dude::Transcript::DudeRegistry.new(path).tap(&:load) }
    let(:parked) { Dude::Dudes::Sleep::Parked.new(File.join(dir, 'off.json')) }
    let(:live) { Object.new }
    let(:session) { Object.new }

    before do
      @saved = Dude::Transcript::DudeRegistry.instance_variable_get(:@path)
      Dude::Transcript::DudeRegistry.path = path
      Dude::Dudes::Roster.new(path).remove('silos', 'dude', 'd1')
      parked
      stub(Dude::Dudes::Sleep::Parked).new { parked }
      stub(Dude::Loops::Agents).new { live }
      stub(live).rows('--all') do
        [{ 'name' => 'dude', 'sessionId' => 'x9', 'state' => 'running' }]
      end
      stub(Dude::Dudes::Moves::SessionRename).new(anything, anything, anything, anything) { session }
      stub(session).call
    end

    after { Dude::Transcript::DudeRegistry.instance_variable_set(:@path, @saved) }

    def snapshot
      Dir.glob(File.join(dir, '**', '*')).sort.map do |file|
        [file, File.file?(file) && File.read(file)]
      end
    end

    it 'plans the name and writes nothing' do
      before = snapshot
      expect(described_class.plan(real, %w[dude])).to eq([['dude', 'dude1']])
      expect(snapshot).to eq(before)
    end

    it 'takes over the planned name' do
      planned = described_class.plan(real, %w[dude])
      described_class.takeover(real, %w[dude])
      fresh = Dude::Transcript::DudeRegistry.new(path).tap(&:load)
      expect(fresh.removed).to eq(planned.map(&:last))
    end
  end

  describe '.names' do
    it 'gives the removed names and the names they were before' do
      stub(registry).removed { ['dude1'] }
      stub(registry).removed_rows do
        { 'dude1' => { 'was' => 'dude' }, 'x' => {} }
      end
      expect(described_class.names(registry)).to eq(%w[dude1 dude])
    end
  end
end
