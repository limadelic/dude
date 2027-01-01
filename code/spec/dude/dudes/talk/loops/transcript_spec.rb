require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/talk/loops/transcript'

module Dude
  module Dudes
    describe Talk::Loops::Transcript do
      let(:sut) { described_class.new(lines) }
      let(:lines) { [] }
      let(:tasks) { {} }
      let(:tide) { { 'cron' => '*/10 * * * *', 'prompt' => 'check the tide' } }

      before { stub(Talk::Loops::Carry).carry? { false } }

      def line(item) = JSON.generate('message' => { 'content' => [item] })

      def use(id, name, input)
        line('type' => 'tool_use', 'id' => id, 'name' => name, 'input' => input)
      end

      def back(id, text)
        line('type' => 'tool_result', 'tool_use_id' => id, 'content' => text)
      end

      context 'with a create whose result is no schedule' do
        let(:lines) do
          [
            use('toolu_a1', 'CronCreate', tide),
            back('toolu_a1', 'Cron refused')
          ]
        end

        it('has no task') { expect(sut.replay(tasks)).to eq({}) }
      end

      context 'with a result for a create that never came' do
        let(:lines) { [back('toolu_x', 'Scheduled recurring job x (soon).')] }

        it('has no task') { expect(sut.replay(tasks)).to eq({}) }
      end

      context 'with a message whose content is text' do
        let(:lines) do
          [JSON.generate('message' => { 'content' => 'Cron text' })]
        end

        it('has no task') { expect(sut.replay(tasks)).to eq({}) }
      end

      context 'with a line that is no JSON' do
        let(:lines) { ['Cron is not JSON'] }

        it('has no task') { expect(sut.replay(tasks)).to eq({}) }
      end

      context 'with a text item that names a delete' do
        let(:lines) do
          [
            line(
              'type' => 'text', 'name' => 'CronDelete',
              'input' => { 'id' => 'a1' }
            )
          ]
        end
        let(:tasks) { { 'a1' => tide } }

        it('keeps the tasks') { expect(sut.replay(tasks)).to eq('a1' => tide) }
      end

      context 'with a tool that is not cron' do
        let(:lines) { [use('toolu_c', 'Cron', 'id' => 'a1')] }
        let(:tasks) { { 'a1' => tide } }

        it('keeps the tasks') { expect(sut.replay(tasks)).to eq('a1' => tide) }
      end

      context 'with a create that carries an id' do
        let(:lines) { [use('toolu_b2', 'CronCreate', { 'id' => 'a1' })] }
        let(:tasks) { { 'a1' => tide } }

        it('keeps the task') { expect(sut.drop(tasks)).to eq('a1' => tide) }
      end
    end
  end
end
