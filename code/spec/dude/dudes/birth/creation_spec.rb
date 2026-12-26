require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/birth/creation'

describe Dude::Dudes::Birth::Creation do
  include RR::DSL

  let(:sut) { described_class.new(name, dom, registry, color) }
  let(:name) { 'robin' }
  let(:color) { nil }
  let(:dom_name) { 'fig' }
  let(:folder) { '/fixture/dom/fig' }
  let(:dom) { { 'name' => dom_name, 'path' => folder } }
  let(:home_path) { "#{folder}/.claude/silos/robin" }
  let(:registry) { Object.new }
  let(:roster) { {} }
  let(:removed) { [] }
  let(:rows) { [] }
  let(:home_exists) { false }
  let(:agents) { Object.new }
  let(:parked) { Object.new }
  let(:home) { Object.new }
  let(:start) { Object.new }
  let(:writer) { Object.new }
  let(:waiter) { Object.new }
  let(:mover) { Object.new }
  let(:sorter) { Object.new }
  let(:transcript) { true }
  let(:id) { '1f23195b-1111-4222-8333-444455556666' }
  let(:row) do
    { 'id' => id, 'dom' => dom_name, 'type' => 'solo', 'home' => home_path }
  end
  let(:calls) { [] }
  let(:unpainted) { Object.new }

  before do
    stub(registry).roster { roster }
    stub(registry).removed { removed }
    stub(registry).removed_rows { {} }
    stub(Dude::Loops::Agents).new { agents }
    stub(Dude::Dudes::Sleep::Parked).new { parked }
    stub(parked).read { {} }
    stub(agents).rows('--all') { rows }
    stub(File).exist?(home_path) { home_exists }
    stub(Dude::Dudes::Home).new(folder, dom_name, name) { home }
    stub(home).path { home_path }
    stub(home).make { calls << :make }
    stub(home).discard
    stub(Dude::Dudes::Birth::Start).new(name, folder, home_path) { start }
    stub(start).call do
      calls << :start
      id
    end
    stub(Dude::Dudes::Roster).new { writer }
    stub(writer).add('silos', name, row) { calls << :add }
    stub(writer).add('silos', name, row.merge('id' => nil)) { calls << :pre }
    stub(writer).drop('silos', name) { calls << :drop }
    stub(Dude::Dudes::Claude).run { calls << :run }
    stub(Dude::Dudes::Birth::TranscriptWait).new(id) { waiter }
    stub(waiter).call do
      calls << :wait
      transcript
    end
    stub(Dude::Dom::Jobs::Move).new(dom_name, name) { mover }
    stub(mover).call { calls << :move }
    stub(Dude::Dom::Jobs::Sort).new(dom_name) { sorter }
    stub(sorter).call { calls << :sort }
    stub(Dude::Dudes::Paint).new(id, nil) { unpainted }
    stub(unpainted).call do
      calls << :paint
      true
    end
  end

  describe '#call' do
    it 'makes the home, starts, adds the row, waits, moves and sorts' do
      sut.call
      expect(calls).to eq(%i[make pre start add wait move sort])
    end

    it 'adds the row of the solo to the dudes' do
      mock(writer).add('silos', name, row)
      sut.call
    end

    it 'moves the solo to its dom' do
      mock(Dude::Dom::Jobs::Move).new(dom_name, name) { mover }
      sut.call
    end

    it 'sorts the dom of the solo' do
      mock(Dude::Dom::Jobs::Sort).new(dom_name) { sorter }
      sut.call
    end

    it 'prints only the made name' do
      expect { sut.call }.to output("made: robin\n").to_stdout
    end

    context 'when the dom is a fork' do
      let(:dom_name) { 'fig ⑂ feat' }

      it 'moves and sorts the solo in the fork' do
        sut.call
        expect(calls).to eq(%i[make pre start add wait move sort])
      end
    end

    context 'when the transcript does not come in time' do
      let(:transcript) { false }

      it 'prints that there is no transcript and exits 1' do
        expect do
          expect { sut.call }.to raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        end.to output("failed: no transcript for robin\n").to_stdout
      end

      it 'discards the home' do
        mock(home).discard
        expect { sut.call }.to raise_error(SystemExit)
      end

      it 'drops the row' do
        mock(writer).drop('silos', name)
        expect { sut.call }.to raise_error(SystemExit)
      end

      it 'moves nothing' do
        dont_allow(Dude::Dom::Jobs::Move).new
        expect { sut.call }.to raise_error(SystemExit)
      end

      it 'sorts nothing' do
        dont_allow(Dude::Dom::Jobs::Sort).new
        expect { sut.call }.to raise_error(SystemExit)
      end
    end

    context 'when the start fails' do
      before { stub(start).call { raise Dude::Dudes::Birth::Start::Failed, 'no room' } }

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

      it 'drops the row' do
        mock(writer).drop('silos', name)
        expect { sut.call }.to raise_error(SystemExit)
      end

      it 'waits for nothing' do
        dont_allow(Dude::Dudes::Birth::TranscriptWait).new
        expect { sut.call }.to raise_error(SystemExit)
      end

      it 'moves nothing' do
        dont_allow(Dude::Dom::Jobs::Move).new
        expect { sut.call }.to raise_error(SystemExit)
      end
    end

    context 'when the human stops the start' do
      let(:listed) { [[], [], [{ 'id' => 'job9', 'name' => 'robin' }]] }

      before do
        stub(agents).rows('--all') { listed.shift }
        stub(start).call { raise Interrupt }
      end

      it 'prints that it was interrupted and exits 1' do
        expect do
          expect { sut.call }.to raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        end.to output("failed: interrupted\n").to_stdout
      end

      it 'stops and removes the new job' do
        mock(Dude::Dudes::Claude).run('stop', 'job9')
        mock(Dude::Dudes::Claude).run('rm', 'job9')
        expect { sut.call }.to raise_error(SystemExit)
      end

      it 'discards the home and drops the row' do
        mock(home).discard
        mock(writer).drop('silos', name)
        expect { sut.call }.to raise_error(SystemExit)
      end
    end

    context 'when the human says no to the trust prompt' do
      let(:refusal) { 'Workspace not trusted. Run `claude` once.' }

      before do
        stub(start).call { raise Dude::Dudes::Claude::Failed, refusal }
      end

      it 'prints the refusal and exits 1' do
        expect do
          expect { sut.call }.to raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        end.to output("failed: #{refusal}\n").to_stdout
      end

      it 'discards the home and drops the row' do
        mock(home).discard
        mock(writer).drop('silos', name)
        expect { sut.call }.to raise_error(SystemExit)
      end
    end

    context 'when the job starts but its id is not read' do
      let(:listed) { [[], [], [{ 'id' => 'job9', 'name' => 'robin' }]] }

      before do
        stub(agents).rows('--all') { listed.shift }
        stub(start).call { raise Dude::Dudes::Birth::Start::Failed, 'claude gave no job id' }
      end

      it 'stops and removes the new job' do
        mock(Dude::Dudes::Claude).run('stop', 'job9')
        mock(Dude::Dudes::Claude).run('rm', 'job9')
        expect { sut.call }.to raise_error(SystemExit)
      end
    end

    context 'when another session starts during the start' do
      let(:listed) do
        [
          [], [], [
            { 'id' => 'job9', 'name' => 'robin' },
            { 'id' => 'other', 'name' => 'walter' }
          ]
        ]
      end

      before do
        stub(agents).rows('--all') { listed.shift }
        stub(start).call { raise Interrupt }
      end

      it 'stops and removes only the job of the name' do
        mock(Dude::Dudes::Claude).run('stop', 'job9')
        mock(Dude::Dudes::Claude).run('rm', 'job9')
        expect { sut.call }.to raise_error(SystemExit)
      end

      it 'leaves the other session alone' do
        dont_allow(Dude::Dudes::Claude).run('stop', 'other')
        dont_allow(Dude::Dudes::Claude).run('rm', 'other')
        expect { sut.call }.to raise_error(SystemExit)
      end
    end

    context 'when the transcript does not come in time and the job is listed' do
      let(:transcript) { false }
      let(:listed) { [[], [], [{ 'id' => 'job9', 'name' => 'robin' }]] }

      before { stub(agents).rows('--all') { listed.shift } }

      it 'stops and removes the job id, never the session id' do
        mock(Dude::Dudes::Claude).run('stop', 'job9')
        mock(Dude::Dudes::Claude).run('rm', 'job9')
        dont_allow(Dude::Dudes::Claude).run('stop', id)
        expect { sut.call }.to raise_error(SystemExit)
      end

      it 'keeps the first error when claude is gone while it stops the job' do
        stub(Dude::Dudes::Claude).run('stop', 'job9') { raise Dude::Dudes::Claude::Missing }
        mock(home).discard
        mock(writer).drop('silos', name)
        expect { sut.call }.to raise_error(SystemExit)
      end
    end

    context 'when the job step raises an error that is not claude' do
      before { stub(start).call { raise JSON::ParserError, 'unexpected token' } }

      it 'discards the home, drops the row and fails with the error' do
        mock(home).discard
        mock(writer).drop('silos', name)
        expect { sut.call }.to raise_error(SystemExit)
      end
    end

    context 'when claude is not on the path' do
      before { stub(start).call { raise Dude::Dudes::Claude::Missing } }

      it 'discards the home and drops the row, then raises again' do
        mock(home).discard
        mock(writer).drop('silos', name)
        expect { sut.call }.to raise_error(Dude::Dudes::Claude::Missing)
      end
    end

    context 'when there is no color' do
      it 'paints nothing' do
        sut.call
        expect(calls).not_to include(:paint)
      end
    end

    context 'when there is a color' do
      let(:color) { 'orange' }
      let(:painter) { Object.new }
      let(:painted) { true }

      before do
        stub(Dude::Dudes::Paint).new(id, 'orange') { painter }
        stub(painter).call do
          calls << :paint
          painted
        end
      end

      it 'paints the solo before it is placed' do
        sut.call
        expect(calls).to eq(%i[make pre start add wait paint move sort])
      end

      it 'paints the session of the solo with the color' do
        mock(Dude::Dudes::Paint).new(id, 'orange') { painter }
        sut.call
      end

      it 'prints only the made name when the paint works' do
        expect { sut.call }.to output("made: robin\n").to_stdout
      end

      context 'when the paint fails' do
        let(:painted) { false }

        it 'prints that the paint failed and exits 1' do
          expect do
            expect { sut.call }.to raise_error(SystemExit) do |error|
              expect(error.status).to eq(1)
            end
          end.to output("failed: robin: no session\n").to_stdout
        end

        it 'moves nothing' do
          dont_allow(Dude::Dom::Jobs::Move).new
          expect { sut.call }.to raise_error(SystemExit)
        end

        it 'discards the home' do
          mock(home).discard
          expect { sut.call }.to raise_error(SystemExit)
        end

        it 'drops the row' do
          mock(writer).drop('silos', name)
          expect { sut.call }.to raise_error(SystemExit)
        end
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

    context 'when the roster has the name' do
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

    context 'when a removed dude has the name and no home folder' do
      let(:removed) { ['robin'] }
      let(:aside) { Object.new }

      before { stub(Dude::Dudes::Aside).new('robin', registry) { aside } }

      it 'sets the removed dude aside first' do
        mock(aside).call
        sut.call
      end
    end

    context 'when a removed dude has the name and another folder' do
      let(:old_home) { "#{folder}/robin-old" }
      let(:removed) { ['robin'] }
      let(:home_exists) { true }

      before do
        stub(registry).removed_rows { { 'robin' => { 'home' => old_home } } }
      end

      it_behaves_like 'a name that is there'
    end

    context 'when a removed dude has the name and its own folder' do
      let(:removed) { ['robin'] }
      let(:home_exists) { true }
      let(:aside) { Object.new }

      before do
        stub(registry).removed_rows { { 'robin' => { 'home' => home_path } } }
        stub(Dude::Dudes::Aside).new('robin', registry) { aside }
      end

      it 'sets the removed dude aside' do
        mock(aside).call
        sut.call
      end
    end
  end

  describe '#name, #folder and #taken?' do
    it 'names the dude with the name given' do
      expect(sut.name).to eq 'robin'
    end

    it 'takes the folder of the dom' do
      expect(sut.folder).to eq folder
    end

    context 'when the roster has the name' do
      let(:roster) { { 'robin' => { 'id' => 'r1' } } }

      it 'is taken' do
        expect(sut.taken?).to be_truthy
      end
    end
  end
end
