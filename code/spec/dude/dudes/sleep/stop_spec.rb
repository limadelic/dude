require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/sleep/stop'

module Dude
  module Dudes
    module Sleep
      describe Stop do
        let(:failed) { Claude::Failure::Failed }
        let(:sut) { described_class.new('robin', session) }
        let(:session) { '1f23195b-1111-4222-8333-444455556666' }
        let(:job) { '1a2b3c4d' }
        let(:row) do
          {
            'name' => 'robin', 'sessionId' => session, 'id' => job,
            'cwd' => '/fixture/dom/robin', 'pid' => 4242
          }
        end
        let(:live) { [row] }
        let(:unset) do
          { 'ANTHROPIC_MODEL' => nil, 'CLAUDE_CODE_SUBAGENT_MODEL' => nil }
        end
        let(:status) { Object.new }
        let(:ok) { true }
        let(:listed) { Object.new }
        let(:err) { '' }
        let(:out) { "stopped #{job}\n" }
        let(:seen) { [] }
        let(:order) { %i[yield stop] }

        def run = sut.call { seen << :yield }

        before do
          mock(Shell).capture2('claude', 'agents', '--json') do
            [JSON.generate(live), listed]
          end
          stub(listed).success? { true }
          stub(status).success? { ok }
        end

        context 'when the session is live' do
          before do
            mock(Files).directory?('.') { true }
            mock(Shell).capture3(
              unset, 'claude', 'stop', job, chdir: '.'
            ) do
              seen << :stop
              [out, err, status]
            end
          end

          it('stops the session by its job id in this folder') { sut.call }
          it('returns what claude printed') { expect(sut.call).to eq out }
          it('yields once') do
            expect { |b| sut.call(&b) }.to yield_control.once
          end
          it('yields before it stops') do
            expect { run }.to change { seen }.to(order)
          end

          context 'when only its id prefix is listed' do
            let(:job) { session[0, 8] }
            let(:live) do
              [
                {
                  'name' => 'robin', 'sessionId' => 'other', 'id' => job,
                  'pid' => 1
                }
              ]
            end

            it('stops it by the id prefix of the session') { sut.call }
          end

          context 'when two rows are listed' do
            let(:other) do
              {
                'name' => 'fig', 'sessionId' => 'other', 'id' => 'f1',
                'pid' => 1
              }
            end
            let(:live) { [other, row] }

            it('stops the row of its session') { sut.call }
          end

          context 'when claude fails' do
            let(:ok) { false }
            let(:err) { "starting\nno room ⑂🦦\n" }

            it('raises the last line claude printed') do
              expect { sut.call }.to raise_error(failed, 'no room ⑂🦦')
            end
          end
        end

        context 'when this folder is gone' do
          let(:text) { 'no folder .' }

          before do
            mock(Files).directory?('.') { false }
            dont_allow(Shell).capture3
          end

          it('raises no folder') do
            expect { sut.call }.to raise_error(Claude::Failure::Failed, text)
          end
        end

        context 'when nothing runs' do
          before { dont_allow(Shell).capture3 }

          context 'when the session is not live' do
            let(:live) { [] }

            it('stops nothing') { sut.call }
            it('returns nothing') { expect(sut.call).to be_nil }
            it('does not yield') do
              expect { |b| sut.call(&b) }.not_to yield_control
            end
          end

          context 'when the job of another name has its id' do
            let(:live) { [fig] }
            let(:fig) do
              {
                'name' => 'fig', 'sessionId' => 'other', 'id' => session[0, 8],
                'pid' => 1
              }
            end

            it('stops nothing for another name') { sut.call }
          end

          context 'when there is no session' do
            let(:session) { nil }

            it('stops nothing without a session') { sut.call }
          end

          context 'when the live session has no job' do
            let(:row) do
              { 'name' => 'robin', 'sessionId' => session, 'pid' => 4242 }
            end
            let(:text) { 'robin has no session' }

            it('raises no session before it stops') do
              expect { sut.call }.to raise_error(Claude::Failure::Failed, text)
            end
          end
        end
      end
    end
  end
end
