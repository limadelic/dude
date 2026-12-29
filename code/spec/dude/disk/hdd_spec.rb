require_relative '../../spec_helper'
require_relative '../../../lib/dude/disk/hdd'

module Dude
  module Disk
    describe Hdd do
      let(:launcher) { Object.new }
      let(:measured) { Object.new }
      let(:measure) { Object.new }
      let(:lock) { Object.new }
      let(:loaded) { Object.new }
      let(:run) { described_class.new(measured, launcher, measure, lock).run }

      before { mock(launcher).start }

      context 'with a measurement' do
        before do
          stub(Report).new(measured) { 'free  116 GB' }
          mock(Terminal).puts('free  116 GB')
        end

        it('prints it') { run }
      end

      context 'with none' do
        let(:measured) { nil }

        before do
          mock(lock).wait
          mock(Measured).load { nil }
          mock(measure).call
          mock(Measured).load { loaded }
          stub(Report).new(loaded) { 'free  116 GB' }
          mock(Terminal).puts('free  116 GB')
        end

        it('waits, measures, then prints it') { run }
      end
    end
  end
end
