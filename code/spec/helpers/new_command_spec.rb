require_relative '../spec_helper'
require_relative '../../lib/dude/helpers/new_command'

require 'tmpdir'

shared_context 'a fork starts' do
  let(:fork_start) { Object.new }
  let(:wait) { Object.new }
  let(:local_path) { nil }

  before do
    stub(Dude::Dudes::StartFolder).of(anything, anything, registry) { '/fixture/fig' }
    stub(Dude::Local::Resolver).path_of(anything, known: true) { local_path }
    stub(Dude::Dudes::ForkStart).new(anything, '/fixture/fig', anything, anything) { fork_start }
    stub(fork_start).call { 'k9' }
    stub(Dude::Dudes::TranscriptWait).new('k9') { wait }
    stub(wait).call { true }
  end
end

describe Dude::Helpers::NewCommand do
  include RR::DSL

  let(:sut) { described_class.new(words, registry) }
  let(:words) { %w[new solo robin dom fig] }
  let(:registry) { Object.new }
  let(:store) { Object.new }
  let(:creation) { Object.new }
  let(:fig) { { 'name' => 'fig', 'path' => '/fixture/dom/fig' } }
  let(:usage) { "Usage: dude FILTERS [COMMAND]\n" }
  let(:agents) { Object.new }
  let(:live) { [] }
  let(:parked) { Object.new }
  let(:off) { {} }
  let(:removed) { [] }
  let(:transcript) { Object.new }
  let(:sort) { Object.new }

  before do
    stub(Dude::Dom::Sort).new(anything) { sort }
    stub(sort).call
    stub(Dude::Dudes::Paint).job_of(anything) { nil }
    stub(Dude::Dudes::TranscriptFile).new(anything) { transcript }
    stub(transcript).exist? { true }
    stub(Dude::Dom::Store).new(registry) { store }
    stub(store).open!('fig')
    stub(store).load { [fig] }
    stub(Dude::Dudes::Creation).new('robin', fig, registry, nil) { creation }
    stub(creation).call
    stub(Dude::Loops::Agents).new { agents }
    stub(agents).rows('--all') { live }
    stub(Dude::Dudes::Parked).new { parked }
    stub(parked).read { off }
    stub(registry).removed { removed }
  end

  shared_examples 'the usage' do
    it 'prints the usage to stderr and exits 1' do
      expect do
        expect { sut.call }.to raise_error(SystemExit) do |error|
          expect(error.status).to eq(1)
        end
      end.to output(usage).to_stderr
    end
  end

  context 'when the solo is named in a dom' do
    it 'makes the solo of the dom' do
      mock(creation).call
      sut.call
    end
  end

  context 'when the dom is in front' do
    let(:words) { %w[dom fig new solo robin] }

    it 'makes the solo of the dom' do
      mock(creation).call
      sut.call
    end
  end

  context 'when the name is in the dom of the caller' do
    let(:words) { %w[new robin] }
    let(:caller_local) { Object.new }

    before do
      stub(Dude::Helpers::CallerLocal).new(registry) { caller_local }
      stub(caller_local).dom { 'fig' }
    end

    it 'makes the solo of the caller dom' do
      mock(creation).call
      sut.call
    end
  end

  context 'when the name is in front of the dom' do
    let(:words) { %w[new robin dom fig] }

    it 'makes the solo of the dom after the name' do
      mock(creation).call
      sut.call
    end
  end

  context 'when the name has a color and the caller has the dom' do
    let(:words) { %w[new robin color orange] }
    let(:caller_local) { Object.new }

    before do
      stub(Dude::Helpers::CallerLocal).new(registry) { caller_local }
      stub(caller_local).dom { 'fig' }
      stub(Dude::Dudes::Creation).new('robin', fig, registry, 'orange') { creation }
    end

    it 'makes the solo of the caller dom with the color' do
      mock(creation).call
      sut.call
    end
  end

  context 'when the default name has a color' do
    let(:words) { %w[new color blue] }
    let(:caller_local) { Object.new }

    before do
      stub(Dude::Helpers::CallerLocal).new(registry) { caller_local }
      stub(caller_local).dom { 'fig' }
      stub(Dude::Dudes::Creation).new(nil, fig, registry, 'blue') { creation }
    end

    it 'makes the default dude of the caller dom with the color' do
      mock(creation).call
      sut.call
    end
  end

  context 'when the caller has no dom' do
    let(:words) { %w[new robin] }
    let(:caller_local) { Object.new }
    let(:free) { Object.new }

    before do
      stub(Dude::Helpers::CallerLocal).new(registry) { caller_local }
      stub(caller_local).dom { nil }
      stub(Dude::Dudes::Creation).new('robin', nil, registry, nil) { free }
      stub(free).call
      dont_allow(store).open!
    end

    it 'makes the solo with no dom' do
      mock(free).call
      sut.call
    end
  end

  context 'when the caller is a fork with no dom' do
    let(:words) { %w[new robin] }
    let(:session) { Object.new }
    let(:roster) do
      {
        'wren' => { 'dom' => 'fig', 'type' => 'solo' },
        'wren ⑂ tern' => { 'id' => 't1', 'parent' => 'wren', 'fork' => 'tern' }
      }
    end

    before do
      stub(registry).roster { roster }
      stub(registry).parentage { Dude::Dudes::Parentage.new(roster) }
      stub(Dude::Local::Session).current { session }
      stub(session).name { 'wren ⑂ tern' }
    end

    it 'makes the solo of the dom of the parent' do
      mock(creation).call
      sut.call
    end
  end

  context 'when a dom is made with its emoji' do
    let(:words) { %w[new dom zulu 🦓] }
    let(:zulu) { Object.new }

    before do
      stub(Dude::Dom::Creation).new('zulu', '🦓', registry) { zulu }
      stub(zulu).call
    end

    it 'makes the dom' do
      mock(zulu).call
      sut.call
    end

    it 'makes no solo' do
      dont_allow(Dude::Dudes::Creation).new
      sut.call
    end
  end

  context 'when a fork of a dom is made' do
    let(:words) { %w[new dom fig ⑂ feat] }
    let(:fork) { Object.new }

    before do
      stub(Dude::Dom::ForkCreation).new('fig ⑂ feat', registry) { fork }
      stub(fork).call
    end

    it 'makes the fork of the dom' do
      mock(fork).call
      sut.call
    end

    it 'makes no plain dom' do
      dont_allow(Dude::Dom::Creation).new
      sut.call
    end
  end

  context 'when the fork name is one quoted word' do
    let(:words) { ['new', 'dom', 'fig ⑂ feat'] }
    let(:fork) { Object.new }

    before do
      stub(Dude::Dom::ForkCreation).new('fig ⑂ feat', registry) { fork }
      stub(fork).call
    end

    it 'makes the fork of the dom' do
      mock(fork).call
      sut.call
    end
  end

  context 'when the fork has an unknown dom' do
    let(:words) { %w[new dom gecko ⑂ feat] }

    before do
      stub(store).open!('gecko') { abort 'unknown dom: gecko' }
      dont_allow(Dude::Dom::ForkCreation).new
    end

    it 'aborts with the unknown dom' do
      expect do
        expect { sut.call }.to raise_error(SystemExit) do |error|
          expect(error.status).to eq(1)
        end
      end.to output("unknown dom: gecko\n").to_stderr
    end
  end

  context 'when the name has a fork mark' do
    let(:words) { %w[new solo robin ⑂ feat dom fig] }

    before do
      stub(Dude::Dudes::Creation).new('robin ⑂ feat', fig, registry, nil) do
        creation
      end
    end

    it 'makes the solo with the three word name' do
      mock(creation).call
      sut.call
    end
  end

  context 'when the dom is unknown' do
    let(:words) { %w[new solo robin dom gecko] }

    before do
      stub(store).open!('gecko') { abort 'unknown dom: gecko' }
      dont_allow(Dude::Dudes::Creation).new
    end

    it 'aborts with the unknown dom' do
      expect do
        expect { sut.call }.to raise_error(SystemExit) do |error|
          expect(error.status).to eq(1)
        end
      end.to output("unknown dom: gecko\n").to_stderr
    end
  end

  context 'when the dom is one of several' do
    let(:oak) { { 'name' => 'oak', 'path' => '/fixture/dom/oak' } }
    let(:elm) { { 'name' => 'elm', 'path' => '/fixture/dom/elm' } }

    before do
      stub(store).load { [oak, fig, elm] }
    end

    it 'makes the solo in the dom named fig' do
      mock(Dude::Dudes::Creation).new('robin', fig, registry, nil) { creation }
      mock(creation).call
      sut.call
    end
  end

  context 'when the solo has a color' do
    let(:words) { %w[new solo robin dom fig color orange] }

    before do
      stub(Dude::Dudes::Creation).new('robin', fig, registry, 'orange') { creation }
    end

    it 'makes the solo of the dom with the color' do
      mock(creation).call
      sut.call
    end
  end

  [
    %w[new solo robin color orange dom fig],
    %w[dom fig new solo robin color orange]
  ].each do |sentence|
    context "when the color is in the sentence #{sentence.join(' ')}" do
      let(:words) { sentence }

      before do
        stub(Dude::Dudes::Creation).new('robin', fig, registry, 'orange') do
          creation
        end
      end

      it 'makes the solo of the dom with the color' do
        mock(creation).call
        sut.call
      end
    end
  end

  context 'when the name of the solo is three words and has a color' do
    let(:words) { %w[new solo robin ⑂ feat color orange dom fig] }

    before do
      args = ['robin ⑂ feat', fig, registry, 'orange']
      stub(Dude::Dudes::Creation).new(*args) do
        creation
      end
    end

    it 'makes the solo with the three word name and the color' do
      mock(creation).call
      sut.call
    end
  end

  [
    %w[new fork kit],
    %w[new solo robin core fig],
    %w[new solo robin],
    %w[new solo robin dom fig dom oak],
    %w[new solo robin -dom fig],
    %w[new dom zulu],
    %w[new dom zulu 🦓 gull],
    ['new', 'dom', 'zulu ⑂ feat', '🦓'],
    %w[new dom zulu ⑂ feat 🦓],
    %w[new dom fig ⑂ feat 🦓],
    ['new', 'dom', 'fig ⑂ feat', '🦓'],
    %w[new dom fig ⑂ feat extra],
    %w[dom fig new dom zulu 🦓],
    %w[dom fig new solo robin color gren],
    %w[dom fig new solo robin color],
    %w[dom fig new solo robin color orange please],
    %w[new solo robin color gren dom fig],
    %w[new solo robin dom fig color gren],
    %w[new solo robin color dom fig],
    %w[new solo robin please]
  ].each do |sentence|
    context "when the sentence is #{sentence.join(' ')}" do
      let(:words) { sentence }

      it_behaves_like 'the usage'
    end
  end

  context 'when a fork of the dudes in a set is made' do
    include_context 'a fork starts'

    let(:words) { %w[@ otter new fork kit] }
    let(:targets) { Object.new }
    let(:roster) { Object.new }
    let(:selection) { Object.new }
    let(:otter) { Dude::Helpers::MoveTarget.new('otter', 'o1', 'fig') }
    let(:row) do
      {
        'dom' => 'fig',
        'parent' => 'otter', 'fork' => 'kit'
      }
    end

    before do
      stub(Dude::Helpers::Targets).new(words, registry) { targets }
      stub(targets).call { [otter] }
      stub(Dude::Helpers::Selection).new(words, registry) { selection }
      stub(selection).call
      stub(registry).roster { {} }
      stub(registry).parentage { Dude::Dudes::Parentage.new({}) }
      stub(registry).known_rows { {} }
      stub(Dude::Dudes::Roster).new { roster }
      stub(roster).add
      stub(roster).drop
    end

    it 'adds the fork row of the dude to the roster' do
      mock(roster).add('silos', 'otter ⑂ kit', row)
      sut.call
    end

    it 'says the fork is made' do
      expect { sut.call }.to output("made: otter ⑂ kit\n").to_stdout
    end

    it 'starts the fork of the parent' do
      mock(fork_start).call { 'k9' }
      sut.call
    end

    it 'adds the row again with the id of the fork' do
      mock(roster).add('silos', 'otter ⑂ kit', row.merge('id' => 'k9'))
      sut.call
    end

    it 'never adds the id of the parent' do
      stub(fork_start).call { 'o1' }
      dont_allow(roster).add('silos', 'otter ⑂ kit', row.merge('id' => 'o1'))
      expect do
        expect { sut.call }.to raise_error(SystemExit)
      end.to output(/got no own session/).to_stderr
    end

    context 'when the local of the fork is not there' do
      around { |example| Dir.mktmpdir { |dir| @dir = dir; example.run } }
      let(:local_path) { File.join(@dir, 'CLAUDE.local.kit.md') }

      it 'writes the local of the fork' do
        sut.call
        expect(File.read(local_path)).to eq "# otter ⑂ kit\n"
      end
    end

    context 'when the local of the fork is there' do
      around { |example| Dir.mktmpdir { |dir| @dir = dir; example.run } }
      let(:local_path) { File.join(@dir, 'CLAUDE.local.kit.md') }

      before { File.write(local_path, "mine\n") }

      it 'does not write over it' do
        sut.call
        expect(File.read(local_path)).to eq "mine\n"
      end
    end
  end

  context 'when the set holds two cores and a fork' do
    include_context 'a fork starts'

    let(:words) { %w[dom fig new fork kit] }
    let(:targets) { Object.new }
    let(:roster) { Object.new }
    let(:selection) { Object.new }
    let(:otter) { Dude::Helpers::MoveTarget.new('otter', 'o1', 'fig') }
    let(:lark) { Dude::Helpers::MoveTarget.new('lark', 'l1', 'fig') }
    let(:dew) { Dude::Helpers::MoveTarget.new('otter ⑂ dew', 'o2', 'fig') }
    let(:rows) do
      {
        'otter' => { 'id' => 'o1' },
        'lark' => { 'id' => 'l1' },
        'otter ⑂ dew' => { 'id' => 'o2', 'fork' => 'dew', 'parent' => 'otter' }
      }
    end

    def fork_row(parent)
      {
        'dom' => 'fig',
        'parent' => parent, 'fork' => 'kit'
      }
    end

    before do
      stub(Dude::Helpers::Targets).new(words, registry) { targets }
      stub(targets).call { [otter, dew, lark] }
      stub(Dude::Helpers::Selection).new(words, registry) { selection }
      stub(selection).call { puts 'the set' }
      stub(registry).roster { rows }
      stub(registry).parentage { Dude::Dudes::Parentage.new(rows) }
      stub(registry).known_rows { rows }
      stub(Dude::Dudes::Roster).new { roster }
      stub(roster).add
      stub(roster).drop
    end

    it 'adds a fork row to each core and none to the fork' do
      mock(roster).add('silos', 'otter ⑂ kit', fork_row('otter'))
      mock(roster).add('silos', 'lark ⑂ kit', fork_row('lark'))
      expect { sut.call }.to raise_error(SystemExit)
    end

    it 'goes on to the next core when one fork fails' do
      stub(Dude::Dudes::ForkStart).new(
        'otter ⑂ kit', anything, anything, anything
      ) do
        raise Dude::Dudes::Claude::Failed, 'no room'
      end
      mock(roster).add('silos', 'lark ⑂ kit', fork_row('lark'))
      expect { sut.call }.to raise_error(SystemExit)
    end

    it 'prints the made fork and exits 1 when one fork fails' do
      stub(Dude::Dudes::ForkStart).new(
        'otter ⑂ kit', anything, anything, anything
      ) do
        raise Dude::Dudes::Claude::Failed, 'no room'
      end
      expect do
        expect { sut.call }.to raise_error(SystemExit) do |error|
          expect(error.status).to eq(1)
        end
      end.to output("the set\nmade: lark ⑂ kit\n").to_stdout
    end

    it 'exits 1 when a dude is a fork' do
      expect do
        expect { sut.call }.to raise_error(SystemExit) do |error|
          expect(error.status).to eq(1)
        end
      end.to output("failed: otter ⑂ dew is a fork\n").to_stderr
    end

    it 'prints the set, then a line per dude' do
      expect do
        expect { sut.call }.to raise_error(SystemExit) do |error|
          expect(error.status).to eq(1)
        end
      end.to output(
        "the set\nmade: otter ⑂ kit\nmade: lark ⑂ kit\n"
      ).to_stdout
    end
  end

  context 'when a fork of a dude with no dom is made' do
    include_context 'a fork starts'

    let(:words) { %w[@ otter new fork kit] }
    let(:targets) { Object.new }
    let(:roster) { Object.new }
    let(:selection) { Object.new }
    let(:otter) { Dude::Helpers::MoveTarget.new('otter', 'o1', nil) }
    let(:row) { { 'parent' => 'otter', 'fork' => 'kit' } }

    before do
      stub(Dude::Helpers::Targets).new(words, registry) { targets }
      stub(targets).call { [otter] }
      stub(Dude::Helpers::Selection).new(words, registry) { selection }
      stub(selection).call
      stub(registry).roster { {} }
      stub(registry).parentage { Dude::Dudes::Parentage.new({}) }
      stub(registry).known_rows { {} }
      stub(Dude::Dudes::Roster).new { roster }
      stub(roster).add
    end

    it 'adds the fork row with no dom key' do
      mock(roster).add('silos', 'otter ⑂ kit', row)
      sut.call
    end
  end

  shared_examples 'a taken fork' do
    it 'adds no row' do
      dont_allow(roster).add
      expect { sut.call }.to raise_error(SystemExit)
    end

    it 'says it is there already and exits 1' do
      expect do
        expect { sut.call }.to raise_error(SystemExit) do |error|
          expect(error.status).to eq(1)
        end
      end.to output("failed: otter ⑂ kit is there already\n").to_stderr
    end

    it 'says no fork is made' do
      expect { sut.call }.to raise_error(SystemExit).and output('').to_stdout
    end
  end

  context 'when a fork of a dude is taken' do
    let(:words) { %w[@ otter new fork kit] }
    let(:targets) { Object.new }
    let(:roster) { Object.new }
    let(:selection) { Object.new }
    let(:otter) { Dude::Helpers::MoveTarget.new('otter', 'o1', 'fig') }
    let(:rows) do
      {
        'otter ⑂ kit' => { 'id' => 'k1', 'parent' => 'otter', 'fork' => 'kit' }
      }
    end

    before do
      stub(Dude::Helpers::Targets).new(words, registry) { targets }
      stub(targets).call { [otter] }
      stub(Dude::Helpers::Selection).new(words, registry) { selection }
      stub(selection).call
      stub(registry).roster { rows }
      stub(registry).parentage { Dude::Dudes::Parentage.new(rows) }
      stub(registry).known_rows { rows }
      stub(Dude::Dudes::Roster).new { roster }
    end

    context 'when the roster has the fork' do
      it_behaves_like 'a taken fork'
    end

    context 'when the fork is removed' do
      let(:rows) { {} }
      let(:removed) { ['otter ⑂ kit'] }

      it_behaves_like 'a taken fork'
    end

    context 'when the fork has a live session' do
      let(:rows) { {} }
      let(:live) { [{ 'name' => 'otter ⑂ kit', 'sessionId' => 'k1' }] }

      it_behaves_like 'a taken fork'
    end

    context 'when the fork is switched off' do
      let(:rows) { {} }
      let(:off) { { 'otter ⑂ kit' => { 'id' => 'k1' } } }

      it_behaves_like 'a taken fork'
    end
  end

  context 'when one fork of a set is taken' do
    include_context 'a fork starts'

    let(:words) { %w[dom fig new fork kit] }
    let(:targets) { Object.new }
    let(:roster) { Object.new }
    let(:selection) { Object.new }
    let(:otter) { Dude::Helpers::MoveTarget.new('otter', 'o1', 'fig') }
    let(:lark) { Dude::Helpers::MoveTarget.new('lark', 'l1', 'fig') }
    let(:rows) do
      {
        'otter ⑂ kit' => { 'id' => 'k1', 'parent' => 'otter', 'fork' => 'kit' }
      }
    end
    let(:lark_row) { { 'dom' => 'fig', 'parent' => 'lark', 'fork' => 'kit' } }

    before do
      stub(Dude::Helpers::Targets).new(words, registry) { targets }
      stub(targets).call { [otter, lark] }
      stub(Dude::Helpers::Selection).new(words, registry) { selection }
      stub(selection).call
      stub(registry).roster { rows }
      stub(registry).parentage { Dude::Dudes::Parentage.new(rows) }
      stub(registry).known_rows { rows }
      stub(Dude::Dudes::Roster).new { roster }
      stub(roster).add
    end

    it 'adds the row of the free fork only' do
      mock(roster).add('silos', 'lark ⑂ kit', lark_row)
      expect { sut.call }.to raise_error(SystemExit)
    end

    it 'says the taken fork and exits 1' do
      expect do
        expect { sut.call }.to raise_error(SystemExit) do |error|
          expect(error.status).to eq(1)
        end
      end.to output("failed: otter ⑂ kit is there already\n").to_stderr
    end

    it 'says only the made fork on stdout' do
      expect { sut.call }.to raise_error(SystemExit)
        .and output("made: lark ⑂ kit\n").to_stdout
    end
  end

  shared_examples 'a dude with no session' do
    it 'adds no row' do
      dont_allow(roster).add
      expect { sut.call }.to raise_error(SystemExit)
    end

    it 'says no session and exits 1' do
      expect do
        expect { sut.call }.to raise_error(SystemExit) do |error|
          expect(error.status).to eq(1)
        end
      end.to output("failed: no session: otter\n").to_stderr
    end
  end

  context 'when a fork of a dude with no session is made' do
    let(:words) { %w[@ otter new fork kit] }
    let(:targets) { Object.new }
    let(:roster) { Object.new }
    let(:selection) { Object.new }
    let(:otter) { Dude::Helpers::MoveTarget.new('otter', id, 'fig') }

    before do
      stub(Dude::Helpers::Targets).new(words, registry) { targets }
      stub(targets).call { [otter] }
      stub(Dude::Helpers::Selection).new(words, registry) { selection }
      stub(selection).call
      stub(registry).roster { {} }
      stub(registry).parentage { Dude::Dudes::Parentage.new({}) }
      stub(registry).known_rows { {} }
      stub(Dude::Dudes::Roster).new { roster }
      dont_allow(Dude::Dudes::ForkStart).new
    end

    context 'when the dude has no id' do
      let(:id) { nil }

      it_behaves_like 'a dude with no session'
    end

    context 'when the transcript of the dude is not there' do
      let(:id) { 'o1' }

      before { stub(transcript).exist? { false } }

      it_behaves_like 'a dude with no session'
    end
  end

  context 'when one dude of a set has no session' do
    include_context 'a fork starts'

    let(:words) { %w[dom fig new fork kit] }
    let(:targets) { Object.new }
    let(:roster) { Object.new }
    let(:selection) { Object.new }
    let(:otter) { Dude::Helpers::MoveTarget.new('otter', nil, 'fig') }
    let(:lark) { Dude::Helpers::MoveTarget.new('lark', 'l1', 'fig') }
    let(:lark_row) { { 'dom' => 'fig', 'parent' => 'lark', 'fork' => 'kit' } }

    before do
      stub(Dude::Helpers::Targets).new(words, registry) { targets }
      stub(targets).call { [otter, lark] }
      stub(Dude::Helpers::Selection).new(words, registry) { selection }
      stub(selection).call
      stub(registry).roster { {} }
      stub(registry).parentage { Dude::Dudes::Parentage.new({}) }
      stub(registry).known_rows { {} }
      stub(Dude::Dudes::Roster).new { roster }
      stub(roster).add
    end

    it 'adds the row of the dude with a session only' do
      mock(roster).add('silos', 'lark ⑂ kit', lark_row)
      expect { sut.call }.to raise_error(SystemExit)
    end

    it 'says the made fork on stdout and the refusal on stderr' do
      expect do
        expect { sut.call }.to raise_error(SystemExit)
      end.to output("made: lark ⑂ kit\n").to_stdout
        .and output("failed: no session: otter\n").to_stderr
    end
  end
end
