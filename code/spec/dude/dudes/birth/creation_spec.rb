require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/birth/creation'

describe Dude::Dudes::Birth::Creation do
  include RR::DSL

  around do |example|
    example.run
  rescue SystemExit
    raise 'the call exited'
  end

  let(:sut) { described_class.new(name, dom, registry, color, kit) }
  let(:name) { 'robin' }
  let(:color) { nil }
  let(:dom) { { 'name' => dom_name, 'path' => folder } }
  let(:dom_name) { 'fig' }
  let(:folder) { '/fixture/dom/fig' }
  let(:path) { "#{folder}/.claude/silos/robin" }
  let(:walter) { '/plum/.claude/dudes/walter' }
  let(:id) { '1f23195b-1111-4222-8333-444455556666' }
  let(:registry) { Object.new }
  let(:removed) { [] }
  let(:kit) { Object.new }
  let(:choice) { Object.new }
  let(:twin) { nil }
  let(:taken) { false }
  let(:written) { true }
  let(:trouble) { nil }
  let(:home_trouble) { nil }
  let(:home) { Object.new }
  let(:jobs) { Object.new }
  let(:row) do
    { 'id' => id, 'dom' => dom_name, 'type' => 'solo', 'home' => path }
  end
  let(:ended) { raise_error(SystemExit) { expect(_1.status).to eq(1) } }
  let(:made) { output("made: robin\n").to_stdout }

  def fails(text) = ended.and(output("failed: #{text}\n").to_stdout)

  before do
    stub(registry).removed { removed }
    stub(kit).choice(dom, folder) { choice }
    stub(choice).twin('robin') { twin }
    stub(home).path { path }
  end

  def opens
    mock(Dude::Dudes::Hush).run { |&block| block.call }
    fetches
  end

  def fetches
    mock(kit).jobs('robin') { jobs }
    mock(kit).home(folder, dom_name, 'robin') { home }
  end

  def begins
    opens
    reserves
  end

  def reserves
    mock(kit).claim('robin', row.merge('id' => nil)) { true }.ordered
    mock(jobs).note.ordered
    mock(home).make.ordered
  end

  def starts
    begins
    launches
  end

  def launches
    mock(kit).start('robin', folder, path) { id }.ordered
    mock(kit).add('robin', row).ordered
    waits
  end

  def waits = mock(kit).written?(id) { written }.ordered

  def places = mock(kit).place(dom_name, 'robin').ordered

  def undoes
    mock(Dude::Dudes::Hush).quiet.ordered
    drops
    discards
    mock(jobs).drop.ordered
  end

  def drops = mock(kit).drop('robin') { raise trouble if trouble }.ordered

  def discards
    mock(home).discard { raise home_trouble if home_trouble }.ordered
  end

  def breaks(error)
    begins
    mock(kit).start('robin', folder, path) { raise(*error) }.ordered
    undoes
  end

  shared_examples 'a failed start' do |text, *error|
    before do
      breaks(error)
      dont_allow(kit).written?
    end

    it('says why, exits 1 and undoes it') { expect { sut.call }.to fails(text) }
  end

  describe '#call' do
    before { stub(choice).taken?('robin') { taken } }

    context 'when all goes well' do
      before do
        starts
        places
      end

      it('makes the dude and places it') { expect { sut.call }.to made }

      context 'when the dom is a fork' do
        let(:dom_name) { 'fig ⑂ feat' }

        it('places it in the fork') { expect { sut.call }.to made }
      end
    end

    context 'when the call gets no name' do
      let(:name) { nil }

      before { stub(choice).free { 'robin' } }

      context 'when the free name has no twin' do
        before do
          starts
          places
        end

        it('makes the free name') { expect { sut.call }.to made }
      end

      context 'when the free name has a twin' do
        let(:twin) { 'Robin' }

        before do
          stub(choice).taken?('Robin') { false }
          mock(kit).aside('Robin').ordered
          starts
          places
        end

        it('sets its twin aside') { expect { sut.call }.to made }
      end
    end

    context 'when there is no color' do
      before do
        starts
        places
        dont_allow(kit).paint
      end

      it('paints nothing') { expect { sut.call }.to made }
    end

    context 'when the dude is not placed' do
      before do
        starts
        mock(kit).place('fig', 'robin') { raise 'no room' }.ordered
        undoes
      end

      it('says only why') { expect { sut.call }.to fails('no room') }
    end

    context 'when the transcript does not come in time' do
      let(:written) { false }
      let(:text) { 'the session did not start' }

      before do
        starts
        dont_allow(kit).place
        undoes
      end

      it('undoes it') { expect { sut.call }.to fails(text) }
    end

    context 'when the start fails' do
      it_behaves_like 'a failed start', 'no room',
        Dude::Dudes::Birth::Start::Failed, 'no room'
    end

    context 'when claude gives no trust' do
      it_behaves_like 'a failed start',
        'Workspace not trusted. Run `claude` once.',
        Dude::Dudes::Claude::Failed,
        'Workspace not trusted. Run `claude` once.'
    end

    context 'when the human stops the start' do
      it_behaves_like 'a failed start', 'interrupted', Interrupt
    end

    context 'when the hush itself is stopped' do
      let(:hush) { Dude::Dudes::Hush }
      let(:stopped) { raise_error(Interrupt).and(made) }

      def interrupted(hush)
        mock(hush).run do |&block|
          block.call
          hush.fire('INT')
        end
      end

      before do
        interrupted(hush)
        mock(hush).quiet
        fetches
        reserves
        launches
        places
      end

      it('lets the stop out') { expect { sut.call }.to stopped }
    end

    context 'when the step raises an error that is not of claude' do
      it_behaves_like 'a failed start', 'unexpected token',
        JSON::ParserError, 'unexpected token'
    end

    context 'when claude is not on the path' do
      let(:missing) { Dude::Dudes::Claude::Missing }

      before { breaks([missing]) }

      it('undoes it') { expect { sut.call }.to raise_error(missing) }
    end

    context 'when the row does not go away in the undo' do
      let(:trouble) { 'no roster' }

      before { breaks([Interrupt]) }

      it('undoes the rest') { expect { sut.call }.to raise_error(trouble) }
    end

    context 'when the home does not go away in the undo' do
      let(:home_trouble) { 'no home' }

      before { breaks([Interrupt]) }

      it('drops the jobs') { expect { sut.call }.to raise_error(home_trouble) }
    end

    context 'when the row and the home both fail in the undo' do
      let(:trouble) { 'no roster' }
      let(:home_trouble) { 'no home' }

      before { breaks([Interrupt]) }

      it('raises the row error') { expect { sut.call }.to raise_error(trouble) }
    end

    context 'when there is a color' do
      let(:color) { 'orange' }

      before { starts }

      context 'when the paint works' do
        before do
          mock(kit).paint(id, 'orange') { true }.ordered
          places
        end

        it('paints it, then places it') { expect { sut.call }.to made }
      end

      context 'when the paint fails' do
        let(:text) { 'robin: no session' }

        before do
          mock(kit).paint(id, 'orange') { false }.ordered
          dont_allow(kit).place
          undoes
        end

        it('undoes it') { expect { sut.call }.to fails(text) }
      end
    end

    context 'when the name is taken' do
      let(:taken) { true }
      let(:text) { 'robin is there already' }

      before do
        stub(Dude::Dudes::Hush).quiet
        dont_allow(kit).jobs
        dont_allow(home).make
        dont_allow(kit).start
        dont_allow(kit).add
      end

      it('makes nothing') { expect { sut.call }.to fails(text) }

      context 'when a removed dude has the name too' do
        let(:removed) { ['robin'] }

        before { dont_allow(kit).aside }

        it('leaves him there') { expect { sut.call }.to fails(text) }
      end
    end

    context 'when the claim is refused' do
      let(:text) { 'robin is there already' }

      before do
        mock(Dude::Dudes::Hush).run { |&block| block.call }
        mock(kit).home(folder, dom_name, 'robin') { home }
        mock(kit).claim('robin', row.merge('id' => nil)) { false }
        dont_allow(kit).jobs
        dont_allow(home).make
        dont_allow(kit).start
        dont_allow(kit).add
        dont_allow(kit).drop
        dont_allow(Dude::Dudes::Hush).quiet
      end

      it('says it is there already') { expect { sut.call }.to fails(text) }
    end

    context 'when a removed dude has the name' do
      let(:removed) { ['robin'] }

      before do
        mock(kit).aside('robin').ordered
        starts
        places
      end

      it('sets him aside first') { expect { sut.call }.to made }
    end

    context 'when a twin of the name is held' do
      let(:twin) { 'Robin' }
      let(:text) { 'Robin is there already' }

      before do
        stub(choice).taken?('Robin') { true }
        dont_allow(kit).aside
        dont_allow(home).make
        dont_allow(kit).start
        dont_allow(kit).add
      end

      it('says the twin is there') { expect { sut.call }.to fails(text) }
    end

    context 'when a twin of the name is free' do
      let(:twin) { 'Robin' }

      before do
        stub(choice).taken?('Robin') { false }
        mock(kit).aside('Robin').ordered
        starts
        places
      end

      it('sets the twin aside first') { expect { sut.call }.to made }
    end

    context 'when a removed dude comes before him' do
      let(:removed) { ['eve', 'robin'] }

      before do
        mock(kit).aside('robin')
        starts
        places
      end

      it('sets him aside first') { expect { sut.call }.to made }
    end

    context 'when there is no dom' do
      let(:dom) { nil }
      let(:dom_name) { nil }
      let(:folder) { '/plum' }
      let(:row) { { 'id' => id, 'type' => 'solo', 'home' => path } }

      before do
        stub(Dir).pwd { walter }
        stub(Dude::Homes).start(walter) { '/plum' }
        starts
        dont_allow(kit).place
      end

      it('makes it with no dom') { expect { sut.call }.to made }

      context 'when there is a color' do
        let(:color) { 'orange' }

        before { mock(kit).paint(id, 'orange') { true }.ordered }

        it('paints the solo orange') { expect { sut.call }.to made }
      end
    end
  end

  describe '#name' do
    it('is the name given') { expect(sut.name).to eq('robin') }

    context 'when no name is given' do
      let(:name) { nil }

      before { mock(choice).free { 'dude1' } }

      it('is a free name') { expect(sut.name).to eq('dude1') }
    end
  end

  describe '#folder' do
    it('is the folder of the dom') { expect(sut.folder).to eq(folder) }

    context 'when there is no dom' do
      let(:dom) { nil }

      before do
        stub(Dir).pwd { '/plum/.claude/dudes/walter' }
        mock(Dude::Homes).start('/plum/.claude/dudes/walter') { '/plum' }
      end

      it('is the folder of the terminal') { expect(sut.folder).to eq('/plum') }

      context 'when the home is made' do
        before { mock(kit).home('/plum', nil, 'robin') { home } }

        it('is the home of the kit') { expect(sut.send(:home)).to be(home) }
      end
    end
  end

  describe 'the default kit' do
    let(:bare) { described_class.new(name, dom, registry, color) }

    before { mock(Dude::Dudes::Birth::Kit).new(registry) { kit } }

    it('takes registry') { bare }
  end

  describe '#place' do
    let(:dom) { nil }

    before { dont_allow(kit).place }

    it('places nothing with no dom') { expect(sut.send(:place)).to be_nil }
  end

  describe '#blocked' do
    let(:held) { true }

    before { stub(choice).taken?('Robin') { held } }

    it('is nobody with no twin') { expect(sut.blocked).to be_nil }

    context 'when a twin has the name in other letters' do
      let(:twin) { 'Robin' }

      it('is the twin') { expect(sut.blocked).to eq('Robin') }

      context 'when the twin is free' do
        let(:held) { false }

        it('is nobody') { expect(sut.blocked).to be_nil }
      end
    end
  end
end

describe Dude::Dudes::Birth::Creation, 'when call asks for the choice' do
  include RR::DSL

  let(:sut) { described_class.new('robin', dom, registry, nil, kit) }
  let(:registry) { Object.new }
  let(:folder) { '/fixture/dom/fig' }
  let(:dom) { { 'name' => 'fig', 'path' => folder } }
  let(:kit) { Object.new }
  let(:choice) { Object.new }
  let(:failed) { output("failed: robin is there already\n").to_stdout }
  let(:quits) { raise_error(SystemExit).and(failed) }

  before do
    mock(kit).choice(dom, folder) { choice }.once
    stub(choice).twin('robin') { nil }
    stub(choice).taken?('robin') { true }
  end

  it('makes one choice') { expect { sut.call }.to quits }
end
