require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/birth/forks/fresh_jobs'

module Dude
  module Dudes
    module Birth
      module Forks
        describe FreshJobs do
          let(:sut) { described_class.new('robin', ['job0']) }
          let(:agents) { Object.new }
          let(:rows) do
            [
              { 'id' => 'job0', 'name' => 'robin' },
              { 'id' => 'job1', 'name' => 'robin' }
            ]
          end

          before do
            stub(Claude::Agents).new { agents }
            stub(agents).rows('--all') { rows }
            stub(Claude::Cli).run
          end

          context 'when a new job of the name comes' do
            before do
              mock(Claude::Cli).run('stop', 'job1').ordered
              mock(Claude::Cli).run('rm', 'job1').ordered
            end

            it('stops and removes a new job of the name') { sut.drop }
          end

          context 'when a job from before comes' do
            before do
              dont_allow(Claude::Cli).run('stop', 'job0')
              dont_allow(Claude::Cli).run('rm', 'job0')
            end

            it('never stops a job from before') { sut.drop }
          end

          context 'when a new job has another name' do
            let(:rows) { [{ 'id' => 'job2', 'name' => 'walter' }] }

            before { dont_allow(Claude::Cli).run('stop', 'job2') }

            it('never stops it') { sut.drop }
          end

          context 'when the agents are missing' do
            before do
              stub(agents).rows('--all') { raise Claude::Failure::Missing }
              dont_allow(Claude::Cli).run
            end

            it('runs nothing') { sut.drop }
          end

          context 'when stopping a job fails' do
            let(:rows) do
              [
                { 'id' => 'job1', 'name' => 'robin' },
                { 'id' => 'job2', 'name' => 'robin' }
              ]
            end

            before do
              stub(Claude::Cli).run('stop', 'job1') do
                raise Claude::Failure::Failed, 'busy'
              end
              mock(Claude::Cli).run('rm', 'job1').ordered
              mock(Claude::Cli).run('stop', 'job2').ordered
              mock(Claude::Cli).run('rm', 'job2').ordered
            end

            it('goes on to remove and stop the next job') { sut.drop }
          end
        end
      end
    end
  end
end
