require_relative '../../spec_helper'
require 'dude/bar/show'

module Dude
  class Bar
    describe Show do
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
      let(:shown) { 'context dir' }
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
        context 'with blank input' do
          before { mock(terminal).puts(shown) }

          it('prints the bar of the enabled pieces') { sut.run([]) }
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

          it 'aborts with no bar for this session' do
            expect_abort(missing) { sut.run([]) }
          end

          context 'when the session is the dude' do
            let(:who) { 'dude' }
            let(:missing) { 'no bar yet for dude' }

            it 'aborts with no bar for dude' do
              expect_abort(missing) { sut.run([]) }
            end
          end
        end
      end

      describe '#run with a piece' do
        context 'when the piece draws a line' do
          before do
            stub(drawn).draw(%w[dir]) { 'dir' }
            mock(terminal).puts('dir')
          end

          it('prints the line of the piece') { sut.run(%w[dir]) }
        end

        context 'when the piece draws nothing' do
          before do
            stub(drawn).draw(%w[context]) { '' }
            mock(terminal).puts('nothing to show for brain')
          end

          it('says nothing to show for the shown name of the piece') do
            sut.run(%w[context])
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

          before do
            mock(StatusLine).bar_snapshot { bars }
            mock(bars).read('sid') { saved }
            mock(terminal).puts(shown)
          end

          it('reads the saved bar from the snapshot class') { sut.run([]) }
        end

        context 'when the runner is left out' do
          let(:sut) do
            described_class.new(
              state, snapshot: bars, input: input, session: session
            )
          end

          before do
            mock(StatusLine).runner { runner }
            mock(runner).new(json, **kept) { drawn }
            mock(terminal).puts(shown)
          end

          it('draws with the runner class') { sut.run([]) }
        end

        context 'when the input is left out' do
          let(:sut) do
            described_class.new(
              state, snapshot: bars, runner: runner, session: session
            )
          end

          before do
            mock(Input).new { input }
            mock(terminal).puts(shown)
          end

          it('reads the input from the input class') { sut.run([]) }
        end

        context 'when the session is left out' do
          let(:sut) do
            described_class.new(
              state, snapshot: bars, input: input, runner: runner
            )
          end

          before do
            mock(Session).new { session }
            mock(terminal).puts(shown)
          end

          it('reads the session from the session class') { sut.run([]) }
        end
      end
    end
  end
end
