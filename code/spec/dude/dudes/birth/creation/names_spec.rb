require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/birth/creation'

describe Dude::Dudes::Birth::Creation do
  include RR::DSL

  let(:sut) { described_class.new(nil, dom, registry, nil) }
  let(:dom) { { 'name' => 'fig', 'path' => '/fixture/dom/fig' } }
  let(:registry) { Object.new }
  let(:roster) { {} }
  let(:removed) { [] }
  let(:rows) { [] }
  let(:agents) { Object.new }
  let(:parked) { Object.new }
  let(:home) { Object.new }
  let(:start) { Object.new }
  let(:writer) { Object.new }
  let(:waiter) { Object.new }
  let(:aside) { Object.new }
  let(:calls) { [] }
  let(:id) { '1f23195b-1111-4222-8333-444455556666' }

  before do
    stub(registry).roster { roster }
    stub(registry).removed { removed }
    stub(registry).removed_rows { {} }
    stub(Dude::Loops::Agents).new { agents }
    stub(agents).rows('--all') { rows }
    stub(Dude::Dudes::Sleep::Parked).new { parked }
    stub(parked).read { {} }
    stub(Dude::Dudes::Home).new(anything, anything, anything) { home }
    stub(home).path { '/nowhere' }
    stub(home).make
    stub(home).discard
    stub(Dude::Dudes::Birth::Start).new(anything, anything, anything) { start }
    stub(start).call { id }
    stub(Dude::Dudes::Roster).new { writer }
    stub(writer).add(anything, anything, anything)
    stub(writer).drop(anything, anything)
    stub(Dude::Dudes::Claude).run
    stub(Dude::Dudes::Birth::TranscriptWait).new(id) { waiter }
    stub(waiter).call { true }
    stub(Dude::Dom::Jobs::Move).new(anything, anything) do
      Object.new.tap { |m| stub(m).call }
    end
    stub(Dude::Dom::Jobs::Sort).new(anything) do
      Object.new.tap { |s| stub(s).call }
    end
    stub(Dude::Dudes::Aside).new(anything, registry) { aside }
    stub(aside).call { calls << :aside }
  end

  def call_sut
    sut.call
  rescue SystemExit
    nil
  end

  describe 'the default name' do
    context 'when the default name in other letters is on' do
      let(:roster) { { 'Dude' => {} } }

      it 'takes the next free number' do
        expect { call_sut }.to output("made: dude1\n").to_stdout
      end
    end

    context 'when the default name in other letters is removed and not held' do
      let(:removed) { ['Dude'] }

      it 'takes the default name and sets the removed one aside' do
        expect { call_sut }.to output("made: dude\n").to_stdout
        expect(calls).to eq([:aside])
      end
    end

    context 'when the default name in other letters is removed and held' do
      let(:removed) { ['Dude'] }
      let(:job) do
        {
          'id' => 'j1', 'name' => 'Dude', 'sessionId' => 'other',
          'state' => 'running'
        }
      end
      let(:rows) { [job] }

      it 'takes the next free number' do
        expect { call_sut }.to output("made: dude1\n").to_stdout
      end
    end
  end

  describe 'a name in other letters' do
    let(:name) { 'OTTER' }
    let(:sut) { described_class.new(name, dom, registry, nil) }

    context 'when the removed otter is in the other letters' do
      let(:removed) { ['otter'] }

      it 'sets the removed otter aside and makes OTTER' do
        expect { call_sut }.to output("made: OTTER\n").to_stdout
        expect(calls).to eq([:aside])
      end
    end

    context 'when the otter in other letters is on' do
      let(:roster) { { 'otter' => {} } }

      it 'fails and makes nothing' do
        dont_allow(Dude::Dudes::Home).new(anything, anything, anything)
        dont_allow(Dude::Dudes::Birth::Start).new(anything, anything, anything)
        dont_allow(writer).add(anything, anything, anything)
        expect do
          expect { sut.call }.to raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        end.to output("failed: otter is there already\n").to_stdout
      end
    end
  end
end
