require_relative '../../spec_helper'
require_relative '../../../lib/dude/minion'

module Dude
  describe Minion::Stint do
    let(:order) { { 'origin' => { 'kind' => 'coordinator' } } }
    let(:start) { at('03:00').merge(order) }
    let(:rows) { [start] }
    let(:lines) { rows.map { JSON.generate(_1) } }

    def at(time) = { 'timestamp' => "2026-01-02T#{time}:00.000Z" }

    def late(time, minutes = 5)
      stub(Clock).now { Time.iso8601("2026-01-02T#{time}:00Z") }
      described_class.new(lines, minutes).late?
    end

    it('is not late at 4 minutes') { expect(late('03:04')).to be false }
    it('is late at 5 minutes') { expect(late('03:05')).to be true }
    it('is not late at 1 minute of 2') do
      expect(late('03:01', 2)).to be false
    end
    it('is late at 2 minutes of 2') { expect(late('03:02', 2)).to be true }

    def left(time, minutes = 5)
      stub(Clock).now { Time.iso8601("2026-01-02T#{time}:00Z") }
      described_class.new(lines, minutes).seconds_left
    end

    it('has 60 seconds left at 4 minutes') { expect(left('03:04')).to eq 60 }
    it('has no seconds left at 5 minutes') { expect(left('03:05')).to eq 0 }
    it('has no seconds left with no limit') do
      expect(left('03:04', nil)).to be_nil
    end

    it('is not late with no limit') { expect(late('03:09', nil)).to be false }

    context 'with no log' do
      let(:lines) { [] }

      it('has no seconds left') { expect(left('03:04')).to be_nil }
      it('is not late') { expect(late('03:09')).to be false }
    end

    context 'when the log is read' do
      before { lines.each { mock.proxy(Files).data(_1).once } }

      it('parses each line once') { expect(late('03:05')).to be true }
    end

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

    context 'when a stamp is not a time' do
      let(:rows) { [start.merge('timestamp' => 'x')] }

      it('is not late') { expect(late('03:10')).to be false }
    end

    context 'when a line is broken' do
      let(:lines) { ["{\n", JSON.generate(start), "{\n"] }

      it('skips the line') { expect(late('03:10')).to be true }
    end

    def read(time, id)
      at(time).merge('message' => { 'content' => [tool_use(id)] })
    end

    def tool_use(id) = { 'type' => 'tool_use', 'id' => id, 'name' => 'Read' }

    def spare(time, id, tool = 'Read')
      stub(Clock).now { Time.iso8601("2026-01-02T#{time}:00Z") }
      described_class.new(lines, 5).spare?(tool, id)
    end

    context 'when a read is logged after the time' do
      let(:rows) { [start, read('03:06', 'a')] }

      it('is not spare') { expect(spare('03:07', 'b')).to be false }
      it('is spare for its own read') { expect(spare('03:07', 'a')).to be true }
    end

    context 'when no read is logged after the time' do
      let(:rows) { [start, read('03:04', 'a')] }

      it('is spare first') { expect(spare('03:07', 'b')).to be true }

      it('is not spare early') { expect(spare('03:04', 'b')).to be false }
      it('not for Bash') { expect(spare('03:07', 'b', 'Bash')).to be false }
    end

    context 'when a line has no message' do
      let(:rows) { [start, at('03:06')] }

      it('is spare with no read') { expect(spare('03:07', 'b')).to be true }
    end
  end
end
