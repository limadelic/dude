require_relative '../spec_helper'
require_relative '../../lib/dude/clock'

module Dude
  describe Clock do
    describe '.now' do
      before { mock(Time).now { :time } }

      it('gives Time.now') { expect(described_class.now).to eq(:time) }
    end

    describe '.today' do
      before { mock(Date).today { :day } }

      it('gives Date.today') { expect(described_class.today).to eq(:day) }
    end

    describe '.pause' do
      before { mock(Kernel).sleep(2) }

      it('gives Kernel.sleep') { described_class.pause(2) }
    end

    describe '.timeout' do
      before { mock(Timeout).timeout(2) { :done } }

      it('gives Timeout.timeout') do
        expect(described_class.timeout(2) { 1 }).to eq(:done)
      end
    end
  end
end
