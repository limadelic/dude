require_relative '../../spec_helper'
require_relative '../../../lib/dude/minion'

module Dude
  describe Minion::Rule do
    let(:desk) { Object.new }
    let(:own) { Object.new }
    let(:gate) { Object.new }
    let(:talk_reason) { nil }
    let(:name) { 'reed' }
    let(:tool) { 'Bash' }
    let(:input) { {} }
    let(:data) {
      { 'session_id' => 'sid', 'tool_name' => tool, 'tool_input' => input }
    }
    let(:factory) { Object.new }
    let(:rule) { described_class.new(desk, definitions: factory) }
    let(:reason) { rule.reason(data) }

    before do
      stub(desk).name('sid') { name }
      stub(Minion::Own).new('reed') { own }
      stub(own).local? { false }
      stub(desk).pictures { [] }
      stub(desk).cards { nil }
      stub(Dudes::Talk::Address).call('dune.sage') { 'dune.sage' }
      stub(Dudes::Talk::Gate).new('reed', 'dune.sage', 'hi') { gate }
      stub(gate).reason { talk_reason }
    end

    it('sends the minion') { expect(reason).to eq 'send the minion' }

    context 'with a Bash of the dude named dude' do
      let(:name) { 'dude' }

      before { stub(Minion::Own).new('dude') { own } }

      it('sends the minion') { expect(reason).to eq 'send the minion' }
    end

    context 'with a Bash of the dude named bay.reed' do
      let(:name) { 'bay.reed' }

      before { stub(Minion::Own).new('bay.reed') { own } }

      it('sends the minion') { expect(reason).to eq 'send the minion' }
    end

    context 'with card work of a dude that is not the owner' do
      let(:tool) { 'Bash' }
      let(:input) { { 'command' => 'gh issue list' } }

      before { stub(desk).cards { 'robin' } }

      it('sends it to the owner') do
        expect(reason).to eq 'cards are for @robin, type dude robin WORDS'
      end
    end

    context 'with a CronCreate the human did not ask for' do
      let(:tool) { 'CronCreate' }
      let(:input) { { 'prompt' => 'rake the sand' } }
      let(:loop_refusal) do
        'only the human changes a loop, they type /loop or dude loops rm N'
      end

      it('refuses the loop') { expect(reason).to eq loop_refusal }
    end

    context 'when no dude has the session' do
      let(:name) { nil }

      it('is silent') { expect(reason).to be_nil }

      context 'with a CronCreate' do
        let(:tool) { 'CronCreate' }
        let(:input) { { 'prompt' => 'rake the sand' } }

        it('is silent') { expect(reason).to be_nil }
      end
    end

    context 'with SendMessage' do
      let(:tool) { 'SendMessage' }
      let(:input) { { 'to' => 'dune.sage', 'message' => 'hi' } }

      it('is silent when the talk passes') { expect(reason).to be_nil }

      context 'with content and no message' do
        let(:input) { { 'to' => 'dune.sage', 'content' => 'hi' } }

        it('reads the content') { expect(reason).to be_nil }
      end

      context 'when the talk is refused' do
        let(:talk_reason) { 'only dew talks to sage, send it to dew' }

        it('fails the talk') { expect(reason).to eq "#{talk_reason}" }
      end
    end

    context 'with its own local' do
      let(:tool) { 'Edit' }

      before do
        mock(Minion::Own).new('reed') { own }
        stub(own).local?('Edit', input) { true }
      end

      it('is silent') { expect(reason).to be_nil }
    end

    context 'with a Read' do
      let(:tool) { 'Read' }
      let(:path) { Object.new }
      let(:free) { true }
      let(:input) { { 'file_path' => 'x.md' } }

      before do
        data['cwd'] = '/work'
        mock(Minion::Path).new('x.md', '/work') { path }
        stub(path).free? { free }
      end

      it('is silent for a free path') { expect(reason).to be_nil }

      context 'with another path' do
        let(:free) { false }

        it('asks for less') { expect(reason).to match(/only what you need/) }
      end
    end

    context 'with a Read of a picture' do
      let(:tool) { 'Read' }
      let(:pic) { Object.new }
      let(:input) { { 'file_path' => 'x.png' } }
      let(:pictures) { ['reed'] }
      let(:picture) { true }

      before do
        data['cwd'] = '/work'
        stub(desk).pictures { pictures }
        stub(Minion::Path).new('x.png', '/work') { pic }
        stub(pic).free? { false }
        stub(pic).picture? { picture }
      end

      it('is silent for a dude of the pictures') { expect(reason).to be_nil }

      context 'with a dude that is not of the pictures' do
        let(:pictures) { ['hare'] }

        it('asks for less') { expect(reason).to match(/only what you need/) }
      end

      context 'with a file that is no picture' do
        let(:picture) { false }

        it('asks for less') { expect(reason).to match(/only what you need/) }
      end
    end

    context 'with a Bash of a picture' do
      let(:tool) { 'Bash' }
      let(:input) { { 'command' => 'cat x.png' } }

      before { stub(desk).pictures { ['reed'] } }

      it('sends the minion') { expect(reason).to eq 'send the minion' }
    end

    context 'with an Agent of a dude' do
      let(:tool) { 'Agent' }
      let(:definitions) { Object.new }
      let(:text) { "---\nmodel: haiku\n---\n" }
      let(:input) { { 'prompt' => 'cut it', 'model' => 'haiku' } }
      let(:same) { Minion::Bash::Again::SAME }

      def refused
        { type: 'tool_result', content: 'time is up:', is_error: true }
      end

      def stopped = [[JSON.generate(message: { content: [refused] })]]

      let(:jobs) { stopped }
      let(:reason) { dude; rule.reason(data) }

      def dude
        data.merge!('transcript_path' => '/t.jsonl', 'cwd' => '/work')
        stub(desk).jobs('/t.jsonl', 'cut it') { jobs }
        stub(desk).home { '/h' }
        stub(factory).new('/h', '/work') { definitions }
        stub(definitions).text(nil) { text }
      end

      it('refuses it') { expect(reason).to eq same }

      context 'with no stopped job' do
        let(:jobs) { [] }

        it('is silent') { expect(reason).to be_nil }
      end
    end

    context 'with an Agent' do
      let(:tool) { 'Agent' }
      let(:definitions) { Object.new }
      let(:text) { "---\nmodel: haiku\n---\n" }
      let(:input) { { 'subagent_type' => 'scout' } }

      before do
        data['cwd'] = '/work'
        stub(desk).home { '/h' }
        stub(factory).new('/h', '/work') { definitions }
        stub(desk).jobs(nil, nil) { [] }
        mock(definitions).text('scout') { text }
      end

      it('is silent with a file on haiku') { expect(reason).to be_nil }

      context 'with an owner in its file' do
        let(:text) { "- @reed: keeps the keys\n" }
        let(:input) { { 'subagent_type' => 'scout', 'model' => 'haiku' } }

        it('asks for the owner') { expect(reason).to match(/one of @reed/) }
      end

      context 'with no file' do
        let(:text) { '' }

        it('asks for haiku') { expect(reason).to match(/with model haiku/) }
      end
    end

    context 'with a PermissionRequest of a minion' do
      let(:prompt) do
        'no prompt for a minion: use one plain command per call, ' \
          'or report it to your owner'
      end

      before do
        data.merge!(
          'hook_event_name' => 'PermissionRequest', 'agent_id' => 'a1'
        )
      end

      it('denies the prompt') { expect(reason).to eq prompt }

      context 'when no dude has the session' do
        let(:name) { nil }

        it('is silent') { expect(reason).to be_nil }
      end
    end

    context 'with a PermissionRequest of a dude' do
      before { data['hook_event_name'] = 'PermissionRequest' }

      it('is silent') { expect(reason).to be_nil }
    end

    context 'with a JSON array' do
      let(:rule) { described_class.new(desk) }

      it 'raises TypeError' do
        expect { rule.reason([]) }.to raise_error(TypeError)
      end
    end

    context 'when it is a minion' do
      let(:row) { '{"timestamp":"2020-01-01T00:00:00Z"}' }
      let(:log) { [row] }

      let(:limit) { 5 }

      before do
        data.merge!('agent_id' => 'a1', 'transcript_path' => '/t.jsonl')
        stub(desk).log('/t.jsonl', 'a1') { log }
        stub(desk).limit('reed') { limit }
      end

      it('stops an old one') do
        expect(reason).to match(/\Atime is up: one Read/)
      end

      context 'with a limit of 1 minute' do
        let(:limit) { 1 }
        let(:row) { %({"timestamp":"#{(Time.now - 120).iso8601}"}) }

        it('stops a minion past it') do
          expect(reason).to match(/\Atime is up/)
        end
      end

      context 'with a limit of 10 minutes' do
        let(:limit) { 10 }
        let(:row) { %({"timestamp":"#{(Time.now - 120).iso8601}"}) }

        it('is silent within it') { expect(reason).to be_nil }
      end

      context 'with a limit of 10 minutes past 6 minutes' do
        let(:limit) { 10 }
        let(:row) { %({"timestamp":"#{(Time.now - 360).iso8601}"}) }

        it('is silent within it') { expect(reason).to be_nil }
      end

      context 'with a Read after the time is up' do
        let(:tool) { 'Read' }
        let(:limit) { 1 }
        let(:row) { %({"timestamp":"#{(Time.now - 120).iso8601}"}) }
        let(:one) { /\Atime is up: one Read/ }
        let(:id) { 'b' }
        let(:reason) { data['tool_use_id'] = id; rule.reason(data) }

        def logged(id)
          block = { type: 'tool_use', id: id, name: 'Read' }
          now = Time.now.iso8601
          JSON.generate(timestamp: now, message: { content: [block] })
        end

        it('lets the first one go') { expect(reason).to be_nil }

        context 'with a read logged after the time' do
          let(:log) { [row, logged('a')] }

          it('stops it') { expect(reason).to match(one) }
        end
      end

      context 'with a Bash in the background' do
        let(:tool) { 'Bash' }
        let(:input) { { 'run_in_background' => true } }
        let(:row) { %({"timestamp":"#{Time.now.iso8601}"}) }

        it('asks for the foreground') do
          expect(reason).to match(/\Ano shell in the background/)
        end
      end

      context 'with SendMessage' do
        let(:tool) { 'SendMessage' }
        let(:input) { { 'to' => 'dune.sage', 'message' => 'hi' } }

        it('is silent') { expect(reason).to be_nil }

        context 'when the talk is refused' do
          let(:talk_reason) { 'only dew talks to sage, send it to dew' }

          it('fails the talk') { expect(reason).to eq "#{talk_reason}" }
        end
      end

      describe 'hard_kill' do
        let(:kill) { Object.new }
        let(:sub) do
          data.merge('agent_id' => 'a1', 'transcript_path' => '/t.jsonl')
        end

        before do
          stub(desk).left('reed', '/t.jsonl', 'a1') { 60 }
          stub(Minion::Rule::HardKill).new(sub, 60) { kill }
          stub(kill).input { 'in' }
        end

        it('is the input of the kill of a sub') do
          expect(rule.hard_kill(sub)).to eq 'in'
        end

        context 'when no dude has the session' do
          let(:name) { nil }

          before { dont_allow(Minion::Rule::HardKill).new }

          it('is silent') { expect(rule.hard_kill(sub)).to be_nil }
        end

        context 'for a main session' do
          before { dont_allow(Minion::Rule::HardKill).new }

          it('is silent') do
            expect(rule.hard_kill(data.except('agent_id'))).to be_nil
          end
        end
      end

      context 'with StructuredOutput' do
        let(:tool) { 'StructuredOutput' }

        it('is silent') { expect(reason).to be_nil }
      end

      context 'when no dude has the session' do
        let(:name) { nil }

        it('is silent') { expect(reason).to be_nil }
      end

      context 'when it is new' do
        let(:row) { %({"timestamp":"#{Time.now.iso8601}"}) }

        it('is silent') { expect(reason).to be_nil }
      end

      context 'with no log' do
        let(:log) { [] }

        it('is silent') { expect(reason).to be_nil }
      end
    end
  end
end
