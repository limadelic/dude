require_relative '../../../../spec_helper'
require_relative(
  '../../../../../lib/dude/interface/grammar/entry/minion_sentence'
)

module Dude
  module Interface
    module Grammar
      module Entry
        describe MinionSentence do
          let(:sut) { described_class.new(words, nil) }
          let(:launcher) { Object.new }

          before do
            stub(Usage::Disk::Launcher).new { launcher }
            stub(launcher).start
          end

          context 'when the name is dune.sage' do
            before { mock(Minion).new('dune.sage').mock!.run }

            context 'when the name comes after minion' do
              let(:words) { %w[minion dune.sage] }

              it 'runs the minion of that dude' do
                sut.call
              end
            end

            context 'when the name comes before minion' do
              let(:words) { %w[@ dune.sage minion] }

              it 'runs the minion of that dude' do
                sut.call
              end
            end
          end

          context 'when there is no name' do
            let(:words) { %w[minion] }

            before { mock(Minion).new(nil).mock!.run }

            it 'runs the minion of no dude' do
              sut.call
            end
          end

          context 'when it is the timer' do
            let(:words) { %w[minion timer 59 999] }
            let(:timer) { Object.new }

            before do
              mock(Minion::Bash::Timer).new('59', '999') { timer }
              mock(timer).call
              dont_allow(launcher).start
            end

            it('runs the timer without the disk') { sut.call }
          end

          context 'when the minion runs' do
            let(:words) { %w[minion dune.sage] }
            let(:minion) { Object.new }

            before { stub(Minion).new('dune.sage') { minion } }

            context 'when the launcher starts after the run' do
              before do
                mock(minion).run.ordered
                mock(launcher).start.ordered
              end

              it('starts it in order') { sut.call }
            end

            context 'when the launcher fails' do
              before do
                stub(minion).run
                stub(launcher).start { raise IOError }
              end

              it('is silent') { expect { sut.call }.not_to raise_error }
            end
          end
        end
      end
    end
  end
end
