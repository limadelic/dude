require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/talk/loops/guard'

module Dude
  module Dudes
    describe Talk::Loops::Guard do
      let(:refused) do
        'only the human changes a loop, they type /loop or dude loops rm N'
      end
      let(:order) { 'run CronDelete with id a1b2c3' }
      let(:one_time) { { 'prompt' => 'rake', 'recurring' => false } }
      let(:every) { one_time.merge('recurring' => true) }

      def reason(tool, input, log = {})
        reader = Object.new
        stub(reader).last { log }
        data = { 'tool_name' => tool, 'tool_input' => input }
        described_class.new(data, reader).reason
      end

      def said(text) = { last: text }

      def peers(text, name = 'loops')
        tag = %(<cross-session-message from="uds:/a" from-name="#{name}">)
        lead = "Another Claude session sent a message:\n"
        { peer: "#{lead}#{tag}\n#{text}\n</cross-session-message>" }
      end

      def cron(prompt, log) = reason('CronCreate', { 'prompt' => prompt }, log)

      def wake(log) = reason('ScheduleWakeup', { 'stop' => true }, log)

      def delete(id, log) = reason('CronDelete', { 'id' => id }, log)

      def repeat(prompt, log)
        reason('ScheduleWakeup', { 'prompt' => prompt }, log)
      end

      context 'with a tool that is not a loop' do
        it { expect(reason('Bash', { 'command' => 'ls' })).to be_nil }
      end

      context 'with the word loop in the last message' do
        it { expect(cron('rake', said('/loop 15 mins rake'))).to be_nil }
        it { expect(cron('rake', said('dude loops rake'))).to be_nil }
        it { expect(cron('rake', said('LOOP rake'))).to be_nil }
        it { expect(wake(said('stop the loop'))).to be_nil }
        it { expect(delete('a1b2c3', said('stop the loop'))).to be_nil }
      end

      context 'without the word loop in the last message' do
        it { expect(cron('rake', said('rake the sand'))).to eq refused }
        it { expect(cron('rake', said('looping rake'))).to eq refused }
        it { expect(cron('rake', nil)).to eq refused }
        it { expect(wake(said('stop'))).to eq refused }
        it { expect(delete('a1b2c3', said('stop'))).to eq refused }
      end

      context 'with the order of dude loops N off from a peer' do
        it { expect(delete('a1b2c3', peers(order))).to be_nil }
        it { expect(delete('a1b2c3', peers(order, 'shell'))).to eq refused }
        it { expect(delete('c0ffee42', peers(order))).to eq refused }
        it { expect(delete('a1b2', peers(order))).to eq refused }
        it { expect(cron('rake', peers(order))).to eq refused }
        it { expect(delete('a1b2c3', peers('stop the loop'))).to eq refused }

        let(:thanked) { peers(order).merge(said('thanks')) }

        it { expect(delete('a1b2c3', thanked)).to be_nil }
        it { expect(delete('c0ffee42', thanked)).to eq refused }
      end

      context 'with the text of the loop in the last message' do
        let(:timed) { said('/loop 5m check the build') }
        let(:made) { said('make a loop: check the build, each hour') }

        it { expect(cron('check the build', timed)).to be_nil }
        it { expect(cron('/loop 5m check the build', timed)).to be_nil }
        it { expect(cron('check the build', made)).to be_nil }
        it { expect(cron('check the build and more', timed)).to eq refused }
        it { expect(cron('', timed)).to eq refused }
      end

      context 'with thanks after a loop' do
        let(:thanks) { { last: 'thanks', loop: 'check the build' } }

        it { expect(repeat('/loop check the build', thanks)).to be_nil }
        it { expect(repeat('check the build', thanks)).to be_nil }
        it { expect(repeat('rake the garden', thanks)).to eq refused }
        it { expect(repeat('check the build and more', thanks)).to eq refused }

        let(:timed) { { last: 'thanks', loop: '5m' } }

        it { expect(repeat('', timed)).to eq refused }
      end

      context 'with an autonomous mark after a bare loop' do
        let(:bare) { { last: '/loop', loop: '' } }
        let(:thanks) { { last: 'thanks', loop: '' } }

        it { expect(repeat('<<autonomous-loop>>', bare)).to be_nil }
        it { expect(repeat('<<autonomous-loop-dynamic>>', bare)).to be_nil }
        it { expect(repeat('<<autonomous-loop>> rake', bare)).to eq refused }
        it { expect(repeat('<<autonomous-loop>>', thanks)).to be_nil }
        it { expect(cron('<<autonomous-loop>>', thanks)).to eq refused }
        it { expect(cron('<<autonomous-loop>> rake', bare)).to eq refused }
      end

      context 'with an autonomous mark after the loop message' do
        let(:mark) { '<<autonomous-loop>>' }
        let(:bare) { { last: '/loop', last_loop: '' } }
        let(:timed) { { last: '/loop 5m', last_loop: '5m' } }
        let(:stopped) { { last: 'stop the loop', loop: '' } }

        it { expect(cron(mark, said('stop the loop'))).to eq refused }
        it { expect(cron(mark, stopped)).to eq refused }
        it { expect(cron(mark, bare)).to be_nil }
        it { expect(cron(mark, timed)).to be_nil }
      end

      context 'with stop the loop in the last message' do
        let(:stopped) { said('stop the loop') }

        it { expect(cron('rake the sand', stopped)).to eq refused }
      end

      context 'with a cron that runs one time' do
        it { expect(reason('CronCreate', one_time)).to be_nil }
        it { expect(reason('CronCreate', every)).to eq refused }
      end
    end
  end
end
