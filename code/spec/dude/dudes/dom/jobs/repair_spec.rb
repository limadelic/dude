require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/dom/jobs/repair'

module Dude
  module Dudes
    module Dom
      module Jobs
        describe Repair do
          let(:sut) { described_class.new('zoo', registry, 'zoo🦁') }
          let(:registry) { Object.new }
          let(:owner) { Object.new }
          let(:owner_dom) { 'zoo' }
          let(:reader) { Object.new }
          let(:file) { Object.new }
          let(:mover) { Object.new }
          let(:jobs) { [job('/jobs/j1')] }

          def job(dir, cwd: '/z/den')
            { name: 'oak ⑂ fig', sessionId: 's1', cwd:, dir: }
          end

          def expect_move(id)
            mock(Move).new(
              'zoo', 'oak ⑂ fig', place: 'zoo🦁/den', job: id
            ) do
              mover
            end
          end

          before do
            stub(registry).doms { { 'zoo' => { 'path' => '/z' } } }
            stub(registry).parentage { owner }
            stub(owner).dom('oak ⑂ fig') { owner_dom }
            stub(Files).exist? { false }
            stub(Claude::Job::Reader).new { reader }
            stub(reader).call { jobs }
            stub(Claude::Transcript::Record).new('s1') { file }
            stub(file).exist? { true }
            stub(mover).call
          end

          describe 'a fork of the dude' do
            before { expect_move('j1') }

            it('moves the fork into its subfolder of the dom') { sut.call }
          end

          describe 'a job in a folder of no dom' do
            let(:jobs) { [job('/jobs/j1', cwd: '/elsewhere')] }

            before do
              dont_allow(Move).new
            end

            it('skips the job') { sut.call }
          end

          describe 'a job of an owner in another dom' do
            let(:owner_dom) { 'plum' }

            before { dont_allow(Move).new }

            it('skips the job') { sut.call }
          end

          describe 'a session under the home of a dom on the home' do
            let(:jobs) { [job('/jobs/j1', cwd: '/home/walter/src')] }

            before do
              stub(registry).doms { { 'zoo' => { 'path' => '/home/walter' } } }
              stub(Env).home { '/home/walter' }
              dont_allow(Move).new
            end

            it('does not touch the session') { sut.call }
          end

          describe 'two jobs' do
            let(:jobs) { [job('/jobs/j1'), job('/jobs/j2')] }

            before do
              expect_move('j1').ordered
              expect_move('j2').ordered
            end

            it('repairs every job in order') { sut.call }
          end
        end
      end
    end
  end
end
