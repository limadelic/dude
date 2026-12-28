require_relative '../../spec_helper'
require_relative '../../../lib/dude/minion'

describe Dude::Minion::Stint do
  include RR::DSL

  let(:order) { { 'origin' => { 'kind' => 'coordinator' } } }
  let(:start) { at('03:00').merge(order) }
  let(:rows) { [start] }
  let(:lines) { rows.map { JSON.generate(_1) } }

  def at(time) = { 'timestamp' => "2026-01-02T#{time}:00.000Z" }

  def late(time, minutes = 5)
    now = Time.iso8601("2026-01-02T#{time}:00Z")
    described_class.new(lines, minutes, now).late?
  end

  it('is not late at 4 minutes') { expect(late('03:04')).to be false }
  it('is late at 5 minutes') { expect(late('03:05')).to be true }
  it('is not late at 1 minute of 2') { expect(late('03:01', 2)).to be false }
  it('is late at 2 minutes of 2') { expect(late('03:02', 2)).to be true }

  context 'when no line is an order' do
    let(:rows) { [at('03:00'), at('03:08')] }

    it('counts from line 1') { expect(late('03:10')).to be true }
  end

  context 'when the newest order has no stamp' do
    let(:rows) { [start, order] }

    it('is not late') { expect(late('03:10')).to be false }

    context 'with a stamp on the next line' do
      let(:rows) { [order, at('03:00')] }

      it('is not late at 4 minutes') { expect(late('03:04')).to be false }
      it('is late at 5 minutes') { expect(late('03:05')).to be true }
    end
  end

  context 'when there are two orders' do
    let(:rows) { [start, at('03:30').merge(order)] }

    it('is not late for the newest') { expect(late('03:34')).to be false }
    it('is late for the newest') { expect(late('03:35')).to be true }
  end

  context 'when a message is queued' do
    let(:queued) { { 'type' => 'attachment', 'attachment' => order } }
    let(:rows) { [start, at('03:08').merge(queued)] }

    it('counts from the order') { expect(late('03:10')).to be true }
  end

  context 'when a task sends a notification' do
    let(:task) { { 'origin' => { 'kind' => 'task-notification' } } }
    let(:rows) { [start, at('03:08').merge(task)] }

    it('counts from the order') { expect(late('03:10')).to be true }
  end

  context 'when a line is broken' do
    let(:lines) { ["{\n", JSON.generate(start), "{\n"] }

    it('skips the line') { expect(late('03:10')).to be true }
  end

  context 'when no time is given' do
    let(:clocked) { described_class.new(lines, 5) }

    before { stub(clock).now { Time.iso8601('2026-01-02T03:04:00Z') } }

    it('is not late by the clock') { expect(clocked.late?).to be false }
  end
end
