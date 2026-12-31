require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/birth/forks/session'

module Dude
  module Dudes
    module Birth
      module Forks
        describe Session do
          let(:failed) { Claude::Failure::Failed }
          let(:dude) { Object.new }
          let(:registry) { Object.new }
          let(:fresh) { Object.new }
          let(:jobs) { Object.new }
          let(:start) { Object.new }
          let(:waiter) { Object.new }
          let(:no_own) { 'otter ⑂ kit got no own session' }
          let(:no_log) { 'the session did not start' }
          let(:sut) { described_class.new('otter ⑂ kit', dude, registry) }

          before do
            stub(dude).name { 'otter' }
            stub(dude).id { 'o1' }
            stub(dude).dom { 'fig' }
            stub(FreshJobs).ids { ['job0'] }
            stub(FreshJobs).new('otter ⑂ kit', ['job0']) { jobs }
          end

          describe '#start' do
            let(:folder) { '/fixture/fig' }
            let(:id) { 'k9' }

            before do
              stub(Sleep::Run::ResumeFlags).loaded { fresh }
              stub(start).call { id }
              stub(StartFolder)
                .of('otter', 'fig', registry) { folder }
              stub(Launch)
                .new('otter ⑂ kit', folder, dude, fresh) { start }
            end

            it 'starts in the folder of the parent and gives the id' do
              expect(sut.start).to eq('k9')
            end

            context 'when there is no folder' do
              let(:folder) { nil }

              it do
                expect { sut.start }.to raise_error(failed, 'no folder')
              end
            end

            context 'when the session is the one of the parent' do
              let(:id) { 'o1' }

              it { expect { sut.start }.to raise_error(failed, no_own) }
            end
          end

          describe '#start with the registry it loads' do
            let(:roster) { Object.new }

            before do
              stub(Roster::Reader).new { roster }
              mock(roster).load
              stub(StartFolder)
                .of('otter', 'fig', registry) { '/fixture/fig' }
              mock(Launch)
                .new('otter ⑂ kit', '/fixture/fig', dude, roster) { start }
              stub(start).call { 'k9' }
            end

            it('starts with the registry it loads') do
              expect(sut.start).to eq('k9')
            end
          end

          describe '#wait' do
            before { stub(TranscriptWait).new('k9') { waiter } }

            context 'when the transcript is not there' do
              before { stub(waiter).call { false } }

              it do
                expect { sut.wait('k9') }.to raise_error(failed, no_log)
              end
            end

            context 'when the transcript is there' do
              before { stub(waiter).call { true } }

              it { expect { sut.wait('k9') }.not_to raise_error }
            end
          end

          describe '#drop' do
            before { mock(jobs).drop }

            it('drops the jobs') { sut.drop }
          end
        end
      end
    end
  end
end
