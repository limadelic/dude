require_relative '../spec_helper'
require_relative '../../lib/dude/terminal'
require 'stringio'
require 'thor/shell/terminal'

module Dude
  describe Terminal do
    let(:out) { StringIO.new }
    let(:err) { StringIO.new }
    let(:inside) { described_class.swap(out, err) { [$stdout, $stderr] } }
    let(:kept) { described_class.swap(out) { $stderr } }
    let(:quick) { described_class.swap(out, err) { 1 } }
    let(:failing) { described_class.swap(out, err) { raise 'boom' } rescue nil }
    let(:width) { described_class.width }

    def streams = [$stdout, $stderr]

    describe '.puts' do
      before { mock(Kernel).puts('a', 'b') }

      it('gives its arguments to Kernel.puts') do
        described_class.puts('a', 'b')
      end
    end

    describe '.print' do
      before { mock(Kernel).print('a') }

      it('gives its arguments to Kernel.print') { described_class.print('a') }
    end

    describe '.warn' do
      before { mock(Kernel).warn('a') }

      it('gives its arguments to Kernel.warn') { described_class.warn('a') }
    end

    describe '.abort' do
      before { mock(Kernel).abort('a') }

      it('gives its arguments to Kernel.abort') { described_class.abort('a') }
    end

    describe '.exit' do
      before { mock(Kernel).exit(1) }

      it('gives its argument to Kernel.exit') { described_class.exit(1) }
    end

    describe '.exit!' do
      before { mock(Kernel).exit!(1) }

      it('gives its argument to Kernel.exit!') { described_class.exit!(1) }
    end

    describe '.flush' do
      it('flushes stdout') { expect(described_class.flush).to eq($stdout) }
    end

    describe '.input' do
      it('is stdin') { expect(described_class.input).to eq($stdin) }
    end

    describe '.output' do
      it('is stdout') { expect(described_class.output).to eq($stdout) }
    end

    describe '.args' do
      it('is ARGV') { expect(described_class.args).to eq(ARGV) }
    end

    describe '.width' do
      context 'when stdout is a tty' do
        before { stub($stdout).tty? { true } }
        before { mock(Thor::Shell::Terminal).terminal_width { 80 } }

        it('gives the width of the terminal') { expect(width).to eq(80) }
      end

      context 'when stdout is not a tty' do
        before { stub($stdout).tty? { false } }

        it('gives nothing') { expect(width).to be_nil }
      end
    end

    describe '.swap' do
      it('gives the block the streams') { expect(inside).to eq([out, err]) }

      it('keeps stderr when none is given') { expect(kept).to eq($stderr) }

      it('restores the streams') { expect { quick }.not_to change { streams } }

      it('restores on a raise') { expect { failing }.not_to change { streams } }
    end

    describe '.silence' do
      before { mock(STDIN).reopen(File::NULL) }
      before { mock(STDOUT).reopen(File::NULL, 'w') }
      before { mock(STDERR).reopen(File::NULL, 'w') }

      it('sends the three streams to the null file') { described_class.silence }
    end

    describe '.read' do
      let(:tty) { false }

      before { stub($stdin).tty? { tty } }

      context 'with a pipe that sends its input' do
        before do
          stub($stdin).wait_readable(1) { $stdin }
          stub($stdin).read { '{}' }
        end

        it('reads it') { expect(described_class.read).to eq '{}' }
      end

      context 'with nothing to read' do
        before { dont_allow($stdin).read }

        context 'with an open pipe that sends nothing' do
          before { stub($stdin).wait_readable(1) { nil } }

          it('is empty') { expect(described_class.read).to eq '' }
        end

        context 'with a terminal' do
          let(:tty) { true }

          before { dont_allow($stdin).wait_readable }

          it('is empty') { expect(described_class.read).to eq '' }
        end
      end
    end
  end
end
