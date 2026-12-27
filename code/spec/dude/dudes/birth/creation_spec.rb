require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/birth/creation'

describe Dude::Dudes::Birth::Creation do
  include RR::DSL

  let(:sut) { described_class.new('robin', dom, registry, color, kit) }
  let(:color) { nil }
  let(:dom) { { 'name' => dom_name, 'path' => folder } }
  let(:dom_name) { 'fig' }
  let(:folder) { '/fixture/dom/fig' }
  let(:path) { "#{folder}/.claude/silos/robin" }
  let(:id) { '1f23195b-1111-4222-8333-444455556666' }
  let(:registry) { Object.new }
  let(:removed) { [] }
  let(:kit) { Object.new }
  let(:choice) { Object.new }
  let(:taken) { false }
  let(:home) { Object.new }
  let(:jobs) { Object.new }
  let(:error) { nil }
  let(:written) { true }
  let(:painted) { true }
  let(:steps) { [] }
  let(:row) do
    { 'id' => id, 'dom' => dom_name, 'type' => 'solo', 'home' => path }
  end
  let(:begun) do
    [
      :note, :make, ['robin', row.merge('id' => nil)],
      [:start, 'robin', folder, path]
    ]
  end
  let(:started) { [*begun, ['robin', row], [:wait, id]] }
  let(:placed) { [:place, dom_name, 'robin'] }
  let(:undone) { [[:drop, 'robin'], :discard, :stop] }
  let(:ended) { raise_error(SystemExit) { expect(_1.status).to eq(1) } }

  def try
    sut.call
  rescue SystemExit, Dude::Dudes::Claude::Missing
    steps
  end

  def says(text) = raise_error(SystemExit).and(output("#{text}\n").to_stdout)

  before do
    stub(registry).removed { removed }
    stub(choice).twin('robin')
    stub(choice).taken?('robin') { taken }
    stub(home).path { path }
    stub(home).make { steps << :make }
    stub(home).discard { steps << :discard }
    stub(jobs).note { steps << :note }
    stub(jobs).drop { steps << :stop }
    stub(kit).choice(dom, folder) { choice }
    stub(kit).home(folder, dom_name, 'robin') { home }
    stub(kit).jobs('robin') { jobs }
    stub(kit).aside { |name| steps << [:aside, name] }
    stub(kit).add { |*added| steps << added }
    stub(kit).drop { |name| steps << [:drop, name] }
    stub(kit).place { |*words| steps << [:place, *words] }
    stub(kit).start do |*words|
      steps << [:start, *words]
      error ? raise(*error) : id
    end
    stub(kit).written? do |session|
      steps << [:wait, session]
      written
    end
    stub(kit).paint do |*words|
      steps << [:paint, *words]
      painted
    end
  end

  shared_examples 'a failed start' do |text|
    it('says why') { expect { sut.call }.to says("failed: #{text}") }

    it('exits 1') { expect { sut.call }.to ended }

    it 'undoes the row, the home and the job, and goes no further' do
      expect { try }.to change { steps }.to(begun + undone)
    end
  end

  describe '#call' do
    it 'makes the home, starts, adds the row, waits and places' do
      expect { try }.to change { steps }.to([*started, placed])
    end

    it 'prints only the made name' do
      expect { sut.call }.to output("made: robin\n").to_stdout
    end

    context 'when the dom is a fork' do
      let(:dom_name) { 'fig ⑂ feat' }

      it 'places the solo in the fork' do
        expect { try }.to change { steps }.to([*started, placed])
      end
    end

    context 'when the transcript does not come in time' do
      let(:written) { false }

      it 'says that there is no transcript' do
        expect { sut.call }.to says('failed: no transcript for robin')
      end

      it('exits 1') { expect { sut.call }.to ended }

      it 'undoes it and places nothing' do
        expect { try }.to change { steps }.to(started + undone)
      end
    end

    context 'when the start fails' do
      let(:error) { [Dude::Dudes::Birth::Start::Failed, 'no room'] }

      it_behaves_like 'a failed start', 'no room'
    end

    context 'when the human stops the start' do
      let(:error) { Interrupt }

      it_behaves_like 'a failed start', 'interrupted'
    end

    context 'when the step raises an error that is not of claude' do
      let(:error) { [JSON::ParserError, 'unexpected token'] }

      it_behaves_like 'a failed start', 'unexpected token'
    end

    context 'when claude is not on the path' do
      let(:error) { Dude::Dudes::Claude::Missing }

      it 'undoes it' do
        expect { try }.to change { steps }.to(begun + undone)
      end

      it('raises it again') { expect { sut.call }.to raise_error(error) }
    end

    context 'when there is a color' do
      let(:color) { 'orange' }
      let(:paint) { [:paint, id, 'orange'] }

      it 'paints the session before it is placed' do
        expect { try }.to change { steps }.to([*started, paint, placed])
      end

      it 'prints only the made name' do
        expect { sut.call }.to output("made: robin\n").to_stdout
      end

      context 'when the paint fails' do
        let(:painted) { false }

        it 'says that there is no session' do
          expect { sut.call }.to says('failed: robin: no session')
        end

        it('exits 1') { expect { sut.call }.to ended }

        it 'undoes it and places nothing' do
          expect { try }.to change { steps }.to([*started, paint, *undone])
        end
      end
    end

    context 'when the name is taken' do
      let(:taken) { true }

      it 'says that the name is there' do
        expect { sut.call }.to says('failed: robin is there already')
      end

      it('exits 1') { expect { sut.call }.to ended }

      it('makes nothing') { expect { try }.not_to(change { steps }) }
    end

    context 'when a removed dude has the name' do
      let(:removed) { ['robin'] }

      it 'sets the removed dude aside first' do
        expect { try }.to change { steps.first }.to([:aside, 'robin'])
      end
    end
  end

  describe '#name' do
    it('is the name given') { expect(sut.name).to eq('robin') }
  end

  describe '#folder' do
    it('is the folder of the dom') { expect(sut.folder).to eq(folder) }
  end

  describe '#taken?' do
    let(:taken) { true }

    it('is what the choice says') { expect(sut.taken?).to be(true) }
  end
end
