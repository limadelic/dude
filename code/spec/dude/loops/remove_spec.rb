require_relative '../../spec_helper'
require_relative '../../../lib/dude/loops/remove'

describe Dude::Loops::Remove do
  include RR::DSL

  let(:rows) do
    [
      ['wren', 'Every 10 minutes', 'ping', 'c0ffee42', 'one'],
      ['silo', 'At 07 minutes past the hour', 'beat', 'c7e638ea', 'two'],
      ['plum', 'Every hour', 'check', 'd3d3d3d3', 'three']
    ]
  end
  let(:sent) { [] }
  let(:message) { Object.new }
  let(:sut) { described_class.new(rows) }
  let(:expected) do
    [
      ['wren', 'run CronDelete with id c0ffee42'],
      ['plum', 'run CronDelete with id d3d3d3d3']
    ]
  end

  let(:failed) { {} }
  let(:held) { [] }

  before do
    stub(Dude::Dudes::Talk::Message).new do |name, text|
      sent << [name, text]
      sender(name)
    end
  end

  def sender(name)
    Object.new.tap do |object|
      stub(object).call { outcome(name) }
    end
  end

  def outcome(name)
    raise Dude::Dudes::Claude::Failed, failed[name] if failed[name]

    held.include?(name) ? :held : :sent
  end

  describe 'rm 1 3' do
    it 'makes a message for each row in order' do
      sut.call([1, 3])
      expect(sent).to eq(expected)
    end

    it 'returns true for each message that is sent' do
      expect(sut.call([1, 3])).to eq([true, true])
    end
  end

  describe 'rm 1 3 when the message to wren fails' do
    let(:failed) { { 'wren' => 'no answer from wren' } }

    it 'prints the failure, sends the other row and returns false for it' do
      result = nil
      expect { result = sut.call([1, 3]) }
        .to output(
          "failed: wren: no answer from wren\n" \
          "“remove Every hour check” → sent to plum\n"
        ).to_stdout
      expect([sent, result]).to eq([expected, [false, true]])
    end
  end

  describe 'rm 1 when the words to wren wait for a yes' do
    let(:held) { ['wren'] }

    it 'prints held by and returns true' do
      result = nil
      expect { result = sut.call([1]) }
        .to output("“remove Every 10 minutes ping” → held by wren\n").to_stdout
      expect(result).to eq([true])
    end
  end

  describe 'rm 1 3 when the words to wren did not arrive' do
    let(:failed) { { 'wren' => 'the words did not arrive' } }

    it 'prints the failure with no sent line for wren' do
      result = nil
      expect { result = sut.call([1, 3]) }
        .to output(
          "failed: wren: the words did not arrive\n" \
          "“remove Every hour check” → sent to plum\n"
        ).to_stdout
      expect(result).to eq([false, true])
    end
  end

  describe 'rm 1 of a loop with a long multi-line prompt' do
    let(:rows) do
      prompt = "Check the build\nthe red tests to the human\nthen stop"
      [['wren', 'Every 10 minutes', prompt, 'c0ffee42', 'one']]
    end

    it 'sends only the cron delete with the id, not the prompt' do
      sut.call([1])
      expect(sent).to eq([['wren', 'run CronDelete with id c0ffee42']])
    end

    it 'prints the first line of the prompt' do
      expect { sut.call([1]) }
        .to output("“remove Every 10 minutes Check the build” → sent to wren\n")
        .to_stdout
    end
  end

  describe 'rm 1 in a terminal of width 29' do
    let(:rows) do
      [['wren', 'Every 10 minutes', "ping pong\nmore", 'c0ffee42', 'one']]
    end

    before { stub(Dude::Loops::Line).width { 29 } }

    it 'cuts the printed line to the width' do
      expect { sut.call([1]) }
        .to output("“remove Every 10 minutes ping\n").to_stdout
    end
  end

  describe 'rm 1 9' do
    it 'raises and sends nothing' do
      error = 'no loop 9'
      expect { sut.call([1, 9]) }.to raise_error(described_class::Error, error)
      expect(sent).to eq([])
    end
  end

  describe 'rm nope' do
    it 'raises and sends nothing' do
      error = 'no loop nope'
      expect { sut.call(['nope']) }
        .to raise_error(described_class::Error, error)
      expect(sent).to eq([])
    end
  end

  describe 'rm 0' do
    it 'raises and sends nothing' do
      error = 'no loop 0'
      expect { sut.call([0]) }.to raise_error(described_class::Error, error)
      expect(sent).to eq([])
    end
  end
end
