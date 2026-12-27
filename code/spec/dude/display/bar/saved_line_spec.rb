require_relative '../../../spec_helper'
require 'dude/display/bar/show'

describe Dude::Display::Bar::Show do
  include RR::DSL

  let(:sut) do
    described_class.new(
      state, snapshot: bars, input: input, session: session, runner: runner
    )
  end
  let(:state) { Object.new }
  let(:bars) { Object.new }
  let(:input) { Object.new }
  let(:session) { Object.new }
  let(:runner) { Object.new }
  let(:drawn) { Object.new }
  let(:fed) { Object.new }
  let(:json) { '{"session_id":"sid"}' }
  let(:typed) { "\n" }
  let(:saved) do
    {
      'input' => json, 'window' => '150000',
      'log' => 'log.json', 'models' => 'sonnet'
    }
  end
  let(:kept) { { window: '150000', log: 'log.json', models: 'sonnet' } }
  let(:who) { 'this session' }
  let(:shown) { "context dir\n" }
  let(:brain) { "nothing to show for brain\n" }
  let(:missing) { 'no bar yet for this session' }

  before do
    stub(state).enabled { %w[context dir] }
    stub(input).read { typed }
    stub(session).id { 'sid' }
    stub(session).who { who }
    stub(bars).read('sid') { saved }
    stub(runner).new(json, **kept) { drawn }
    stub(drawn).draw(%w[context dir]) { 'context dir' }
  end

  describe '#run with no words' do
    it 'prints the bar of the enabled pieces' do
      expect { sut.run([]) }.to output(shown).to_stdout
    end

    context 'with input that is not blank' do
      let(:typed) { json }

      before do
        mock(runner).new(json) { fed }
        stub(fed).run { 'ran' }
      end

      it 'runs the status line on the input' do
        expect(sut.run([])).to eq('ran')
      end
    end

    context 'with no bar saved for the session' do
      let(:saved) { nil }

      before { $stderr = StringIO.new }

      after { $stderr = STDERR }

      it 'aborts with no bar for this session' do
        expect { sut.run([]) }.to raise_error(SystemExit, missing)
      end

      context 'when the session is the dude' do
        let(:who) { 'dude' }
        let(:missing) { 'no bar yet for dude' }

        it 'aborts with no bar for dude' do
          expect { sut.run([]) }.to raise_error(SystemExit, missing)
        end
      end
    end
  end

  describe '#run with a piece' do
    context 'when the piece draws a line' do
      before { stub(drawn).draw(%w[dir]) { 'dir' } }

      it 'prints the line of the piece' do
        expect { sut.run(%w[dir]) }.to output("dir\n").to_stdout
      end
    end

    context 'when the piece draws nothing' do
      before { stub(drawn).draw(%w[context]) { '' } }

      it 'says nothing to show for the shown name of the piece' do
        expect { sut.run(%w[context]) }.to output(brain).to_stdout
      end
    end
  end

  describe '#new with a default' do
    context 'when the snapshot is left out' do
      let(:sut) do
        described_class.new(
          state, input: input, session: session, runner: runner
        )
      end

      before { mock(Dude::StatusLine::BarSnapshot).read('sid') { saved } }

      it 'reads the saved bar from the snapshot class' do
        expect { sut.run([]) }.to output(shown).to_stdout
      end
    end

    context 'when the runner is left out' do
      let(:sut) do
        described_class.new(
          state, snapshot: bars, input: input, session: session
        )
      end

      before { mock(Dude::StatusLine::Runner).new(json, **kept) { drawn } }

      it 'draws with the runner class' do
        expect { sut.run([]) }.to output(shown).to_stdout
      end
    end

    context 'when the input is left out' do
      let(:sut) do
        described_class.new(
          state, snapshot: bars, runner: runner, session: session
        )
      end

      before { mock(Dude::Display::Bar::Input).new { input } }

      it 'reads the input from the input class' do
        expect { sut.run([]) }.to output(shown).to_stdout
      end
    end

    context 'when the session is left out' do
      let(:sut) do
        described_class.new(state, snapshot: bars, input: input, runner: runner)
      end

      before { mock(Dude::Display::Bar::Session).new { session } }

      it 'reads the session from the session class' do
        expect { sut.run([]) }.to output(shown).to_stdout
      end
    end
  end
end
