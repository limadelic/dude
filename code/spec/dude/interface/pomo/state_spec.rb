require_relative '../../../spec_helper'
require 'dude/interface/pomo/state'

module Dude
  module Interface
    module Pomo
      describe State do
        let(:fetched) { '/x/pomo.status' }
        let(:sut) { described_class.new }
        let(:status) { '/x/pomo.status' }
        let(:lock) { '/x/pomo.lock' }

        before do
          stub(Env).fetch('POMO_STATUS_FILE', '/tmp/pomo.status') { fetched }
        end

        it 'reads the status file from POMO_STATUS_FILE' do
          expect(sut.status_path).to eq(status)
        end

        it 'keeps the lock beside the status file with .lock' do
          expect(sut.lock_path).to eq(lock)
        end

        context 'with no POMO_STATUS_FILE' do
          let(:fetched) { '/tmp/pomo.status' }

          it 'defaults the status file to /tmp/pomo.status' do
            expect(sut.status_path).to eq('/tmp/pomo.status')
          end

          it 'defaults the lock to /tmp/pomo.lock' do
            expect(sut.lock_path).to eq('/tmp/pomo.lock')
          end
        end

        describe '#active?' do
          context 'with a status file' do
            before { stub(Files).exist?(status) { true } }

            it('is active') { expect(sut.active?).to be true }
          end

          context 'with no status file' do
            before { stub(Files).exist?(status) { false } }

            it('is not active') { expect(sut.active?).to be false }
          end
        end

        describe '#read' do
          context 'with no status file' do
            before { stub(Files).exist?(status) { false } }

            it 'is nil' do
              expect(sut.read).to be_nil
            end
          end

          context 'with a status file' do
            before { stub(Files).exist?(status) { true } }

            context 'with a transitioning status' do
              before do
                stub(Files).read(status) { "transitioning|1700000000|2\n" }
              end

              it 'is nil' do
                expect(sut.read).to be_nil
              end
            end

            context 'with a work status of round 3' do
              before { stub(Files).read(status) { "work|1700000000|3\n" } }

              it 'reads the label, the end time and the round' do
                expect(sut.read).to eq(['work', 1_700_000_000, 3])
              end
            end

            context 'with a break status with no round' do
              before { stub(Files).read(status) { 'break|1700000300' } }

              it 'takes the round as 1' do
                expect(sut.read).to eq(['break', 1_700_000_300, 1])
              end
            end

            context 'with a long break of round 4' do
              before do
                stub(Files).read(status) { "long break|1700000900|4\n" }
              end

              it 'reads the long break with its end time and round' do
                expect(sut.read).to eq(['long break', 1_700_000_900, 4])
              end
            end
          end
        end

        describe '#write' do
          context 'with a work phase of round 2' do
            before { mock(Files).write(status, "work|1700000000|2\n") }

            it 'writes one line of label, end time and round' do
              sut.write('work', 1_700_000_000, 2)
            end
          end

          context 'with a long break of round 4' do
            before { mock(Files).write(status, "long break|1700000900|4\n") }

            it 'writes the long break with its end time and round' do
              sut.write('long break', 1_700_000_900, 4)
            end
          end
        end

        describe 'lock' do
          context 'with no lock file' do
            before { stub(Files).exist?(lock) { false } }

            it 'has no pid' do
              expect(sut.locked_pid).to be_nil
            end
          end

          context 'with pid 4242 locked' do
            before do
              stub(Files).exist?(lock) { true }
              stub(Files).read(lock) { "4242\n" }
            end

            it 'reads back the pid it wrote' do
              expect(sut.locked_pid).to eq(4242)
            end
          end

          context 'with pid 4242 to lock' do
            before { mock(Files).write(lock, "4242\n") }

            it 'writes the lock beside the status file' do
              sut.lock(4242)
            end
          end
        end

        describe '#clear' do
          context 'with a status and a lock' do
            before do
              stub(Files).exist? { true }
              mock(Files).delete(status)
              mock(Files).delete(lock)
            end

            it 'takes the status and the lock away' do
              sut.clear
            end
          end

          context 'with no file' do
            before do
              stub(Files).exist? { false }
              dont_allow(Files).delete
            end

            it 'does nothing' do
              sut.clear
            end
          end
        end
      end
    end
  end
end
