require_relative '../../spec_helper'
require_relative '../../../lib/dude/helpers/notes/caller_section'

describe Dude::Helpers::Notes::CallerSection do
  include RR::DSL

  let(:sut) { described_class.new(%w[todo], registry) }
  let(:registry) { Object.new }
  let(:selection) { Object.new }
  let(:reader) { Object.new }
  let(:body) { Object.new }
  let(:session) { Object.new }
  let(:caller_name) { 'wren ⑂ sprig' }
  let(:named) { %w[@ wren ⑂ sprig todo] }
  let(:jobs) { [] }
  let(:painted) { "\e[38;2;0;0;0;48;2;22;163;74mwren ⑂ sprig\e[0m\n- call\n" }
  let(:ask) { "No local for moth: ask dude to add your row.\n" }
  let(:roster) do
    { 'wren ⑂ sprig' => { 'parent' => 'wren', 'fork' => 'sprig' } }
  end

  before do
    stub(Dude::Local::Session).current { session }
    stub(session).name { caller_name }
    stub(registry).roster { roster }
    stub(Dude::Job::Reader).new { reader }
    stub(reader).call { jobs }
    stub(Dude::Helpers::Selection).new(named, registry) { selection }
    stub(selection).dude_names { ['wren ⑂ sprig'] }
    stub(Dude::Local::Resolver).path_of('wren ⑂ sprig') { 'wren ⑂ sprig.md' }
    stub(Dude::Local::Body).new('wren ⑂ sprig.md', 'todo') { body }
    stub(body).lines { ["- call\n"] }
  end

  describe '#call' do
    context 'with no color' do
      before { mock(terminal).puts("wren ⑂ sprig\n- call\n") }

      it('prints the caller and its section lines') { sut.call }
    end

    context 'when the caller has a color' do
      let(:jobs) { [{ sessionId: 'sid', color: 'green' }] }

      before do
        stub(ENV).[]('CLAUDE_CODE_SESSION_ID') { 'sid' }
        mock(terminal).puts(painted)
      end

      it('paints the name line in the caller color') { sut.call }
    end

    context 'when there is no session' do
      let(:caller_name) { nil }
      let(:refusal) do
        "run this in a dude's session, with ! in front\n"
      end

      it 'aborts with the session refusal' do
        expect_abort(refusal) { sut.call }
      end
    end

    context 'when the caller has no row' do
      let(:caller_name) { 'moth' }

      it 'aborts with the ask for a row' do
        expect_abort(ask) { sut.call }
      end
    end
  end
end
