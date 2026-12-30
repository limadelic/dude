require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/sleep/run/id'

module Dude
  module Dudes
    module Sleep
      module Run
        describe Id do
          let(:folder) { '/fixture/dom/fig' }
          let(:job) { '1a2b3c4d' }
          let(:argv) do
            ['--bg', '--name', 'robin', 'hi']
          end
          let(:out) { "backgrounded · #{job} · robin\n" }
          let(:message) { 'claude gave no job id' }

          def launch = described_class.launch(*argv, chdir: folder)

          context 'when claude backgrounds a job' do
            before { mock(Claude::Cli).start(*argv, chdir: folder) { out } }

            it('gives the id of the job') { expect(launch).to eq job }
          end

          context 'when claude gives no job id' do
            let(:out) { "no job here\n" }

            before { stub(Claude::Cli).start(*argv, chdir: folder) { out } }

            it 'raises that claude gave no job id' do
              expect { launch }.to raise_error(Claude::Failure::Failed, message)
            end
          end
        end
      end
    end
  end
end
