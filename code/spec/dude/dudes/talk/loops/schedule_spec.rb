require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/talk/loops/schedule'

module Dude
  module Dudes
    describe Talk::Loops::Schedule do
      let(:sut) { described_class.new(carried, own, parent) }
      let(:carried) { [] }
      let(:own) { [] }
      let(:parent) { [] }
      let(:tide) { { 'cron' => '*/10 * * * *', 'prompt' => 'check the tide' } }
      let(:dune) { { 'cron' => '7 * * * *', 'prompt' => 'sweep the dunes' } }
      let(:quote) do
        message('type' => 'text', 'text' => 'grep session_cron_carry')
      end

      def carry(tasks)
        list = tasks.map do |id, task|
          task.merge('id' => id, 'recurring' => true)
        end
        attachment = { 'type' => 'session_cron_carry', 'tasks' => list }
        JSON.generate('attachment' => attachment)
      end

      def message(*items)
        JSON.generate('message' => { 'content' => items })
      end

      def use(tool, name, input)
        item = { 'type' => 'tool_use', 'id' => tool, 'name' => name }
        message(item.merge('input' => input))
      end

      def result(tool, reply)
        message(
          'type' => 'tool_result', 'tool_use_id' => tool, 'content' => reply
        )
      end

      def create(id, task)
        [
          use("toolu_#{id}", 'CronCreate', task.merge('recurring' => true)),
          result("toolu_#{id}", "Scheduled recurring job #{id} (soon).")
        ]
      end

      def delete(id) = use('toolu_del', 'CronDelete', { 'id' => id })

      def cron_delete(id)
        { 'name' => 'CronDelete', 'input' => { 'id' => id } }
      end

      context 'with no lines' do
        it('has no task') { expect(sut.call).to eq({}) }
      end

      context 'with a carried cron' do
        let(:carried) { [carry('a1' => tide)] }

        it('has it') { expect(sut.call).to eq('a1' => tide) }

        context 'when a later line quotes the carry word' do
          let(:carried) { [carry('a1' => tide), quote] }

          it('still has it') { expect(sut.call).to eq('a1' => tide) }
        end

        context 'when the session creates one more' do
          let(:own) { create('b2', dune) }

          it('has both') { expect(sut.call).to eq('a1' => tide, 'b2' => dune) }
        end
      end

      context 'with two carried crons' do
        let(:both) { carry('a1' => dune, 'b2' => tide) }
        let(:carried) { [both] }

        context 'when a later carried line deletes one' do
          let(:carried) { [both, delete('a1')] }

          it('has the other') { expect(sut.call).to eq('b2' => tide) }
        end

        context 'when the parent deletes one' do
          let(:parent) { [delete('a1')] }

          it('has the other') { expect(sut.call).to eq('b2' => tide) }
        end

        context 'when one carried line deletes both' do
          let(:carried) do
            [both, message(cron_delete('a1'), cron_delete('b2'))]
          end

          it('has no task') { expect(sut.call).to eq({}) }
        end
      end

      context 'with a created cron' do
        context 'when it is deleted' do
          let(:own) { [*create('a1', tide), delete('a1')] }

          it('has no task') { expect(sut.call).to eq({}) }
        end

        context 'when its delete fails' do
          let(:failure) { result('toolu_del', "No scheduled job with id 'a1'") }
          let(:own) { [*create('a1', tide), delete('a1'), failure] }

          it('has no task') { expect(sut.call).to eq({}) }
        end

        context 'when a later line quotes the carry word' do
          let(:own) { [*create('a1', tide), quote] }

          it('still has it') { expect(sut.call).to eq('a1' => tide) }
        end

        context 'when a later carry leaves it out' do
          let(:own) { [*create('a1', dune), carry('b2' => tide)] }

          it('has only the carried one') do
            expect(sut.call).to eq('b2' => tide)
          end
        end

        context 'when it comes after a carry' do
          let(:own) do
            [*create('a1', dune), carry('b2' => tide), *create('c3', dune)]
          end

          it 'has the carried one and the new one' do
            expect(sut.call).to eq('b2' => tide, 'c3' => dune)
          end
        end
      end
    end
  end
end
