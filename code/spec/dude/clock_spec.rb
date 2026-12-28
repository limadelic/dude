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
      it('runs the block and gives its value') do
        expect(described_class.timeout(2) { :value }).to eq(:value)
      end

      context 'when the time is over' do
        before { mock(Timeout).timeout(2) { raise Timeout::Error } }

        let(:timed) { described_class.timeout(2) { 1 } }

        it('raises Timeout::Error to the caller') do
          expect { timed }.to raise_error(Timeout::Error)
        end
      end
    end
  end
end
