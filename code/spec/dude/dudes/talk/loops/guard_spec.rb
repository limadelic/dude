require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/talk/loops/guard'

module Dude
  module Dudes
    describe Talk::Loops::Guard do
      let(:refused) { 'only the human changes a loop, in their own words' }

      def reason(tool, input, log = {})
        reader = Object.new
        stub(reader).last { log }
        data = { 'tool_name' => tool, 'tool_input' => input }
        described_class.new(data, reader).reason
      end

      def loop_of(args) = { loop: args, last: [:loop, args] }

      def said(text) = { plain: text, last: [:plain, text] }

      def cron(prompt, log) = reason('CronCreate', { 'prompt' => prompt }, log)

      def wake(text, log) = reason('ScheduleWakeup', { 'prompt' => text }, log)

      def delete(log) = reason('CronDelete', { 'id' => 'a1b2c3' }, log)

      context 'with a tool that is not a loop' do
        it { expect(reason('Bash', { 'command' => 'ls' }, nil)).to be_nil }
      end

      context 'with no log' do
        it { expect(cron('rake the sand', nil)).to eq refused }
        it { expect(wake('rake the sand', nil)).to eq refused }
        it { expect(delete(nil)).to eq refused }
      end

      context 'with the words of the last /loop' do
        let(:sand) { loop_of('15 mins rake the sand') }

        it { expect(cron('rake the sand', sand)).to be_nil }
        it { expect(wake('/loop rake the sand', sand)).to be_nil }
        it { expect(cron('rake the garden', sand)).to eq refused }
        it { expect(cron('rake the sand', loop_of('rake the sand'))).to be_nil }
        it { expect(cron('rake', loop_of('rake the sand'))).to eq refused }
        it { expect(cron('rake the', loop_of('rake the sand'))).to eq refused }
        it { expect(cron('', sand)).to eq refused }
        it { expect(cron('rake the sand', {})).to eq refused }
        it { expect(cron('rake the sand', loop_of(''))).to eq refused }
      end

      context 'with an interval at the front or the end' do
        it { expect(cron('rake', loop_of('15 mins rake'))).to be_nil }
        it { expect(cron('rake', loop_of('15 Mins rake'))).to be_nil }
        it { expect(cron('rake', loop_of('rake every hour'))).to be_nil }
        it { expect(cron('rake', loop_of('rake cada hora'))).to be_nil }
        it { expect(cron('rake', loop_of('rake hour'))).to eq refused }
        it { expect(cron('rake', loop_of('5m rake'))).to be_nil }
        it { expect(cron('rake', loop_of('rake every 2 hours'))).to be_nil }
        it { expect(cron('rake', loop_of('rake cada 15 minutos'))).to be_nil }
        it { expect(cron('rake', loop_of('rake and lawn'))).to eq refused }
        it { expect(cron('rake', loop_of('rake 5m and lawn'))).to eq refused }
        it { expect(cron('rake', loop_of('5m'))).to eq refused }
        it { expect(cron('rake', loop_of('5 cats rake'))).to eq refused }
      end

      context 'with a prompt of the last message in plain text' do
        let(:sand_now) { 'rake the sand now' }

        it { expect(cron('rake the sand', said(sand_now))).to be_nil }
        it { expect(wake('rake the sand', said('rake the sand'))).to be_nil }
        it { expect(cron('rake gate', said('rake the sand'))).to eq refused }
      end

      context 'with a prompt that is an autonomous loop' do
        it { expect(wake('<<autonomous-loop', {})).to eq refused }
        it { expect(cron('<<autonomous-loop do', nil)).to eq refused }
        it { expect(cron('<<autonomous-loop', loop_of(''))).to be_nil }
        it { expect(cron('<<autonomous-loop', loop_of('15m'))).to be_nil }
      end

      context 'with a stop' do
        it { expect(delete(loop_of('15 mins x'))).to be_nil }
        it { expect(delete(said('stop the loop'))).to be_nil }
        it { expect(delete(said('Loop it'))).to be_nil }
        it { expect(delete(said('stop'))).to eq refused }
        it { expect(delete({})).to eq refused }
        it { expect(delete(loop_of(''))).to be_nil }
        it { expect(delete(said('rake the sand'))).to eq refused }
      end

      context 'with a ScheduleWakeup that stops' do
        let(:stop) { { 'stop' => true } }

        it { expect(reason('ScheduleWakeup', stop, said('loop'))).to be_nil }
        it { expect(reason('ScheduleWakeup', stop, loop_of('x'))).to be_nil }
        it { expect(reason('ScheduleWakeup', stop, said('x'))).to eq refused }
        it { expect(reason('ScheduleWakeup', stop, nil)).to eq refused }
      end
    end
  end
end
