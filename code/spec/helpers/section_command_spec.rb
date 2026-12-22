require_relative '../spec_helper'
require_relative '../../lib/dude/helpers/section_command'

describe Dude::Helpers::SectionCommand do
  include RR::DSL

  let(:sut) { described_class.new(words, registry) }
  let(:words) { %w[silos todo] }
  let(:registry) { Object.new }
  let(:selection) { Object.new }
  let(:roster) do
    {
      'wren' => { 'type' => 'solo' },
      'wren ⑂ sprig' => { 'parent' => 'wren', 'fork' => 'sprig' },
      'oak' => { 'type' => 'core' }
    }
  end
  let(:names) { roster.keys }
  let(:sections) do
    {
      ['wren', 'todo'] => ["- water\n"],
      ['wren ⑂ sprig', 'todo'] => ["- call\n"],
      ['oak', 'todo'] => ["- rake\n"]
    }
  end

  before do
    stub(registry).roster { roster }
    stub(Dude::Helpers::Selection).new(words, registry) { selection }
    stub(selection).silo_names { names }
    stub(Dude::Local::Resolver).new { |input, _| Struct.new(:path).new(input['name']) }
    stub(Dude::Local::Body).new { |path, verb| Struct.new(:lines).new(sections.fetch([path, verb], [])) }
  end

  describe '#call' do
    it 'prints the name and the section lines of each silo with a section' do
      expect { sut.call }.to output(
        "wren\n- water\nwren ⑂ sprig\n- call\noak\n- rake\n"
      ).to_stdout
    end

    context 'when a fork is named alone' do
      let(:words) { %w[silo wren ⑂ sprig todo] }
      let(:names) { ['wren ⑂ sprig'] }

      it 'prints the name and the section lines of the fork itself' do
        expect { sut.call }.to output("wren ⑂ sprig\n- call\n").to_stdout
      end
    end

    context 'when a filter is given and the caller has a color' do
      let(:words) { %w[silo wren ⑂ sprig todo] }
      let(:names) { ['wren ⑂ sprig'] }

      before do
        stub(ENV).[]('CLAUDE_CODE_SESSION_ID') { 'sid' }
        stub(Dude::Silo::Paint).job_of('sid') { { sessionId: 'sid', color: 'green' } }
      end

      it 'prints the name line plain' do
        expect { sut.call }.to output("wren ⑂ sprig\n- call\n").to_stdout
      end
    end

    context 'when the verb is rules' do
      let(:words) { %w[silos rules] }
      let(:names) { ['wren'] }
      let(:sections) { { ['wren', 'rules'] => ["- rule\n"] } }

      it 'prints the lines of the rules section' do
        expect { sut.call }.to output("wren\n- rule\n").to_stdout
      end
    end

    context 'when the silo has no section lines' do
      let(:names) { ['wren'] }
      let(:sections) { { ['wren', 'todo'] => [] } }

      it 'prints nothing' do
        expect { sut.call }.to output('').to_stdout
      end
    end

    context 'when no filter is given' do
      let(:words) { %w[todo] }
      let(:session) { Object.new }
      let(:caller_name) { 'wren ⑂ sprig' }
      let(:selection) { Object.new }
      let(:names) { ['wren ⑂ sprig'] }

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
