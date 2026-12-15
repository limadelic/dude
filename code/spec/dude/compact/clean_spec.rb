require_relative '../../spec_helper'
require_relative '../../../lib/dude/compact/clean'
require 'open3'
require 'tmpdir'

describe Dude::Compact::Clean do
  include RR::DSL

  let(:sut) { described_class.new(lines) }
  let(:lines) { [first_line, second_line] }
  let(:first_line) { 'Nov 18 7:33 PM ship the parser on Monday' }
  let(:second_line) { 'Nov 19 5:20 AM prepare the demo' }
  let(:cleaned) { [first_line, second_line] }
  let(:command) { described_class::COMMAND }
  let(:directory) { Dir.tmpdir }
  let(:input) { [described_class::PROMPT, *lines].join("\n") }
  let(:run) { [cleaned.join("\n"), exit_status(true)] }

  before do
    stub(Open3).capture2 { run }
  end

  def exit_status(success)
    status = Object.new
    stub(status).success? { success }
    status
  end

  describe '#call' do
    it 'returns the cleaned lines' do
      expect(sut.call).to eq(cleaned)
    end

    it 'runs claude with the prompt and lines on stdin' do
      mock(Open3).capture2(*command, stdin_data: input, chdir: directory) do
        run
      end
      sut.call
    end

    context 'when claude exits with a failure' do
      let(:run) { [cleaned.join("\n"), exit_status(false)] }

      it 'returns the raw lines' do
        expect(sut.call).to eq(lines)
      end
    end

    context 'when claude prints nothing' do
      let(:run) { ['', exit_status(true)] }

      it 'returns the raw lines' do
        expect(sut.call).to eq(lines)
      end
    end

    context 'when claude takes too long' do
      before do
        stub(Timeout).timeout(described_class::TIMEOUT) { raise Timeout::Error }
      end

      it 'returns the raw lines' do
        expect(sut.call).to eq(lines)
      end
    end

    context 'when there are no lines' do
      let(:lines) { [] }

      before do
        dont_allow(Open3).capture2
      end

      it 'returns no lines without calling claude' do
        expect(sut.call).to eq([])
      end
    end
  end
end
