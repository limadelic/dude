require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/sleep/run/row'

module Dude
  module Dudes
    module Sleep
      module Run
        describe Row do
          let(:wren) do
            {
              'id' => '7f1a2b30', 'name' => 'wren',
              'sessionId' => '7f1a2b30-3001'
            }
          end
          let(:fig) do
            {
              'id' => '7f1a2b31', 'name' => 'fig',
              'sessionId' => '7f1a2b31-3001'
            }
          end
          let(:rows) { [fig, wren] }

          describe '.find' do
            let(:found) { described_class.find(rows, session, name) }
            let(:session) { '7f1a2b30-3001' }
            let(:name) { 'wren' }

            it('finds the row of the exact session') do
              expect(found).to eq(wren)
            end

            context 'without a session' do
              let(:session) { nil }

              it('finds nothing') { expect(found).to be_nil }
            end

            context 'with another session of the same job id' do
              let(:session) { '7f1a2b30-3009' }

              it('finds the row of the name') { expect(found).to eq(wren) }

              context 'when the name is another dude' do
                let(:name) { 'fig' }

                it('finds nothing') { expect(found).to be_nil }
              end
            end

            context 'with a live job that has no session' do
              before { wren['sessionId'] = nil }

              it('finds it by the job id') { expect(found).to eq(wren) }
            end

            context 'when neither the session nor the job id is there' do
              let(:session) { '1a2b3c4d-0' }

              it('finds nothing') { expect(found).to be_nil }
            end

            context 'with two live jobs of the dude' do
              let(:busy) { Claude.busy }
              let(:msg) { 'wren has 2 sessions: 7f1a2b31, 7f1a2b30' }

              before { fig['name'] = 'wren' }

              it('refuses, names both') do
                expect { found }.to raise_error(busy, msg)
              end
            end

            context 'with the session of a stopped job of a live dude' do
              let(:session) { 's1-1' }
              let(:rows) { [wren, stopped] }
              let(:stopped) do
                wren.merge(
                  'id' => 's1', 'sessionId' => session, 'state' => 'stopped'
                )
              end

              it('finds the stopped job') { expect(found).to eq(stopped) }
            end
          end

          describe '.session' do
            let(:session) { described_class.session(rows, name, 'old') }
            let(:name) { 'wren' }

            it 'gives the session of the live job of the name' do
              expect(session).to eq('7f1a2b30-3001')
            end

            context 'when the live job has no session' do
              before { wren['sessionId'] = nil }

              it('gives the id') { expect(session).to eq('old') }
            end

            context 'when no job has the name' do
              let(:name) { 'moth' }

              it('gives the id') { expect(session).to eq('old') }
            end
          end
        end
      end
    end
  end
end
