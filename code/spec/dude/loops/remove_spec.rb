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
  let(:sut) { described_class.new(rows) }
  let(:error) { described_class::Error }
  let(:attempt) { Dude::Helpers::Power::Attempt }
  let(:message) { Dude::Dudes::Talk::Message }
  let(:command) { Dude::Helpers::Acts::MessageCommand }
  let(:line) { Dude::Loops::Line }
  let(:pair) { [1, 3] }
  let(:one) { [1] }
  let(:sent) { [] }
  let(:order) { %w[wren plum] }
  let(:out) do
    "“remove Every 10 minutes ping” → sent to wren\n" \
    "“remove Every hour check” → sent to plum\n"
  end

  def sender(name, kind)
    Object.new.tap do |object|
      stub(object).call { sent << name && kind }
    end
  end

  def yields(name)
    mock(attempt).call(name) do |&block|
      block.call
      true
    end
  end

  def sends(name, id, kind)
    text = "run CronDelete with id #{id}"
    mock(message).new(name, text) { sender(name, kind) }
  end

  def shown(name, text, kind)
    "“#{text}” → #{kind == :held ? 'held by' : 'sent to'} #{name}"
  end

  def says(name, text, kind)
    mock(command).sent(name, text, kind) { shown(name, text, kind) }
  end

  before { stub($stdout).puts }

  describe 'rm 1 3' do
    let(:sending) { sut.call(pair) }

    before do
      yields('wren')
      yields('plum')
      sends('wren', 'c0ffee42', :sent)
      sends('plum', 'd3d3d3d3', :sent)
      says('wren', 'remove Every 10 minutes ping', :sent)
      says('plum', 'remove Every hour check', :sent)
    end

    it('sends in order') { expect { sending }.to change { sent }.to(order) }
    it('prints in order') { expect { sut.call(pair) }.to output(out).to_stdout }
    it('returns true per row') { expect(sut.call(pair)).to eq([true, true]) }
  end

  describe 'rm 1 3 when wren fails' do
    let(:out) { "“remove Every hour check” → sent to plum\n" }

    before do
      mock(attempt).call('wren') { false }
      yields('plum')
      sends('plum', 'd3d3d3d3', :sent)
      says('plum', 'remove Every hour check', :sent)
    end

    it('prints row') { expect { sut.call(pair) }.to output(out).to_stdout }
    it('returns false for wren') { expect(sut.call(pair)).to eq([false, true]) }
  end

  describe 'rm 1 when the words to wren wait for a yes' do
    let(:out) { "“remove Every 10 minutes ping” → held by wren\n" }

    before do
      yields('wren')
      sends('wren', 'c0ffee42', :held)
      says('wren', 'remove Every 10 minutes ping', :held)
    end

    it('prints held') { expect { sut.call(one) }.to output(out).to_stdout }
    it('returns true when held') { expect(sut.call(one)).to eq([true]) }
  end

  describe 'rm 1 in a terminal of width 29' do
    let(:rows) do
      [['wren', 'Every 10 minutes', "ping pong\nmore", 'c0ffee42', 'one']]
    end
    let(:out) { "“remove Every 10 minutes ping\n" }

    before do
      mock(line).width { 29 }
      yields('wren')
      sends('wren', 'c0ffee42', :sent)
      says('wren', 'remove Every 10 minutes ping pong', :sent)
    end

    it('cuts to width') { expect { sut.call(one) }.to output(out).to_stdout }
  end

  describe 'rm 1 of a loop with a long multi-line prompt' do
    let(:rows) do
      prompt = "Check the build\nthe red tests to the human\nthen stop"
      [['wren', 'Every 10 minutes', prompt, 'c0ffee42', 'one']]
    end
    let(:out) { "“remove Every 10 minutes Check the build” → sent to wren\n" }

    before do
      yields('wren')
      sends('wren', 'c0ffee42', :sent)
      says('wren', 'remove Every 10 minutes Check the build', :sent)
    end

    it('sends only the cron id') { sut.call(one) }
    it('prints first') { expect { sut.call(one) }.to output(out).to_stdout }
  end

  describe 'rm with a row that is not there' do
    before do
      dont_allow(attempt).call
      dont_allow(message).new
    end

    describe 'rm 1 9' do
      let(:numbers) { [1, 9] }
      let(:text) { 'failed: no loop 9' }

      it('raises') { expect { sut.call(numbers) }.to raise_error(error, text) }
    end

    describe 'rm 1 nope' do
      let(:numbers) { [1, 'nope'] }
      let(:text) { 'failed: no loop nope' }

      it('raises') { expect { sut.call(numbers) }.to raise_error(error, text) }
    end

    describe 'rm 1 0' do
      let(:numbers) { [1, 0] }
      let(:text) { 'failed: no loop 0' }

      it('raises') { expect { sut.call(numbers) }.to raise_error(error, text) }
    end
  end
end
