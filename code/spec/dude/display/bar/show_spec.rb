require_relative '../../../spec_helper'
require 'dude/display/bar'

describe Dude::Display::Bar::Show do
  include RR::DSL

  let(:state) { Object.new }
  let(:snapshot) { Object.new }
  let(:runner) { Object.new }
  let(:input) { Object.new }
  let(:session) { Object.new }
  let(:line) { Object.new }
  let(:bar) { output("BAR\n").to_stdout }
  let(:none) { output("nothing to show for brain\n").to_stdout }
  let(:sut) do
    described_class.new(
      state, snapshot: snapshot, runner: runner, input: input,
      session: session
    )
  end
  let(:saved) do
    { 'input' => '{}', 'window' => 'win', 'log' => 'log', 'models' => 'mod' }
  end

  before do
    stub(session).id { 'sid' }
    stub(session).who { 'larry' }
    stub(snapshot).read('sid') { saved }
  end

  context 'with a saved bar' do
    before do
      mock(runner)
        .new('{}', window: 'win', log: 'log', models: 'mod') { line }
    end

    context 'with a piece, on or off' do
      before do
        dont_allow(state).enabled
        stub(line).draw(%w[models]) { 'BAR' }
        stub(line).draw(%w[context]) { '' }
      end

      it('draws it') { expect { sut.run(%w[models]) }.to bar }

      it('has none to show') { expect { sut.run(%w[context]) }.to none }
    end

    context 'with no input' do
      before do
        stub(input).read { "\n" }
        stub(state).enabled { %w[context models] }
        stub(line).draw(%w[context models]) { 'BAR' }
      end

      it('draws the enabled pieces') { expect { sut.run([]) }.to bar }
    end
  end

  context 'with the input of a status line' do
    before do
      stub(input).read { '{"a":1}' }
      mock(runner).new('{"a":1}') { line }
      stub(line).run { :ran }
    end

    it('runs the status line') { expect(sut.run([])).to eq :ran }
  end

  context 'with no saved bar' do
    let(:saved) { nil }
    let(:stop) { raise_error(SystemExit, 'no bar yet for larry') }

    it('says whose bar') { expect { sut.run(%w[context]) }.to stop }
  end
end
