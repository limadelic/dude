require_relative '../../spec_helper'
require 'dude/bar'

module Dude
  class Bar
    describe Input do
      let(:io) { Object.new }
      let(:tty) { false }
      let(:sut) { described_class.new }

      before do
        stub(Terminal).input { io }
        stub(io).tty? { tty }
      end

      context 'with a pipe that sends its input' do
        before do
          stub(io).wait_readable(1) { io }
          stub(io).read { '{}' }
        end

        it('reads it') { expect(sut.read).to eq '{}' }
      end

      context 'with nothing to read' do
        before { dont_allow(io).read }

        context 'with an open pipe that sends nothing' do
          before { stub(io).wait_readable(1) { nil } }

          it('is empty') { expect(sut.read).to eq '' }
        end

        context 'with another limit' do
          let(:sut) { described_class.new(5) }

          before { mock(io).wait_readable(5) { nil } }

          it('is empty') { expect(sut.read).to eq '' }
        end

        context 'with a terminal' do
          let(:tty) { true }

          before { dont_allow(io).wait_readable }

          it('is empty') { expect(sut.read).to eq '' }
        end
      end
    end
  end
end
