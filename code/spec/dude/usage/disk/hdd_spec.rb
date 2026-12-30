require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/usage/disk/hdd'

module Dude
  module Usage
    module Disk
      describe Hdd do
        let(:launcher) { Object.new }
        let(:measured) { Object.new }
        let(:measure) { Object.new }
        let(:lock) { Object.new }
        let(:free) { Object.new }
        let(:report) { Object.new }
        let(:loaded) { Object.new }
        let(:hdd) do
          described_class.new(measured, launcher, measure, lock, free)
        end
        let(:run) { hdd.run }

        before do
          mock(launcher).start
          stub(free).size { 116 }
          stub(Terminal).flush
          mock(Terminal).puts('free  116 GB')
        end

        context 'with a measurement' do
          before do
            stub(Report).new(measured) { report }
            stub(report).lines { ['dude  101 GB'] }
            mock(Terminal).puts('dude  101 GB')
          end

          it('prints it') { run }
        end

        context 'with none' do
          let(:measured) { nil }

          before do
            stub(measure).call do |&show|
              show.call('claude', 101.4)
              show.call('tmp', 271.3)
              true
            end
            dont_allow(lock).wait
            mock(Terminal).puts('dude  101 GB')
            mock(Terminal).puts('tmp   271 GB')
          end

          it('prints each size as it is measured') { run }
        end

        context 'with none and the lock held' do
          let(:measured) { nil }

          before do
            stub(measure).call { nil }
            mock(lock).wait
            mock(Measured).load { loaded }
            stub(Report).new(loaded) { report }
            stub(report).lines { ['dude  101 GB'] }
            mock(Terminal).puts('dude  101 GB')
          end

          it('waits, then prints the saved sizes') { run }
        end

        context 'with none, the lock held and nothing saved after the wait' do
          let(:measured) { nil }

          before do
            mock(measure).call { nil }
            mock(measure).call do |&show|
              show.call('claude', 101.4)
              true
            end
            mock(lock).wait
            mock(Measured).load { nil }
            mock(Terminal).puts('dude  101 GB')
          end

          it('measures again') { run }
        end
      end
    end
  end
end
