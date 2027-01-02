require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/usage/disk/lock'

module Dude
  module Usage
    module Disk
      describe Lock do
        let(:lock) { described_class.new('/dew/disk.lock') }
        let(:now) { Time.at(10_000) }

        describe 'start' do
          let(:age) { 3600 }
          let(:stat) { Object.new }

          before do
            stub(Clock).now { now }
            stub(Files).seen('/dew/disk.lock') { stat }
            stub(stat).mtime { now - age }
            stub(Files).mkdir_p('/dew')
            stub(Files).write('/dew/disk.lock', '', mode: 'w')
          end

          it('goes after an hour') { expect(lock.start { :on }).to eq(:on) }

          context 'under an hour' do
            let(:age) { 3599 }

            it('waits') { expect(lock.start { :on }).to be_nil }
          end

          context 'with no lock' do
            before do
              stub(Files).seen('/dew/disk.lock') { nil }
            end

            it('goes') { expect(lock.start { :on }).to eq(:on) }
          end
        end

        describe 'hold' do
          let(:file) { Object.new }
          let(:free) { 0 }

          before do
            mock(Files).mkdir_p('/dew')
            stub(Files).open_lock('/dew/disk.lock') do |*, &block|
              block.call(file)
            end
            stub(Files).try_lock(file) { free }
          end

          it('runs alone') { expect(lock.hold { :on }).to eq(:on) }

          context 'when held' do
            let(:free) { false }

            it('does not run') { expect(lock.hold { :on }).to be_nil }
          end
        end

        describe 'wait' do
          let(:file) { Object.new }

          before do
            mock(Files).mkdir_p('/dew')
            stub(Files).open_lock('/dew/disk.lock') do |*, &block|
              block.call(file)
            end
            mock(Files).lock(file)
          end

          it('waits for the lock') { lock.wait }
        end
      end
    end
  end
end
