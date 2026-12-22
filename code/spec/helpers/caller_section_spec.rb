require_relative '../spec_helper'
require_relative '../../lib/dude/helpers/caller_section'

describe Dude::Helpers::CallerSection do
  include RR::DSL

  let(:sut) { described_class.new(words, registry) }
  let(:words) { %w[todo] }
  let(:registry) { Object.new }
  let(:selection) { Object.new }
  let(:roster) do
    {
      'wren' => { 'type' => 'solo' },
      'wren ⑂ sprig' => { 'parent' => 'wren', 'fork' => 'sprig' }
    }
  end
  let(:names) { ['wren ⑂ sprig'] }
  let(:sections) { { ['wren ⑂ sprig', 'todo'] => ["- call\n"] } }

  before do
    stub(registry).roster { roster }
    stub(Dude::Helpers::Selection).new(words, registry) { selection }
    stub(selection).silo_names { names }
    stub(Dude::Local::Resolver).new { |input, _| Struct.new(:path).new(input['name']) }
    stub(Dude::Local::Body).new { |path, verb| Struct.new(:lines).new(sections.fetch([path, verb], [])) }
  end

  describe '#call' do
    context 'when no filter is given' do
      let(:session) { Object.new }
      let(:caller_name) { 'wren ⑂ sprig' }

      before do
        stub(ENV).[]('CLAUDE_CODE_SESSION_ID') { 'sid' }
        stub(Dude::Local::Session).new { session }
        stub(session).name { caller_name }
        stub(Dude::Helpers::Selection).new(%w[silo wren ⑂ sprig todo], registry) { selection }
        stub(Dude::Silo::Paint).job_of('sid') { nil }
      end

      it 'prints the caller and its section lines' do
        expect { sut.call }.to output("wren ⑂ sprig\n- call\n").to_stdout
      end

      context 'when the caller has a color' do
        before do
          stub(Dude::Silo::Paint).job_of('sid') { { sessionId: 'sid', color: 'green' } }
        end

        it 'paints the name line in the caller color' do
          expect { sut.call }.to output(
            "\e[30;42mwren ⑂ sprig\e[0m\n- call\n"
          ).to_stdout
        end
      end

      context 'when there is no session' do
        let(:caller_name) { nil }

        it 'aborts with failed no session' do
          expect_abort("failed: no session\n") { sut.call }
        end
      end

      context 'when the caller has no row' do
        let(:caller_name) { 'moth' }

        it 'aborts with the ask for a row' do
          expect_abort(
            "No local for moth: ask silo to add your row.\n"
          ) { sut.call }
        end
      end
    end
  end
end
