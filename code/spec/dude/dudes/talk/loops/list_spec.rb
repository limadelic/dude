require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/talk/loops/list'

module Dude
  module Dudes
    describe Talk::Loops::List do
      let(:sut) { described_class.new(jobs, agents, line, remove) }
      let(:jobs) { Object.new }
      let(:agents) { Object.new }
      let(:line) { Object.new }
      let(:remove) { Object.new }
      let(:state) do
        {
          'sessionId' => '1f23195b-1111', 'name' => 'reef.kelp',
          'inFlight' => { 'kinds' => ['session_cron'] }
        }
      end
      let(:states) { [['/jobs/kelp', state]] }
      let(:live) { [{ 'id' => '1f23195b' }] }
      let(:carried) { [carry('b2' => tide)] }
      let(:transcripts) { {} }
      let(:tide) { { 'cron' => '*/10 * * * *', 'prompt' => 'check the tide' } }
      let(:dune) { { 'cron' => '*/15 * * * *', 'prompt' => 'sweep the dunes' } }
      let(:tides) { ['1  reef.kelp  Every 10 minutes  check the tide'] }
      let(:dunes) { ['1  reef.kelp  Every 15 minutes  sweep the dunes'] }

      before do
        stub(jobs).states { states }
        stub(jobs).carry('/jobs/kelp') { carried }
        stub(jobs).transcript { |id| transcripts.fetch(id, []) }
        stub(agents).rows { live }
        stub(line).first { |prompt| prompt }
        stub(line).fit { |text| text }
      end

      def carry(tasks)
        list = tasks.map { |id, task| task.merge('id' => id) }
        attachment = { 'type' => 'session_cron_carry', 'tasks' => list }
        JSON.generate('attachment' => attachment)
      end

      def delete(id)
        item = {
          'type' => 'tool_use', 'name' => 'CronDelete',
          'input' => { 'id' => id }
        }
        JSON.generate('message' => { 'content' => [item] })
      end

      def create(id, task)
        use = { 'type' => 'tool_use', 'id' => 'toolu', 'name' => 'CronCreate' }
        reply = "Scheduled recurring job #{id} (soon)."
        done = { 'tool_use_id' => 'toolu', 'content' => reply }
        [use.merge('input' => task), done.merge('type' => 'tool_result')]
          .map { |item| JSON.generate('message' => { 'content' => [item] }) }
      end

      describe '#call' do
        it 'shows the name, the period in words and the prompt of a loop' do
          expect(sut.call).to eq(tides)
        end

        context 'with no jobs' do
          let(:states) { [] }

          it('shows nothing') { expect(sut.call).to eq([]) }
        end

        context 'with a job that has no loops' do
          let(:carried) { [] }

          it('shows nothing') { expect(sut.call).to eq([]) }
        end

        context 'with a job of another kind' do
          before { state['inFlight']['kinds'] = ['bash'] }

          it('shows nothing') { expect(sut.call).to eq([]) }
        end

        context 'with a job that is not live' do
          let(:live) { [] }

          it('shows nothing') { expect(sut.call).to eq([]) }
        end

        context 'with a job that has no name' do
          let(:named) { [{ 'id' => '1f23195b', 'name' => 'reef.kelp' }] }

          before do
            state.delete('name')
            stub(agents).rows('--all') { named }
          end

          it('takes the name from all agents') { expect(sut.call).to eq(tides) }
        end

        context 'with a loop in the transcript of the session' do
          let(:carried) { [] }
          let(:transcripts) { { '1f23195b-1111' => [carry('a1' => dune)] } }

          it('shows it') { expect(sut.call).to eq(dunes) }

          context 'when the session was cleared' do
            let(:transcripts) do
              {
                '1f23195b-1111' => [carry('a1' => tide)],
                'b057e923-1111' => [carry('b2' => dune)]
              }
            end

            before { state['resumeSessionId'] = 'b057e923-1111' }

            it 'shows the loop of the session that runs now' do
              expect(sut.call).to eq(dunes)
            end
          end
        end

        context 'with a carried loop and a created one' do
          let(:transcripts) { { '1f23195b-1111' => create('c3', dune) } }
          let(:both) do
            [
              '1  reef.kelp  Every 10 minutes  check the tide',
              '2  reef.kelp  Every 15 minutes  sweep the dunes'
            ]
          end

          it('shows both') { expect(sut.call).to eq(both) }
        end

        context 'with a loop that the fork parent deleted' do
          let(:carried) { [carry('a1' => dune, 'b2' => tide)] }
          let(:transcripts) { { 'a938a3bf-1111' => [delete('a1')] } }

          before { state['forkParentSessionId'] = 'a938a3bf-1111' }

          it('leaves it out') { expect(sut.call).to eq(tides) }
        end

        context 'with two loops of the same time and prompt' do
          let(:carried) { [carry('a1' => tide, 'b2' => tide)] }

          it('shows one') { expect(sut.call).to eq(tides) }
        end

        context 'with loops out of order' do
          let(:carried) { [carry('b2' => tide, 'a1' => dune)] }
          let(:lines) do
            [
              '1  reef.kelp  Every 15 minutes  sweep the dunes',
              '2  reef.kelp  Every 10 minutes  check the tide'
            ]
          end

          it('numbers them by id') { expect(sut.call).to eq(lines) }

          context 'when it is called again' do
            before { sut.call }

            it('gives the same numbers') { expect(sut.call).to eq(lines) }
          end
        end

        context 'with picked rows' do
          let(:picked) { [['dune.sage', 'At 9:00 AM', 'sweep', 'a1', '1f23']] }
          let(:sage) { ['1  dune.sage  At 9:00 AM  sweep'] }

          it('shows only them') { expect(sut.call(picked)).to eq(sage) }
        end

        context 'with a prompt of many lines' do
          let(:lines) { "\n  \ncheck the tide\nthen the moon" }

          before do
            tide['prompt'] = lines
            mock(line).first(lines) { 'check the tide' }
          end

          it('shows its first line') { expect(sut.call).to eq(tides) }
        end

        context 'with a row wider than the terminal' do
          let(:cut) { '1  reef.kelp  Every 10 minutes' }

          before { mock(line).fit(tides.first) { cut } }

          it('shows what fits') { expect(sut.call).to eq([cut]) }
        end
      end

      describe '#names' do
        it 'gives the name of each row' do
          expect(sut.names(nil)).to eq(['reef.kelp'])
        end

        context 'with a job that has no name and no agent row' do
          before do
            state.delete('name')
            stub(agents).rows('--all') { [] }
          end

          it('gives no name') { expect(sut.names(nil)).to eq([nil]) }
        end
      end

      describe '#clear' do
        let(:remover) { Object.new }
        let(:picked) { [['reef.kelp', 'At 9:00 AM', 'sweep', 'a1', '1f23']] }

        before { stub(remove).new(picked) { remover } }

        context 'when every loop is removed' do
          before { stub(remover).call([1]) { [true] } }

          it('is true') { expect(sut.clear(picked, [1])).to be true }
        end

        context 'when a loop is not removed' do
          before { stub(remover).call([1]) { [false] } }

          it('is false') { expect(sut.clear(picked, [1])).to be false }
        end

        context 'when a loop number is not listed' do
          before do
            stub(remover).call([9]) do
              raise Talk::Loops::Remove::Error, 'no loop 9'
            end
            mock(Terminal).warn('no loop 9')
          end

          it('is false') { expect(sut.clear(picked, [9])).to be false }

          it('prints the error') { sut.clear(picked, [9]) }
        end
      end
    end
  end
end
