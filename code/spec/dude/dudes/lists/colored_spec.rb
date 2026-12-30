require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/lists/colored'

module Dude
  module Dudes
    module Lists
      describe Colored do
        let(:sut) { described_class.new(agents, jobs) }
        let(:registry) { Object.new }
        let(:agents) { Object.new }
        let(:jobs) { Object.new }
        let(:colors) { Object.new }
        let(:roster) { { 'fig.finch' => { 'id' => 'sid-1' } } }
        let(:rows) { [{ 'name' => 'plum.finch', 'sessionId' => 'sid-2' }] }
        let(:jobs_list) { [] }
        let(:names) { sut.names(registry) }

        describe '#names' do
          let(:colored) { false }
          let(:live_colored) { false }

          before do
            stub(registry).roster { roster }
            stub(agents).rows('--all') { rows }
            stub(jobs).call { jobs_list }
            stub(SessionColors).new([]) { colors }
            stub(colors).row_colored?(roster['fig.finch'], nil) { colored }
            rows.each do |row|
              stub(colors).colored?(row['sessionId']) { live_colored }
            end
          end

          context 'when a rostered dude is colored' do
            let(:colored) { true }

            it('lists the rostered dude') { expect(names).to eq(['fig.finch']) }
          end

          context 'when a rostered dude is live' do
            let(:row) { { 'name' => 'fig.finch', 'sessionId' => 'sid-3' } }
            let(:rows) { [row] }
            before do
              mock(colors).row_colored?(roster['fig.finch'], row) { true }
            end

            it('reads the live color') { expect(names).to eq(['fig.finch']) }
          end

          context 'when a live dude has a colored session' do
            let(:live_colored) { true }

            it('lists the live dude') { expect(names).to eq(['plum.finch']) }
          end

          context 'when another row stands first' do
            let(:fig) { { 'name' => 'fig.finch', 'sessionId' => 'sid-3' } }
            let(:rows) do
              [{ 'name' => 'plum.finch', 'sessionId' => 'sid-2' }, fig]
            end
            before do
              mock(colors).row_colored?(roster['fig.finch'], fig) { true }
            end

            it('uses the row of the dude') do
              expect(names).to eq(['fig.finch'])
            end
          end

          context 'when a job runs' do
            let(:jobs_list) { [{ sessionId: 'sid-9', color: 'red' }] }
            before do
              mock(SessionColors).new(jobs_list) { colors }
            end

            it('gives the jobs to SessionColors') { expect(names).to eq([]) }
          end

          context 'when no dude is colored' do
            it('lists no dude') { expect(names).to eq([]) }
          end
        end

        describe 'with the default arguments' do
          let(:sut) { described_class.new }
          let(:color) { 'red' }
          let(:job) { { sessionId: 'sid-2', color: color } }

          before do
            stub(registry).roster { roster }
            mock(Claude::Agents).new { agents }
            mock(Claude::Job::Reader).new { jobs }
            stub(agents).rows('--all') { rows }
          end

          context 'when the job is red' do
            before { stub(jobs).call { [job] } }

            it('takes rows from Agents') { expect(names).to eq(['plum.finch']) }
          end

          context 'when the job color is the default' do
            let(:color) { 'default' }

            before { mock(jobs).call { [job] } }

            it('takes jobs from the reader') { expect(names).to eq([]) }
          end
        end
      end
    end
  end
end
