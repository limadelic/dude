require_relative '../spec_helper'
require_relative '../../lib/dude/helpers/new_command'

describe Dude::Helpers::NewCommand do
  include RR::DSL

  let(:sut) { described_class.new(words, registry) }
  let(:words) { %w[new solo robin dom fig] }
  let(:registry) { Object.new }
  let(:store) { Object.new }
  let(:creation) { Object.new }
  let(:birth) { Dude::Dudes::Birth::Creation }
  let(:fig) { { 'name' => 'fig', 'path' => '/fixture/dom/fig' } }
  let(:doms) { [fig] }
  let(:usage) { "Usage: dude FILTERS [COMMAND]\n" }
  let(:unknown) { "unknown dom: gecko\n" }
  let(:agents) { Object.new }
  let(:live) { [] }
  let(:parked) { Object.new }
  let(:off) { {} }
  let(:removed) { [] }
  let(:rows) { {} }
  let(:parentage) { Object.new }
  let(:caller_local) { Object.new }
  let(:targets) { Object.new }
  let(:selection) { Object.new }
  let(:roster) { Object.new }
  let(:otter) { Dude::Helpers::Target::MoveTarget.new('otter', 'o1', 'fig') }
  let(:taken) { "failed: otter ⑂ kit is there already\n" }
  let(:made) { "made: otter ⑂ kit\n" }
  let(:lark_made) { "made: lark ⑂ kit\n" }

  before do
    stub(Dude::Dom::Store).new(registry) { store }
    stub(store).load { doms }
    stub(Dude::Loops::Agents).new { agents }
    stub(agents).rows('--all') { live }
    stub(Dude::Dudes::Sleep::Parked).new { parked }
    stub(parked).read { off }
    stub(registry).removed { removed }
    stub(registry).roster { rows }
    stub(registry).known_rows { rows }
    stub(registry).parentage { parentage }
    stub(Dude::Helpers::Target::Targets).new(words, registry) { targets }
    stub(Dude::Helpers::Selection).new(words, registry) { selection }
    stub(Dude::Dudes::Roster).new.with_no_args { roster }
  end

  def run_sut
    sut.call
  rescue SystemExit => error
    error
  end

  def solo_made(name, dom, color, maker = creation)
    mock(store).open!('fig') if dom
    mock(birth).new(name, dom, registry, color) { maker }
    mock(maker).call
  end

  def fork_row(parent)
    { 'dom' => 'fig', 'parent' => parent, 'fork' => 'kit' }
  end

  def caller_in(dom)
    stub(Dude::Helpers::CallerLocal).new(registry) { caller_local }
    stub(caller_local).dom { dom }
  end

  shared_examples 'the usage' do
    before do
      caller_in(nil)
      dont_allow(birth).new
      dont_allow(Dude::Dom::Creation).new
      dont_allow(Dude::Dom::ForkCreation).new
    end

    it('prints the usage') { expect { run_sut }.to output(usage).to_stderr }
    it('exits 1') { expect(run_sut.status).to eq(1) }
  end

  shared_examples 'an unknown dom' do
    before { stub(store).open!('gecko') { abort 'unknown dom: gecko' } }

    it('names the dom') { expect { run_sut }.to output(unknown).to_stderr }
    it('exits 1') { expect(run_sut.status).to eq(1) }
  end

  shared_examples 'a taken fork' do
    before { dont_allow(roster).add }

    it('adds no row') { run_sut }
    it('says it is taken') { expect { run_sut }.to output(taken).to_stderr }
    it('exits 1') { expect(run_sut.status).to eq(1) }
    it('says no fork is made') { expect { run_sut }.to output('').to_stdout }
  end

  context 'when the solo is named in a dom' do
    before { solo_made('robin', fig, nil) }

    it('makes the solo of the dom') { run_sut }
  end

  context 'when the dom is in front' do
    let(:words) { %w[dom fig new solo robin] }

    before { solo_made('robin', fig, nil) }

    it('makes the solo of the dom') { run_sut }
  end

  context 'when the name is in the dom of the caller' do
    let(:words) { %w[new robin] }

    before do
      caller_in('fig')
      solo_made('robin', fig, nil)
    end

    it('makes the solo of the caller dom') { run_sut }
  end

  context 'when the name is in front of the dom' do
    let(:words) { %w[new robin dom fig] }

    before { solo_made('robin', fig, nil) }

    it('makes the solo of the dom after the name') { run_sut }
  end

  context 'when the name has a color and the caller has the dom' do
    let(:words) { %w[new robin color orange] }

    before do
      caller_in('fig')
      solo_made('robin', fig, 'orange')
    end

    it('makes the solo of the caller dom with the color') { run_sut }
  end

  context 'when the default name has a color' do
    let(:words) { %w[new color blue] }

    before do
      caller_in('fig')
      solo_made(nil, fig, 'blue')
    end

    it('makes the default dude of the caller dom with the color') { run_sut }
  end

  context 'when the caller has no dom' do
    let(:words) { %w[new robin] }
    let(:free) { Object.new }

    before do
      caller_in(nil)
      solo_made('robin', nil, nil, free)
      dont_allow(store).open!
    end

    it('makes the solo with no dom') { run_sut }
  end

  context 'when the name has a color and the caller has no dom' do
    let(:words) { %w[new robin color orange] }
    let(:free) { Object.new }

    before do
      caller_in(nil)
      solo_made('robin', nil, 'orange', free)
      dont_allow(store).open!
    end

    it('makes the solo with no dom and the color') { run_sut }
  end

  context 'when the caller is a fork with no dom' do
    let(:words) { %w[new robin] }
    let(:session) { Object.new }

    before do
      stub(Dude::Local::Session).current { session }
      stub(session).name { 'wren ⑂ tern' }
      stub(parentage).dom('wren ⑂ tern') { 'fig' }
      solo_made('robin', fig, nil)
    end

    it('makes the solo of the dom of the parent') { run_sut }
  end

  context 'when a dom is made with its emoji' do
    let(:words) { %w[new dom zulu 🦓] }
    let(:zulu) { Object.new }

    before { stub(Dude::Dom::Creation).new('zulu', '🦓', registry) { zulu } }

    context 'when the dom is made' do
      before { mock(zulu).call }

      it('makes the dom') { run_sut }
    end

    context 'when no solo is made' do
      before do
        stub(zulu).call
        dont_allow(birth).new
      end

      it('makes no solo') { run_sut }
    end
  end

  context 'when a fork of a dom is made' do
    let(:words) { %w[new dom fig ⑂ feat] }
    let(:feat) { 'fig ⑂ feat' }
    let(:fork) { Object.new }

    before do
      stub(store).open!('fig')
      stub(Dude::Dom::ForkCreation).new(feat, registry) { fork }
    end

    context 'when the fork is made' do
      before { mock(fork).call }

      it('makes the fork of the dom') { run_sut }
    end

    context 'when no plain dom is made' do
      before do
        stub(fork).call
        dont_allow(Dude::Dom::Creation).new
      end

      it('makes no plain dom') { run_sut }
    end
  end

  context 'when the fork name is one quoted word' do
    let(:words) { ['new', 'dom', 'fig ⑂ feat'] }
    let(:fork) { Object.new }

    before do
      stub(store).open!('fig')
      stub(Dude::Dom::ForkCreation).new('fig ⑂ feat', registry) { fork }
      mock(fork).call
    end

    it('makes the fork of the dom') { run_sut }
  end

  context 'when the fork has an unknown dom' do
    let(:words) { %w[new dom gecko ⑂ feat] }

    before { dont_allow(Dude::Dom::ForkCreation).new }

    it_behaves_like 'an unknown dom'
  end

  context 'when the name has a fork mark' do
    let(:words) { %w[new solo robin ⑂ feat dom fig] }

    before { solo_made('robin ⑂ feat', fig, nil) }

    it('makes the solo with the three word name') { run_sut }
  end

  context 'when the dom is unknown' do
    let(:words) { %w[new solo robin dom gecko] }

    before { dont_allow(birth).new }

    it_behaves_like 'an unknown dom'
  end

  context 'when the dom is one of several' do
    let(:oak) { { 'name' => 'oak', 'path' => '/fixture/dom/oak' } }
    let(:elm) { { 'name' => 'elm', 'path' => '/fixture/dom/elm' } }
    let(:doms) { [oak, fig, elm] }

    before { solo_made('robin', fig, nil) }

    it('makes the solo in the dom named fig') { run_sut }
  end

  context 'when the solo has a color' do
    let(:words) { %w[new solo robin dom fig color orange] }

    before { solo_made('robin', fig, 'orange') }

    it('makes the solo of the dom with the color') { run_sut }
  end

  [
    %w[new solo robin color orange dom fig],
    %w[dom fig new solo robin color orange]
  ].each do |sentence|
    context "when the color is in the sentence #{sentence.join(' ')}" do
      let(:words) { sentence }

      before { solo_made('robin', fig, 'orange') }

      it('makes the solo of the dom with the color') { run_sut }
    end
  end

  context 'when the name of the solo is three words and has a color' do
    let(:words) { %w[new solo robin ⑂ feat color orange dom fig] }

    before { solo_made('robin ⑂ feat', fig, 'orange') }

    it('makes the solo with the three word name and the color') { run_sut }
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

  context 'when a fork is named in the set' do
    let(:words) { %w[@ dew new fork kit] }
    let(:named) { Object.new }
    let(:refusal) { 'failed: dew is a fork' }

    before do
      mock(Dude::Dudes::Lists::Named).new(anything, registry) { named }
      mock(named).refuse { raise Dude::Refusal, 'dew is a fork' }
    end

    before do
      stub(targets).call { [otter] }
      dont_allow(Dude::Helpers::NewForks).new
    end

    it('refuses it') { expect { sut.call }.to raise_error(Dude::Refusal) }
    it('says the refusal') { expect(run_sut.message).to eq(refusal) }
  end

  context 'when a fork of the dudes in a set is made' do
    let(:words) { %w[@ otter new fork kit] }
    before do
      stub(targets).call { [otter] }
      mock(selection).call
      stub(parentage).fork?('otter') { false }
    end

    context 'when the row is added' do
      before { mock(roster).add('silos', 'otter ⑂ kit', fork_row('otter')) }

      it('adds the fork row of the dude to the roster') { run_sut }
    end

    context 'when the fork is made' do
      before do
        stub(roster).add
        dont_allow(Dude::Dudes::Claude).run
        dont_allow(Dude::Dudes::Claude).start
      end

      it('says it is made') { expect { run_sut }.to output(made).to_stdout }
      it('does not exit when made') { expect(run_sut).to be_nil }
      it('starts no claude') { run_sut }
    end
  end

  context 'when the set holds two cores and a fork' do
    let(:words) { %w[dom fig new fork kit] }
    let(:lark) { Dude::Helpers::Target::MoveTarget.new('lark', 'l1', 'fig') }
    let(:dew) { Dude::Helpers::Target::MoveTarget.new('otter ⑂ dew', 'o2', 'fig') }
    let(:refused) { "failed: otter ⑂ dew is a fork\n" }
    let(:set_out) { "the set\nmade: otter ⑂ kit\nmade: lark ⑂ kit\n" }
    let(:rows) do
      {
        'otter' => { 'id' => 'o1' },
        'lark' => { 'id' => 'l1' },
        'otter ⑂ dew' => { 'id' => 'o2', 'fork' => 'dew', 'parent' => 'otter' }
      }
    end

    before do
      stub(targets).call { [otter, dew, lark] }
      mock(selection).call { puts 'the set' }
      stub(parentage).fork?('otter') { false }
      stub(parentage).fork?('lark') { false }
      stub(parentage).fork?('otter ⑂ dew') { true }
      mock(roster).add('silos', 'otter ⑂ kit', fork_row('otter'))
      mock(roster).add('silos', 'lark ⑂ kit', fork_row('lark'))
    end

    it('adds a fork row to each core and none to the fork') { run_sut }
    it('names the dew') { expect { run_sut }.to output(refused).to_stderr }
    it('exits 1 when a dude is a fork') { expect(run_sut.status).to eq(1) }
    it('prints the set') { expect { run_sut }.to output(set_out).to_stdout }
  end

  context 'when a fork of a dude with no dom is made' do
    let(:words) { %w[@ otter new fork kit] }
    let(:otter) { Dude::Helpers::Target::MoveTarget.new('otter', 'o1', nil) }
    let(:row) { { 'parent' => 'otter', 'fork' => 'kit' } }

    before do
      stub(targets).call { [otter] }
      mock(selection).call
      stub(parentage).fork?('otter') { false }
      mock(roster).add('silos', 'otter ⑂ kit', row)
    end

    it('adds the fork row with no dom key') { run_sut }
  end

  context 'when a fork of a dude is taken' do
    let(:words) { %w[@ otter new fork kit] }
    let(:rows) do
      {
        'otter ⑂ kit' => { 'id' => 'k1', 'parent' => 'otter', 'fork' => 'kit' }
      }
    end

    before do
      stub(targets).call { [otter] }
      mock(selection).call
      stub(parentage).fork?('otter') { false }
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
    let(:words) { %w[dom fig new fork kit] }
    let(:lark) { Dude::Helpers::Target::MoveTarget.new('lark', 'l1', 'fig') }
    let(:rows) do
      {
        'otter ⑂ kit' => { 'id' => 'k1', 'parent' => 'otter', 'fork' => 'kit' }
      }
    end

    before do
      stub(targets).call { [otter, lark] }
      mock(selection).call
      stub(parentage).fork?('otter') { false }
      stub(parentage).fork?('lark') { false }
      mock(roster).add('silos', 'lark ⑂ kit', fork_row('lark'))
    end

    it('adds the row of the free fork only') { run_sut }
    it('says the taken fork') { expect { run_sut }.to output(taken).to_stderr }
    it('says it is made') { expect { run_sut }.to output(lark_made).to_stdout }
  end

  context 'when one fork of an at set is taken' do
    let(:words) { %w[@ otter @ lark new fork kit] }
    let(:lark) { Dude::Helpers::Target::MoveTarget.new('lark', 'l1', nil) }
    let(:lark_row) { { 'parent' => 'lark', 'fork' => 'kit' } }
    let(:rows) do
      {
        'otter ⑂ kit' => { 'id' => 'k1', 'parent' => 'otter', 'fork' => 'kit' }
      }
    end

    before do
      stub(targets).call { [otter, lark] }
      mock(selection).call
      stub(parentage).fork?('otter') { false }
      stub(parentage).fork?('lark') { false }
      mock(roster).add('silos', 'lark ⑂ kit', lark_row)
    end

    it('exits 1 when a fork is taken') { expect(run_sut.status).to eq(1) }
  end
end
