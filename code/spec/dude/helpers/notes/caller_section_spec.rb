require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/helpers/notes/caller_section'

module Dude
  module Helpers
    module Notes
      describe CallerSection do
        let(:sut) { described_class.new(%w[todo], registry) }
        let(:registry) { Object.new }
        let(:selection) { Object.new }
        let(:reader) { Object.new }
        let(:body) { Object.new }
        let(:session) { Object.new }
        let(:sessions) { Object.new }
        let(:resolver) { Object.new }
        let(:caller_name) { 'wren ⑂ sprig' }
        let(:named) { %w[@ wren ⑂ sprig todo] }
        let(:jobs) { [] }
        let(:painted) do
          "\e[38;2;0;0;0;48;2;22;163;74mwren ⑂ sprig\e[0m\n- call\n"
        end
        let(:ask) { "No local for moth: ask dude to add your row.\n" }
        let(:roster) do
          { 'wren ⑂ sprig' => { 'parent' => 'wren', 'fork' => 'sprig' } }
        end

        before do
          stub(Local).the_session { sessions }
          stub(sessions).current { session }
          stub(session).name { caller_name }
          stub(registry).roster { roster }
          stub(Job).reader { reader }
          stub(reader).call { jobs }
          stub(Selection).new(named, registry) { selection }
          stub(selection).dude_names { ['wren ⑂ sprig'] }
          stub(Local).the_resolver { resolver }
          stub(resolver).path_of('wren ⑂ sprig') do
            'wren ⑂ sprig.md'
          end
          stub(Local).body('wren ⑂ sprig.md', 'todo') { body }
          stub(body).lines { ["- call\n"] }
        end

        describe '#call' do
          context 'with no color' do
            before { mock(Terminal).puts("wren ⑂ sprig\n- call\n") }

            it('prints the caller and its section lines') { sut.call }
          end

          context 'when the caller has a color' do
            let(:jobs) { [{ sessionId: 'sid', color: 'green' }] }

            before do
              stub(Env).session { 'sid' }
              mock(Terminal).puts(painted)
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
    end
  end
end
