require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/interface/commands/views/check_view'

module Dude
  module Interface
    module Commands
      module Views
        describe CheckView do
          let(:sut) { described_class.new(words, registry) }
          let(:words) { %w[@ fig.finch] }
          let(:registry) { Object.new }
          let(:roster) do
            { 'fig.finch' => { 'dom' => 'fig', 'type' => 'solo' } }
          end
          let(:report) { Object.new }
          let(:lines) do
            ['ok state: idle pid 4242', 'ok local: /fixture/CLAUDE.local.md']
          end

          before do
            stub(registry).roster { roster }
            stub(Local::Checks::Report).new('fig.finch', roster) { report }
            stub(report).call { lines }
            stub(report).ok? { true }
          end

          def run
            sut.call
          rescue SystemExit
            nil
          end

          def exit_one = having_attributes(status: 1)

          describe '#call' do
            context 'when the checks are ok' do
              before { mock(Terminal).puts(lines) }

              it('prints the check') { sut.call }
            end

            context 'when a check of the dude is not ok' do
              let(:bad) { 'bad state: no session named fig.finch' }

              before do
                stub(report).call { [bad] }
                stub(report).ok? { false }
                mock(Terminal).puts([bad])
              end

              it('prints the bad line') { run }

              it('exits 1') { expect { sut.call }.to raise_error(exit_one) }
            end
          end
        end
      end
    end
  end
end
