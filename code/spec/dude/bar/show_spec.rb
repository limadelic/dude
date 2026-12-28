require_relative '../../spec_helper'
require 'dude/bar'

describe Dude::Bar::Show do
  include RR::DSL

  let(:state) { Object.new.tap { |s| stub(s).enabled { enabled } } }
  let(:snapshot) { Object.new }
  let(:runner) { Object.new }
  let(:input) { Object.new }
  let(:session) { Object.new }
  let(:agents) { Object.new }
  let(:line) { Object.new }
  let(:bar) { output("BAR\n").to_stdout }
  let(:none) { output("nothing to show for brain\n").to_stdout }
  let(:none_pair) { output("nothing to show for models brain\n").to_stdout }
  let(:who) { 'this session' }
  let(:enabled) { %w[context models] }
  let(:sut) do
    described_class.new(
      state, snapshot: snapshot, runner: runner, input: input,
      session: session
    )
  end
  let(:saved) do
    { 'input' => '{}', 'window' => 'win', 'log' => 'log', 'models' => 'mod' }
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
  end

  context 'with a saved bar' do
    before do
      mock(runner)
        .new('{}', window: 'win', log: 'log', models: 'mod') { line }
    end

    context 'with something to show for the brain' do
      before { stub(line).draw(%w[context]) { 'BAR' } }

      it('draws it') { expect { show('context') }.to bar }

      context 'when the brain is off' do
        let(:enabled) { %w[models] }

        it('draws it by its word') { expect { show('context') }.to bar }
      end
    end

    context 'with nothing to show for the brain' do
      before { stub(line).draw(%w[context]) { '' } }

      it('says so') { expect { show('context') }.to none }
    end

    context 'with nothing to show for two pieces' do
      let(:pair) { show('models', 'context') }

      before { stub(line).draw(%w[models context]) { ' ' } }

      it('says so for both') { expect { pair }.to none_pair }
    end

    context 'with no input' do
      before do
        stub(input).read { "\n" }
        mock(line).draw(%w[context models]) { 'BAR' }
      end

      it('draws the enabled pieces as one draw') { expect { show }.to bar }
    end

    context 'with two pieces in the order typed' do
      let(:typed_order) { show('models', 'context') }

      before { stub(line).draw(%w[models context]) { 'BAR' } }

      it('draws them in the order typed') { expect { typed_order }.to bar }
    end
  end

  context 'in a plain shell with a saved bar of dude and of lark' do
    before do
      stub(session).id { 'dude-sid' }
      stub(snapshot).read('dude-sid') { saved }
      dont_allow(snapshot).read('lark-sid')
      mock(runner).new('{}', window: 'win', log: 'log', models: 'mod') { line }
      stub(line).draw(%w[context]) { 'BAR' }
    end

    it('draws the bar of dude') do
      expect { show('context') }.to bar
    end
  end

  context 'with three pieces on' do
    let(:enabled) { %w[context usage models] }

    before do
      stub(input).read { "\n" }
      mock(runner).new('{}', window: 'win', log: 'log', models: 'mod') { line }
      mock(line).draw(%w[context usage models]) { 'BAR' }
    end

    it('draws the enabled pieces of the state') { expect { show }.to bar }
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

  context 'with no saved bar' do
    let(:saved) { nil }
    let(:stop) do
      raise_error(SystemExit, 'failed: no bar yet for this session')
    end

    it('says whose bar') { expect { sut.run(%w[context]) }.to stop }

    context 'when it is the bar of dude' do
      let(:who) { 'dude' }
      let(:stop) { raise_error(SystemExit, 'failed: no bar yet for dude') }

      it('says dude') { expect { sut.run(%w[context]) }.to stop }
    end
  end

  context 'with the default snapshot' do
    let(:sut) do
      described_class.new(state, runner: runner, input: input, session: session)
    end

    before do
      mock(Dude::StatusLine::BarSnapshot).read('sid') { saved }
      mock(runner).new('{}', window: 'win', log: 'log', models: 'mod') { line }
      stub(line).draw(%w[context]) { 'BAR' }
    end

    it('reads the bar of the session') { expect { show('context') }.to bar }
  end

  context 'with the default runner' do
    let(:sut) do
      described_class.new(
        state, snapshot: snapshot, input: input, session: session
      )
    end

    before do
      mock(Dude::StatusLine::Runner)
        .new('{}', window: 'win', log: 'log', models: 'mod') { line }
      stub(line).draw(%w[context]) { 'BAR' }
    end

    it('draws with the runner') { expect { show('context') }.to bar }
  end

  context 'with the default input' do
    let(:json) { '{"session_id":"sid"}' }
    let(:sut) do
      described_class.new(
        state, snapshot: snapshot, runner: runner, session: session
      )
    end

    before do
      mock(Dude::Bar::Input).new { input }
      stub(input).read { json }
      mock(runner).new(json) { line }
      stub(line).run { :ran }
    end

    it('reads the input of the status line') { expect(sut.run([])).to eq :ran }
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
      { 'input' => input, 'window' => 'win', 'log' => 'log', 'models' => 'mod' }
    end

    let(:live_rows) { [{ 'name' => 'lark' }] }

    def named(name = 'lark')
      sut.named(name)
    rescue SystemExit => e
      e.message
    end

    before do
      stub(session).of('lark') { 'lark-sid' }
      stub(snapshot).read('lark-sid') { lark }
      stub(Dude::Loops::Agents).new { agents }
      stub(agents).rows { live_rows }
      stub(line).draw(%w[context models]) { 'BAR' }
    end

    context 'with an off name' do
      before do
        dont_allow(session).of('fox')
        dont_allow(snapshot).read.with_any_args
      end

      it('refuses it') { expect(named('fox')).to eq 'failed: fox is off' }
    end

    context 'with a live name that has no bar yet' do
      let(:live_rows) { [{ 'name' => 'lark' }, { 'name' => 'owl' }] }
      let(:refusal) { 'failed: no bar yet for owl' }

      before do
        stub(session).of('owl') { 'owl-sid' }
        stub(snapshot).read('owl-sid') { nil }
      end

      it('says no bar yet') { expect(named('owl')).to eq refusal }
    end

    context 'with the sun and moon of the caller' do
      let(:saved) { saved_of(caller_input) }

      before do
        mock(runner)
          .new(sun_input, window: 'win', log: 'log', models: 'mod') { line }
      end

      it('draws the sun of the caller') { expect { named }.to bar }
    end

    context 'with no bar of the caller' do
      let(:saved) { nil }

      before do
        mock(runner)
          .new(lark_input, window: 'win', log: 'log', models: 'mod') { line }
      end

      it('keeps the sun and moon of the name') { expect { named }.to bar }
    end

    context 'with no bar of the name' do
      let(:lark) { nil }

      it('says whose bar') { expect(named).to eq 'failed: no bar yet for lark' }
    end

    context 'with a caller bar that has no rate limits' do
      let(:saved) { saved_of('{}') }
      let(:no_sun) do
        '{"context_window":{"used_percentage":75},"rate_limits":null}'
      end

      before do
        mock(runner)
          .new(no_sun, window: 'win', log: 'log', models: 'mod') { line }
      end

      it('draws no sun without rate limits') { expect { named }.to bar }
    end

    context 'with pieces of the name in the order typed' do
      let(:saved) { saved_of(caller_input) }

      before do
        mock(runner)
          .new(sun_input, window: 'win', log: 'log', models: 'mod') { line }
        stub(line).draw(%w[models context]) { 'BAR' }
      end

      it('draws them in the order typed') do
        expect { sut.named('lark', 'models', 'context') }.to bar
      end
    end

    context 'with a piece of the name that draws nothing' do
      let(:saved) { saved_of(caller_input) }
      let(:piece) { sut.named('lark', 'context') }

      before do
        mock(runner)
          .new(sun_input, window: 'win', log: 'log', models: 'mod') { line }
        stub(line).draw(%w[context]) { '' }
      end

      it('says nothing to show for the brain') { expect { piece }.to none }
    end

    context 'with pieces of the name that draw nothing but spaces' do
      let(:saved) { saved_of(caller_input) }
      let(:pair) { sut.named('lark', 'models', 'context') }

      before do
        mock(runner)
          .new(sun_input, window: 'win', log: 'log', models: 'mod') { line }
        stub(line).draw(%w[models context]) { ' ' }
      end

      it('says nothing to show for both') { expect { pair }.to none_pair }
    end
  end

  context 'with the default session' do
    let(:sut) do
      described_class.new(
        state, snapshot: snapshot, runner: runner, input: input
      )
    end

    before do
      mock(Dude::Bar::Session).new { session }
      mock(runner).new('{}', window: 'win', log: 'log', models: 'mod') { line }
      stub(line).draw(%w[context]) { 'BAR' }
    end

    it('is the session of the bar') { expect { show('context') }.to bar }
  end
end
