require_relative '../../spec_helper'
require_relative '../../../lib/dude/silo/creation'

describe Dude::Silo::Creation do
  include RR::DSL

  let(:sut) { described_class.new(name, dom, registry) }
  let(:name) { 'robin' }
  let(:folder) { '/fixture/dom/fig' }
  let(:dom) { { 'name' => 'fig', 'path' => folder } }
  let(:home_path) { "#{folder}/.claude/silos/robin" }
  let(:registry) { Object.new }
  let(:roster) { {} }
  let(:removed) { [] }
  let(:rows) { [] }
  let(:home_exists) { false }
  let(:agents) { Object.new }
  let(:home) { Object.new }
  let(:start) { Object.new }
  let(:writer) { Object.new }
  let(:id) { '1f23195b-1111-4222-8333-444455556666' }
  let(:row) do
    { 'id' => id, 'dom' => 'fig', 'type' => 'solo', 'home' => home_path }
  end
  let(:calls) { [] }

  before do
    stub(registry).roster { roster }
    stub(registry).removed { removed }
    stub(Dude::Loops::Agents).new { agents }
    stub(agents).rows('--all') { rows }
    stub(File).exist?(home_path) { home_exists }
    stub(Dude::Silo::Home).new(folder, 'fig', name) { home }
    stub(home).path { home_path }
    stub(home).make { calls << :make }
    stub(home).discard
    stub(Dude::Silo::Start).new(name, folder, home_path) { start }
    stub(start).call do
      calls << :start
      id
    end
    stub(Dude::Silo::Roster).new { writer }
    stub(writer).add('silos', name, row) { calls << :add }
  end

  describe '#call' do
    it 'makes the home, starts the session, then adds the row' do
      sut.call
      expect(calls).to eq(%i[make start add])
    end

    it 'adds the row of the solo to the silos' do
      mock(writer).add('silos', name, row)
      sut.call
    end

    it 'prints the made name' do
      expect { sut.call }.to output("made: robin\n").to_stdout
    end

    context 'when the start fails' do
      before { stub(start).call { raise Dude::Silo::Start::Failed, 'no room' } }

      it 'discards the home' do
        mock(home).discard
        expect { sut.call }.to raise_error(SystemExit)
      end

      it 'prints the error of the start and exits 1' do
        expect do
          expect { sut.call }.to raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        end.to output("failed: no room\n").to_stdout
      end

      it 'writes no row' do
        dont_allow(writer).add
        expect { sut.call }.to raise_error(SystemExit)
      end
    end

    shared_examples 'a name that is there' do
      it 'prints that the name is there and exits 1' do
        expect do
          expect { sut.call }.to raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        end.to output("failed: robin is there already\n").to_stdout
      end

      it 'makes no home' do
        dont_allow(home).make
        expect { sut.call }.to raise_error(SystemExit)
      end

      it 'starts no session' do
        dont_allow(start).call
        expect { sut.call }.to raise_error(SystemExit)
      end

      it 'writes no row' do
        dont_allow(writer).add
        expect { sut.call }.to raise_error(SystemExit)
      end
    end

    context 'when silos.json has the name' do
      let(:roster) { { 'robin' => { 'id' => 'r1' } } }

      it_behaves_like 'a name that is there'
    end

    context 'when a live or stopped session has the name' do
      let(:rows) { [{ 'name' => 'robin' }] }

      it_behaves_like 'a name that is there'
    end

    context 'when the home folder exists' do
      let(:home_exists) { true }

      it_behaves_like 'a name that is there'
    end

    context 'when a removed silo has the name and no home folder' do
      let(:removed) { ['robin'] }

      it_behaves_like 'a name that is there'
    end
  end
end
