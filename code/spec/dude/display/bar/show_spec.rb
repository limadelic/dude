require_relative '../../../spec_helper'
require 'dude/display/bar'

describe Dude::Display::Bar::Show do
  include RR::DSL

  let(:state) { Object.new.tap { |s| stub(s).enabled { enabled } } }
  let(:snapshot) { Object.new }
  let(:runner) { Object.new }
  let(:input) { Object.new }
  let(:session) { Object.new }
  let(:line) { Object.new }
  let(:bar) { output("BAR\n").to_stdout }
  let(:none) { output("nothing to show for brain\n").to_stdout }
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

    context 'with no input' do
      before do
        stub(input).read { "\n" }
        mock(line).draw(%w[context models]) { 'BAR' }
      end

      it('draws the enabled pieces as one draw') { expect { show }.to bar }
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
    let(:stop) { raise_error(SystemExit, 'no bar yet for this session') }

    it('says whose bar') { expect { sut.run(%w[context]) }.to stop }

    context 'when it is the bar of dude' do
      let(:who) { 'dude' }
      let(:stop) { raise_error(SystemExit, 'no bar yet for dude') }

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
      mock(Dude::Display::Bar::Input).new { input }
      stub(input).read { json }
      mock(runner).new(json) { line }
      stub(line).run { :ran }
    end

    it('reads the input of the status line') { expect(sut.run([])).to eq :ran }
  end

  context 'with the default session' do
    let(:sut) do
      described_class.new(
        state, snapshot: snapshot, runner: runner, input: input
      )
    end

    before do
      mock(Dude::Display::Bar::Session).new { session }
      mock(runner).new('{}', window: 'win', log: 'log', models: 'mod') { line }
      stub(line).draw(%w[context]) { 'BAR' }
    end

    it('is the session of the bar') { expect { show('context') }.to bar }
  end
end
