require_relative '../../spec_helper'
require_relative '../../../lib/dude/disk/hdd'

module Dude
  module Disk
    describe Hdd do
      let(:launcher) { Object.new }
      let(:measured) { Object.new }
      let(:run) { described_class.new(measured, launcher).run }

      before { mock(launcher).start }

      context 'with a measurement' do
        before do
          stub(Report).new(measured) { 'free  116 GB' }
          mock(terminal).puts('free  116 GB')
        end

        it('prints it') { run }
      end

      context 'with none' do
        let(:measured) { nil }

        before { mock(terminal).puts('no measurement yet') }

        it('says so') { run }
      end
    end
  end
end
