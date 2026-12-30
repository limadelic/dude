require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/birth/jobs'

module Dude
  module Dudes
    module Birth
      describe Jobs do
        let(:missing) { Claude::Failure::Missing }
        let(:sut) { described_class.new('robin', agents, claude) }
        let(:agents) { Object.new }
        let(:claude) { Object.new }
        let(:old) { [{ 'id' => 'job1', 'name' => 'robin' }] }
        let(:fresh) { [{ 'id' => 'job9', 'name' => 'robin' }] }

        def stops(runner, error = nil)
          mock(runner).run('stop', 'job9') do
            raise(error, 'no job') if error
          end.ordered
          mock(runner).run('rm', 'job9').ordered
        end

        def listed_after = mock(agents).rows('--all') { old + fresh }.ordered

        describe '#drop' do
          context 'with no jobs noted' do
            before { dont_allow(agents).rows('--all') }

            it('stops nothing') { expect(sut.drop).to eq([]) }
          end

          context 'with the jobs noted' do
            before do
              mock(agents).rows('--all') { old }.ordered
              sut.note
            end

            context 'when claude stops the job' do
              before do
                listed_after
                stops(claude)
              end

              it('stops and removes only the new job') { sut.drop }
            end

            context 'when another session is new' do
              let(:fresh) { [{ 'id' => 'other', 'name' => 'walter' }] }

              before { listed_after }

              it('leaves it alone') { expect(sut.drop).to eq([]) }
            end

            context 'when claude fails on the stop' do
              before do
                listed_after
                stops(claude, Claude::Failure::Failed)
              end

              it('removes the job after a failed stop') { sut.drop }
            end

            context 'when claude is gone on the stop' do
              before do
                listed_after
                stops(claude, Claude::Failure::Missing)
              end

              it('returns the removed job') { expect(sut.drop).to eq(%w[job9]) }
            end

            context 'when the list is gone' do
              before do
                mock(agents).rows('--all') { raise(missing) }.ordered
              end

              it('stops nothing once the list is gone') do
                expect(sut.drop).to eq([])
              end
            end
          end

          context 'with no claude given' do
            let(:sut) { described_class.new('robin', agents) }

            before do
              mock(agents).rows('--all') { old }.ordered
              sut.note
              listed_after
              stops(Claude::Cli)
            end

            it('runs the claude') { sut.drop }
          end
        end

        describe '#note' do
          context 'with no agents given' do
            let(:sut) { described_class.new('robin') }

            before do
              mock(Claude::Agents).new { agents }
              mock(agents).rows('--all') { old }
            end

            it('notes the jobs of the agents') do
              expect(sut.note).to eq(%w[job1])
            end
          end
        end
      end
    end
  end
end
