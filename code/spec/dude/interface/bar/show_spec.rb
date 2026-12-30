require_relative '../../../spec_helper'
require 'dude/interface/bar'

module Dude
  module Interface
    describe Bar::Show do
      let(:state) { Object.new.tap { |s| stub(s).enabled { enabled } } }
      let(:snapshot) { Object.new }
      let(:runner) { Object.new }
      let(:input) { Object.new }
      let(:session) { Object.new }
      let(:agents) { Object.new }
      let(:line) { Object.new }
      let(:who) { 'this session' }
      let(:enabled) { %w[context models] }
      let(:switch) { Object.new }
      let(:sut) do
        described_class.new(
          state, snapshot: snapshot, runner: runner, input: input,
          session: session, switch: switch
        )
      end
      let(:saved) do
        {
          'input' => '{}', 'window' => 'win',
          'log' => 'log', 'models' => 'mod'
        }
      end

      def show(*words)
        sut.run(words)
      rescue SystemExit => e
        raise "stopped: #{e.message}"
      end

      before do
        stub(session).id { 'sid' }
        stub(session).who { who }
        stub(snapshot).read('sid') { saved }
        stub(switch).on? { false }
      end

      context 'with a saved bar' do
        before do
          mock(runner)
            .new('{}', window: 'win', log: 'log', models: 'mod') { line }
        end

        context 'with something to show for the brain' do
          before do
            stub(line).draw(%w[context]) { 'BAR' }
            mock(Terminal).puts('BAR')
          end

          it('draws it') { show('context') }

          context 'when the brain is off' do
            let(:enabled) { %w[models] }

            it('draws it by its word') { show('context') }
          end
        end

        context 'with nothing to show for the brain' do
          before do
            stub(line).draw(%w[context]) { '' }
            mock(Terminal).puts('nothing to show for brain')
          end

          it('says so') { show('context') }
        end

        context 'with nothing to show for two pieces' do
          before do
            stub(line).draw(%w[models context]) { ' ' }
            mock(Terminal).puts('nothing to show for models brain')
          end

          it('says so for both') { show('models', 'context') }
        end

        context 'with no input' do
          before do
            stub(input).read { "\n" }
            mock(line).draw(%w[context models]) { 'BAR' }
            mock(Terminal).puts('BAR')
          end

          it('draws the enabled pieces as one draw') { show }
        end

        context 'with two pieces in the order typed' do
          before do
            stub(line).draw(%w[models context]) { 'BAR' }
            mock(Terminal).puts('BAR')
          end

          it('draws them in the order typed') { show('models', 'context') }
        end
      end

      context 'in a plain shell with a saved bar of dude and of lark' do
        before do
          stub(session).id { 'dude-sid' }
          stub(snapshot).read('dude-sid') { saved }
          dont_allow(snapshot).read('lark-sid')
          mock(runner)
            .new('{}', window: 'win', log: 'log', models: 'mod') { line }
          stub(line).draw(%w[context]) { 'BAR' }
          mock(Terminal).puts('BAR')
        end

        it('draws the bar of dude') { show('context') }
      end

      context 'with three pieces on' do
        let(:enabled) { %w[context sun moon models] }

        before do
          stub(input).read { "\n" }
          mock(runner)
            .new('{}', window: 'win', log: 'log', models: 'mod') { line }
          mock(line).draw(%w[context sun moon models]) { 'BAR' }
          mock(Terminal).puts('BAR')
        end

        it('draws the enabled pieces of the state') { show }
      end

      context 'with the input of a status line' do
        let(:json) { '{"session_id":"sid"}' }

        before do
          stub(input).read { json }
          mock(runner).new(json) { line }
          stub(line).run { :ran }
        end

        it('runs the status line') { expect(sut.run([])).to eq :ran }
      end

      context 'with no saved bar and the bar off' do
        let(:saved) { nil }
        let(:refusal) { 'the bar is off, put it on with: dude bar on' }

        it('says to put it on') do
          expect_abort(refusal) { sut.run(%w[context]) }
        end
      end

      context 'with no saved bar and the bar on' do
        let(:saved) { nil }

        let(:refusal) { "no bar yet for #{who}, it comes after the next turn" }

        before { stub(switch).on? { true } }

        it('says to wait') { expect_abort(refusal) { sut.run(%w[context]) } }

        context 'when it is the bar of dude' do
          let(:who) { 'dude' }

          it('says dude') { expect_abort(refusal) { sut.run(%w[context]) } }
        end
      end

      context 'with the default snapshot' do
        let(:sut) do
          described_class.new(
            state, runner: runner, input: input, session: session
          )
        end

        before do
          mock(StatusLine::BarSnapshot).read('sid') { saved }
          mock(runner)
            .new('{}', window: 'win', log: 'log', models: 'mod') { line }
          stub(line).draw(%w[context]) { 'BAR' }
          mock(Terminal).puts('BAR')
        end

        it('reads the bar of the session') { show('context') }
      end

      context 'with the default runner' do
        let(:sut) do
          described_class.new(
            state, snapshot: snapshot, input: input, session: session
          )
        end

        before do
          mock(StatusLine::Runner)
            .new('{}', window: 'win', log: 'log', models: 'mod') { line }
          stub(line).draw(%w[context]) { 'BAR' }
          mock(Terminal).puts('BAR')
        end

        it('draws with the runner') { show('context') }
      end

      context 'with the default input' do
        let(:json) { '{"session_id":"sid"}' }
        let(:sut) do
          described_class.new(
            state, snapshot: snapshot, runner: runner, session: session
          )
        end

        before do
          stub(Terminal).read { json }
          mock(runner).new(json) { line }
          stub(line).run { :ran }
        end

        it('reads the input of the status line') do
          expect(sut.run([])).to eq :ran
        end
      end

      context 'with the bar of a name' do
        let(:lark_input) do
          '{"context_window":{"used_percentage":75},' \
        '"rate_limits":{"five_hour":{"used_percentage":90}}}'
        end
        let(:sun_input) do
          '{"context_window":{"used_percentage":75},' \
        '"rate_limits":{"five_hour":{"used_percentage":41}}}'
        end
        let(:caller_input) do
          '{"rate_limits":{"five_hour":' \
        '{"used_percentage":41}}}'
        end
        let(:lark) { saved_of(lark_input) }

        def saved_of(input)
          {
            'input' => input, 'window' => 'win',
            'log' => 'log', 'models' => 'mod'
          }
        end

        let(:live_rows) { [{ 'name' => 'lark' }] }

        def named(name = 'lark')
          sut.named(name)
        end

        before do
          stub(session).of('lark') { 'lark-sid' }
          stub(snapshot).read('lark-sid') { lark }
          stub(Claude::Agents).new { agents }
          stub(agents).rows { live_rows }
          stub(line).draw(%w[context models]) { 'BAR' }
        end

        context 'with an off name' do
          before do
            dont_allow(session).of('fox')
            dont_allow(snapshot).read.with_any_args
          end

          it('refuses it') { expect_abort('fox is off') { named('fox') } }
        end

        context 'with a live name that has no bar yet' do
          let(:live_rows) { [{ 'name' => 'lark' }, { 'name' => 'owl' }] }
          let(:refusal) { 'the bar is off, put it on with: dude bar on' }

          before do
            stub(session).of('owl') { 'owl-sid' }
            stub(snapshot).read('owl-sid') { nil }
          end

          it('says the bar is off') { expect_abort(refusal) { named('owl') } }

          context 'with the bar on' do
            let(:refusal) { 'no bar yet for owl, it comes after the next turn' }

            before { stub(switch).on? { true } }

            it('says to wait') { expect_abort(refusal) { named('owl') } }
          end
        end

        context 'with the sun and moon of the caller' do
          let(:saved) { saved_of(caller_input) }

          before do
            mock(runner)
              .new(sun_input, window: 'win', log: 'log', models: 'mod') { line }
            mock(Terminal).puts('BAR')
          end

          it('draws the sun of the caller') { named }
        end

        context 'with no bar of the caller' do
          let(:saved) { nil }

          before do
            mock(runner)
              .new(
                lark_input, window: 'win', log: 'log', models: 'mod'
              ) { line }
            mock(Terminal).puts('BAR')
          end

          it('keeps the sun and moon of the name') { named }
        end

        context 'with no bar of the name' do
          let(:lark) { nil }
          let(:off_text) { 'the bar is off, put it on with: dude bar on' }

          it('says the bar is off') { expect_abort(off_text) { named } }
        end

        context 'with a caller bar that has no rate limits' do
          let(:saved) { saved_of('{}') }
          let(:no_sun) do
            '{"context_window":{"used_percentage":75},"rate_limits":null}'
          end

          before do
            mock(runner)
              .new(no_sun, window: 'win', log: 'log', models: 'mod') { line }
            mock(Terminal).puts('BAR')
          end

          it('draws no sun without rate limits') { named }
        end

        context 'with pieces of the name in the order typed' do
          let(:saved) { saved_of(caller_input) }

          before do
            mock(runner)
              .new(sun_input, window: 'win', log: 'log', models: 'mod') { line }
            stub(line).draw(%w[models context]) { 'BAR' }
            mock(Terminal).puts('BAR')
          end

          it('draws them in the order typed') do
            sut.named('lark', 'models', 'context')
          end
        end

        context 'with a piece of the name that draws nothing' do
          let(:saved) { saved_of(caller_input) }

          before do
            mock(runner)
              .new(sun_input, window: 'win', log: 'log', models: 'mod') { line }
            stub(line).draw(%w[context]) { '' }
            mock(Terminal).puts('nothing to show for brain')
          end

          it('says nothing to show for the brain') do
            sut.named('lark', 'context')
          end
        end

        context 'with pieces of the name that draw nothing but spaces' do
          let(:saved) { saved_of(caller_input) }

          before do
            mock(runner)
              .new(sun_input, window: 'win', log: 'log', models: 'mod') { line }
            stub(line).draw(%w[models context]) { ' ' }
            mock(Terminal).puts('nothing to show for models brain')
          end

          it('says nothing to show for both') do
            sut.named('lark', 'models', 'context')
          end
        end
      end

      context 'with the default session' do
        let(:sut) do
          described_class.new(
            state, snapshot: snapshot, runner: runner, input: input
          )
        end

        before do
          mock(Bar::Session).new { session }
          mock(runner)
            .new('{}', window: 'win', log: 'log', models: 'mod') { line }
          stub(line).draw(%w[context]) { 'BAR' }
          mock(Terminal).puts('BAR')
        end

        it('is the session of the bar') { show('context') }
      end
    end
  end
end
