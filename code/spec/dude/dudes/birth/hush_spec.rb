require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/birth/hush'

module Dude
  module Dudes
    module Birth
      describe Hush do
        describe '.run' do
          def run_failing = Hush.run { raise 'x' }

          context 'when the old handlers are DEFAULT' do
            before do
              mock(Shell).trap('HUP') { 'DEFAULT' }
              mock(Shell).trap('TERM') { 'DEFAULT' }
              mock(Shell).trap('INT') { 'DEFAULT' }
              mock(Shell).trap('HUP', 'DEFAULT')
              mock(Shell).trap('TERM', 'DEFAULT')
              mock(Shell).trap('INT', 'DEFAULT')
            end

            it('returns the value of the block') do
              expect(Hush.run { 1 }).to eq(1)
            end
            it('lets the error out') do
              expect { run_failing }.to raise_error('x')
            end
          end

          context 'when the old handlers are procs' do
            let(:handler) { :upcase.to_proc }

            before do
              mock(Shell).trap('HUP') { handler }
              mock(Shell).trap('TERM') { handler }
              mock(Shell).trap('INT') { handler }
              mock(Shell).trap('HUP', handler)
              mock(Shell).trap('TERM', handler)
              mock(Shell).trap('INT', handler)
            end

            it('gives back the same proc') { Hush.run {} }
          end

          context 'when the old handlers are IGNORE' do
            before do
              mock(Shell).trap('HUP') { 'IGNORE' }
              mock(Shell).trap('TERM') { 'IGNORE' }
              mock(Shell).trap('INT') { 'IGNORE' }
              mock(Shell).trap('HUP', 'IGNORE').times(2)
              mock(Shell).trap('TERM', 'IGNORE').times(2)
              mock(Shell).trap('INT', 'IGNORE').times(2)
            end

            it('keeps IGNORE after the run') { Hush.run {} }
          end
        end

        describe '.set' do
          before do
            mock(Shell).trap('HUP') { 'IGNORE' }
            mock(Shell).trap('HUP', 'IGNORE')
          end

          it('ignored stays ignored') do
            expect(Hush.set('HUP')).to eq('IGNORE')
          end
        end

        describe '.set handler' do
          context 'when INT comes' do
            before do
              mock(Shell).trap('INT') { |&handler| handler.call }
              mock(Shell).trap('HUP') {}
              mock(Shell).trap('TERM') {}
              mock(Shell).trap('INT') {}
            end

            it('fires its own INT as Interrupt') do
              expect { Hush.set('INT') }.to raise_error(Interrupt, 'INT')
            end
          end

          context 'when TERM comes' do
            before do
              mock(Shell).trap('TERM') { |&handler| handler.call }
              mock(Shell).trap('HUP') {}
              mock(Shell).trap('TERM') {}
              mock(Shell).trap('INT') {}
            end

            def term_set = Hush.set('TERM')

            it('fires its own TERM, not INT') do
              expect { term_set }.to raise_error(SignalException, 'SIGTERM')
            end
          end

          context 'when HUP comes' do
            def hup = Hush.set('HUP')
            def hup_error = raise_error(SignalException, 'SIGHUP')

            before do
              mock(Shell).trap('HUP') { |&handler| handler.call }
              mock(Shell).trap('TERM') {}
              mock(Shell).trap('INT') {}
              mock(Shell).trap('HUP') {}
            end

            it('fires its own HUP, not TERM') { expect { hup }.to hup_error }
          end
        end

        describe '.quiet' do
          before do
            mock(Shell).trap('HUP') { |&handler| handler.call }
            mock(Shell).trap('TERM') {}
            mock(Shell).trap('INT') {}
          end

          it('ignores a second signal') do
            expect(Hush.quiet).to eq(%w[HUP TERM INT])
          end
        end

        describe '.fire' do
          before do
            mock(Shell).trap('HUP') {}
            mock(Shell).trap('TERM') {}
            mock(Shell).trap('INT') {}
          end

          def int_fire = Hush.fire('INT')
          def term_fire = Hush.fire('TERM')

          it('raises Interrupt') do
            expect { int_fire }.to raise_error(Interrupt)
          end
          it('raises TERM') { expect { term_fire }.to raise_error('SIGTERM') }
        end

        describe '.each' do
          let(:first) { Object.new }
          let(:last) { Object.new }

          before do
            mock(first).drop { raise IOError }
            mock(last).drop { raise Files::Refused }
          end

          def drop_all = Hush.each([first, last], &:drop)

          it('raises the first error') do
            expect { drop_all }.to raise_error(IOError)
          end
        end

        describe '.each without a failure' do
          let(:ok) { Object.new }

          before { mock(ok).drop { 'done' } }

          it('raises nothing') { expect(Hush.each([ok], &:drop)).to be_nil }
        end
      end
    end
  end
end
