require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/usage/log/request_counter'

module Dude
  module Usage
    module Log
      describe RequestCounter do
        let(:path) { '/log/session.jsonl' }
        let(:glob) { '/log/session/subagents/agent-*.jsonl' }
        let(:agent) { '/log/session/subagents/agent-1.jsonl' }
        let(:disk) { Object.new }
        let(:later) { Object.new }
        let(:sut) { described_class.new(disk: disk) }
        let(:later_sut) { described_class.new(disk: later) }
        let(:exists) { true }
        let(:agents) { [] }
        let(:first) { opus('msg-1') }
        let(:second) { request('claude-haiku-4-5', 'msg-2') }
        let(:state) { sut.advance(path, {}) }
        let(:counts) { counts_of(state) }
        let(:later_counts) { counts_of(later_sut.advance(path, state)) }
        let(:offset) { offset_of(state) }

        before { sees(disk, agents) }

        def request(model, id)
          "#{JSON.generate(message: { model: model, id: id })}\n"
        end

        def opus(id) = request('claude-opus-5', id)

        def bytes(*lines) = lines.sum(&:bytesize)

        def counts_of(state) = state['counts']

        def offset_of(state) = state['files'][path]['offset']

        def sees(double, found = [])
          stub(double).file?(path) { exists }
          stub(double).glob(glob) { found }
        end

        def holds(double, file, from, lines, size = from + bytes(*lines))
          stub(double).size(file) { size }
          stub(double).read_lines(file, from, size) { lines }
        end

        def half_line
          line = '{"message":{"model":"claude-opus-5","id":"bad","text":"'
          "#{line}a\xffb\"}}\n".force_encoding(Encoding.find('UTF-8'))
        end

        context 'with a new log' do
          before { holds(disk, path, 0, [first, second]) }

          let(:want) { { 'opus' => 1, 'haiku' => 1 } }

          it('counts every request') { expect(counts).to eq(want) }

          it('saves the offset') { expect(offset).to eq(bytes(first, second)) }
        end

        {
          'claude-opus-5' => 'opus',
          'claude-sonnet-5' => 'sonnet',
          'claude-fable-5' => 'fable',
          'claude-haiku-4-5' => 'haiku'
        }.each do |model, family|
          context "with a #{model} request" do
            before { holds(disk, path, 0, [request(model, 'msg-1')]) }

            it("counts it as #{family}") { expect(counts).to eq(family => 1) }
          end
        end

        context 'when the log grows' do
          let(:next_line) { request('claude-sonnet-5', 'msg-2') }
          let(:want) { { 'opus' => 1, 'sonnet' => 1 } }

          before do
            holds(disk, path, 0, [first])
            sees(later)
            holds(later, path, bytes(first), [next_line])
            dont_allow(later).read_lines(path, 0, bytes(first, next_line))
          end

          it('counts only the new lines') { expect(later_counts).to eq(want) }
        end

        context 'with a half last line' do
          let(:want) { { 'opus' => 1 } }

          before { holds(disk, path, 0, [first], bytes(first) + 10) }

          it('counts only the whole lines') { expect(counts).to eq(want) }

          it('saves the offset before it') do
            expect(offset).to eq(bytes(first))
          end
        end

        context 'when the half line is whole' do
          let(:want) { { 'opus' => 1, 'haiku' => 1 } }

          before do
            holds(disk, path, 0, [first], bytes(first) + 10)
            sees(later)
            holds(later, path, bytes(first), [second])
          end

          it('counts the line once it is whole') do
            expect(later_counts).to eq(want)
          end
        end

        context 'when a later line repeats an id' do
          let(:want) { { 'opus' => 1 } }

          before do
            holds(disk, path, 0, [first])
            sees(later)
            holds(later, path, bytes(first), [first, first])
          end

          it('does not count the id twice') { expect(later_counts).to eq(want) }
        end

        context 'when the ids reach past 16' do
          let(:seventeen) { (1..17).map { opus("msg-#{_1}") } }
          let(:want) { { 'opus' => 17 } }

          before do
            holds(disk, path, 0, seventeen)
            sees(later)
            holds(later, path, bytes(*seventeen), [opus('msg-17')])
          end

          it('remembers the last 16 ids') { expect(later_counts).to eq(want) }
        end

        context 'when an id older than the last 16 comes back' do
          let(:seventeen) { (1..17).map { opus("msg-#{_1}") } }
          let(:want) { { 'opus' => 18 } }

          before do
            holds(disk, path, 0, seventeen)
            sees(later)
            holds(later, path, bytes(*seventeen), [opus('msg-1')])
          end

          it('counts it again') { expect(later_counts).to eq(want) }
        end

        context 'when an id comes back within 16 others' do
          let(:sixteen) { (0..15).map { opus("msg-#{_1}") } }
          let(:want) { { 'opus' => 16 } }

          before do
            holds(disk, path, 0, sixteen)
            sees(later)
            holds(later, path, bytes(*sixteen), [opus('msg-0')])
          end

          it('counts the id once') { expect(later_counts).to eq(want) }
        end

        context 'when the log is shorter than the saved offset' do
          let(:want) { { 'haiku' => 1 } }

          before do
            holds(disk, path, 0, [first, opus('msg-2')])
            sees(later)
            holds(later, path, 0, [second])
          end

          it('counts from the start') { expect(later_counts).to eq(want) }
        end

        context 'when the saved state is broken' do
          let(:saved) do
            {
              'offset' => bytes(first),
              'ids' => [],
              'counts' => { 'opus' => 5 }
            }
          end
          let(:broken) { { 'files' => { path => saved.merge(override) } } }
          let(:got) { counts_of(sut.advance(path, broken)) }

          before { holds(disk, path, 0, [first]) }

          {
            'an offset past the end' => { 'offset' => 99 },
            'ids that are not a list' => { 'ids' => 'no' },
            'counts that are not a hash' => { 'counts' => [] }
          }.each do |name, change|
            context "with #{name}" do
              let(:override) { change }

              it('counts from the start') { expect(got).to eq('opus' => 1) }
            end
          end
        end

        context 'when the saved state is valid' do
          let(:file_state) do
            {
              'offset' => bytes(first),
              'ids' => [],
              'counts' => { 'opus' => 5 }
            }
          end
          let(:valid) { { 'files' => { path => file_state } } }
          let(:kept) { counts_of(sut.advance(path, valid)) }

          before { holds(disk, path, bytes(first), []) }

          it('keeps its counts') { expect(kept).to eq('opus' => 5) }
        end

        context 'when the saved state starts at 0' do
          let(:file_state) do
            { 'offset' => 0, 'ids' => [], 'counts' => { 'opus' => 5 } }
          end
          let(:from_start) { { 'files' => { path => file_state } } }
          let(:got) { counts_of(sut.advance(path, from_start)) }

          before { holds(disk, path, 0, [first]) }

          it('adds the lines from 0') { expect(got).to eq('opus' => 6) }
        end

        context 'when the saved offset is one past the end' do
          let(:file_state) do
            {
              'offset' => bytes(first) + 1,
              'ids' => [],
              'counts' => { 'opus' => 5 }
            }
          end
          let(:past) { { 'files' => { path => file_state } } }
          let(:got) { counts_of(sut.advance(path, past)) }

          before { holds(disk, path, 0, [first]) }

          it('starts over from 0') { expect(got).to eq('opus' => 1) }
        end

        {
          'text that is not JSON' => "not json\n",
          'a JSON list' => "[1]\n",
          'a JSON string' => "\"text\"\n",
          'a message that is text' => "{\"message\":\"x\"}\n",
          'a request without an id' =>
            "{\"message\":{\"model\":\"claude-opus-5\"}}\n",
          'an id outside the message' =>
            "{\"message\":{\"model\":\"claude-opus-5\"},\"id\":\"msg-0\"}\n",
          'a message without a model' => "{\"message\":{\"id\":\"msg-0\"}}\n"
        }.each do |name, junk|
          context "with #{name}" do
            before { holds(disk, path, 0, [junk, first]) }

            it('counts only the request') { expect(counts).to eq('opus' => 1) }
          end
        end

        context 'with a message that has a null model' do
          let(:nulled) do
            %({"message":{"model":null,"id":"msg-0","usage":{}}}\n)
          end

          before { holds(disk, path, 0, [nulled, first]) }

          it('counts only the request') { expect(counts).to eq('opus' => 1) }
        end

        context 'with a line without the model word' do
          let(:text) { '{"note":"x","id":"msg-0"}' }

          before do
            holds(disk, path, 0, ["#{text}\n"])
            dont_allow(JSON).parse(text)
          end

          it('does not parse it') { expect(counts).to eq({}) }
        end

        context 'with a line without the id word' do
          let(:text) { '{"message":{"model":"claude-opus-5"}}' }

          before do
            holds(disk, path, 0, ["#{text}\n"])
            dont_allow(JSON).parse(text)
          end

          it('does not parse it') { expect(counts).to eq({}) }
        end

        context 'when the log is missing' do
          let(:exists) { false }
          let(:none) { sut.advance(path, {}) }

          it('counts nothing') do
            expect(none).to eq('files' => {}, 'counts' => {})
          end
        end

        context 'without a log path' do
          let(:nothing) { counts_of(sut.advance(nil, {})) }

          before { dont_allow(disk).file? }

          it('counts nothing') { expect(nothing).to eq({}) }
        end

        context 'when a subagent log appears' do
          let(:want) { { 'opus' => 1, 'haiku' => 1 } }

          before do
            holds(disk, path, 0, [first])
            sees(later, [agent])
            holds(later, path, bytes(first), [])
            holds(later, agent, 0, [second])
          end

          it('counts a new subagent log') { expect(later_counts).to eq(want) }
        end

        context 'when a subagent log grows' do
          let(:agents) { [agent] }
          let(:want) { { 'opus' => 1, 'haiku' => 2 } }

          before do
            holds(disk, path, 0, [first])
            holds(disk, agent, 0, [second])
            sees(later, [agent])
            holds(later, path, bytes(first), [])
            holds(
              later, agent, bytes(second),
              [request('claude-haiku-4-5', 'msg-3')]
            )
          end

          it('counts only the new lines of it') do
            expect(later_counts).to eq(want)
          end
        end

        context 'when a subagent log is gone' do
          let(:agents) { [agent] }
          let(:want) { { 'opus' => 1 } }

          before do
            holds(disk, path, 0, [first])
            holds(disk, agent, 0, [second])
            sees(later, [])
            holds(later, path, bytes(first), [])
          end

          it('drops the counts of it') { expect(later_counts).to eq(want) }
        end

        context 'when a subagent log cannot be read' do
          let(:agents) { [agent] }

          before do
            holds(disk, path, 0, [first])
            stub(disk).size(agent) { raise Files::Gone }
          end

          it('drops that log') { expect(counts).to eq('opus' => 1) }

          it('keeps no state for it') do
            expect(state['files'].keys).to eq([path])
          end
        end

        context 'when the main log cannot be read' do
          let(:agents) { [agent] }
          let(:file_state) do
            {
              'offset' => bytes(first),
              'ids' => ['msg-1'],
              'counts' => { 'opus' => 1 }
            }
          end
          let(:want) do
            { 'files' => { agent => file_state }, 'counts' => { 'opus' => 1 } }
          end
          let(:got) { sut.advance(path, {}) }

          before do
            stub(disk).size(path) { raise Files::Gone }
            holds(disk, agent, 0, [first])
          end

          it('keeps only the second log') { expect(got).to eq(want) }
        end

        context 'when a subagent log has the same id' do
          let(:agents) { [agent] }

          before do
            holds(disk, path, 0, [first])
            holds(disk, agent, 0, [first])
          end

          it('counts the id in both files') do
            expect(counts).to eq('opus' => 2)
          end
        end

        context 'when a subagent log has another family' do
          let(:agents) { [agent] }
          let(:keys) { counts.keys }

          before do
            holds(disk, path, 0, [second, first])
            holds(disk, agent, 0, [request('claude-sonnet-5', 'msg-3')])
          end

          it('keeps the family order') do
            expect(keys).to eq(%w[haiku opus sonnet])
          end
        end

        context 'with an invalid UTF-8 byte in a request' do
          before { holds(disk, path, 0, [half_line, second]) }

          it('counts the request') do
            expect(counts).to eq('opus' => 1, 'haiku' => 1)
          end
        end

        context 'with a multi-byte char in a request' do
          let(:body) { { model: 'claude-opus-5', id: 'msg-9', text: 'é' } }
          let(:accented) { "#{JSON.generate(message: body)}\n" }

          before { holds(disk, path, 0, [accented]) }

          it('saves the offset in bytes') do
            expect(offset).to eq(accented.bytesize)
          end
        end

        context 'with a budget of three lines' do
          let(:budget) { bytes(first) * 3 }
          let(:sut) { described_class.new(budget, disk: disk) }
          let(:lines) { (1..10).map { opus("msg-#{_1}") } }
          let(:want) { { 'opus' => 3 } }

          before do
            stub(disk).size(path) { bytes(*lines) }
            stub(disk).read_lines(path, 0, budget) { lines.first(3) }
          end

          it('reads no more than its budget') { expect(counts).to eq(want) }
        end

        context 'with the default budget' do
          let(:sut) { described_class.new(disk: disk) }

          before do
            stub(disk).size(path) { (32 << 20) + 1 }
            mock(disk).read_lines(path, 0, 32 << 20) { [] }
          end

          it('reads 32 MB at most') { expect(counts).to eq({}) }
        end

        context 'with the default disk' do
          let(:sut) { described_class.new }

          before do
            mock(Source).new { disk }
            holds(disk, path, 0, [first])
          end

          it('counts with the disk it makes') do
            expect(counts).to eq('opus' => 1)
          end
        end

        context 'with a budget of five bytes' do
          let(:sut) { described_class.new(5, disk: disk) }

          before do
            stub(disk).size(path) { bytes(first, second) }
            stub(disk).read_lines(path, 0, 5) { [first] }
          end

          it('reads a line over the budget') do
            expect(counts).to eq('opus' => 1)
          end
        end

        context 'when a small draw is followed by the rest' do
          let(:budget) { bytes(first) * 3 }
          let(:sut) { described_class.new(budget, disk: disk) }
          let(:lines) { (1..10).map { opus("msg-#{_1}") } }
          let(:want) { { 'opus' => 10 } }

          before do
            stub(disk).size(path) { bytes(*lines) }
            stub(disk).read_lines(path, 0, budget) { lines.first(3) }
            sees(later)
            holds(later, path, bytes(*lines.first(3)), lines.drop(3))
          end

          it('counts the rest') { expect(later_counts).to eq(want) }
        end

        context 'when a file gets no bytes in a draw' do
          let(:agents) { [agent] }
          let(:third) { opus('msg-3') }
          let(:tight) { described_class.new(bytes(third), disk: later) }
          let(:kept) { tight.advance(path, state)['files'][agent] }
          let(:agent_state) { state['files'][agent] }

          before do
            holds(disk, path, 0, [first])
            holds(disk, agent, 0, [second])
            sees(later, [agent])
            holds(later, path, bytes(first), [third])
            stub(later).size(agent) { bytes(second) }
            stub(later).read_lines(agent, bytes(second), bytes(second)) { [] }
          end

          it('keeps the state of that file') { expect(kept).to eq(agent_state) }
        end

        context 'when a draw spends its budget on the first file' do
          let(:agents) { [agent] }
          let(:budget) { bytes(first) * 3 }
          let(:sut) { described_class.new(budget, disk: disk) }
          let(:lines) { [first, opus('msg-2'), opus('msg-3')] }
          let(:agent_offset) { state['files'][agent]['offset'] }

          before do
            stub(disk).size(path) { bytes(*lines) }
            stub(disk).read_lines(path, 0, budget) { lines }
            stub(disk).size(agent) { bytes(second) }
            stub(disk).read_lines(agent, 0, 0) { [] }
          end

          it('counts the first file only') { expect(counts).to eq('opus' => 3) }

          it('keeps the second file at 0') { expect(agent_offset).to eq(0) }
        end
      end
    end
  end
end
