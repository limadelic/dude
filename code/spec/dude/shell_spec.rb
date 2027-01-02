require_relative '../spec_helper'
require_relative '../../lib/dude/shell'

module Dude
  describe Shell do
    describe '.capture3' do
      let(:status) { Object.new }
      let(:captured) { described_class.capture3(*argv, chdir: chdir) }
      let(:argv) { ['sh'] }
      let(:chdir) { '.' }

      before do
        stub(Process).last_status { status }
        mock(Files).tempfile('claude') { |&block| block.call(StringIO.new) }
      end

      context 'when the child prints' do
        before do
          mock(IO).popen(
            [{}, 'sh'], 'r', chdir: '.', in: File::NULL, err: anything
          ) do |_argv, _mode, opts|
            opts[:err].write("err\n")
            StringIO.new("out\n")
          end
        end

        it('returns stdout') { expect(captured.first).to eq "out\n" }
        it('sends the errors to a file') { expect(captured[1]).to eq "err\n" }
        it('returns the status') { expect(captured.last).to be status }
      end

      context 'when the program is not there' do
        let(:argv) { ['no_such_program_xyz'] }

        before do
          mock(IO).popen(
            [{}, 'no_such_program_xyz'], 'r',
            chdir: '.', in: File::NULL, err: anything
          ) { raise Errno::ENOENT }
        end

        it('gives nil') { expect(captured).to be_nil }
      end

      context 'when a folder is given' do
        let(:argv) { ['pwd', '-P'] }
        let(:chdir) { '/' }

        before do
          mock(IO).popen(
            [{}, 'pwd', '-P'], 'r',
            chdir: '/', in: File::NULL, err: anything
          ) { StringIO.new("/\n") }
        end

        it('runs in it') { expect(captured.first).to eq "/\n" }
      end

      context 'when dude has text on its stdin' do
        let(:argv) { ['cat'] }

        before do
          mock(IO).popen(
            [{}, 'cat'], 'r', chdir: '.', in: File::NULL, err: anything
          ) { StringIO.new('') }
        end

        it('gets an empty stdin that ends') { expect(captured.first).to eq '' }
      end
    end

    describe '.capture2' do
      before { stub(Process).last_status { Object.new } }

      context 'when the command has no env' do
        before do
          mock(IO).popen([{}, 'sh'], 'r', chdir: '.', in: File::NULL) do
            StringIO.new("out\n")
          end
        end

        it('returns stdout') do
          expect(described_class.capture2('sh').first).to eq "out\n"
        end
      end

      context 'when the first argument is an env hash' do
        before do
          mock(IO).popen(
            [{ 'LANG' => 'C' }, 'sh'], 'r', chdir: '.', in: File::NULL
          ) { StringIO.new('') }
        end

        it('passes the env on') do
          described_class.capture2({ 'LANG' => 'C' }, 'sh')
        end
      end

      context 'when the program is not there' do
        let(:program) { 'no_such_program' }

        before do
          mock(IO).popen(
            [{}, program], 'r', chdir: '.', in: File::NULL
          ) { raise Errno::ENOENT }
        end

        it('gives nil') { expect(described_class.capture2(program)).to be_nil }
      end
    end

    describe '.capture2e' do
      let(:status) { Object.new }
      let(:captured) { described_class.capture2e('sh') }

      context 'when the program is there' do
        before do
          stub(Process).last_status { status }
          mock(IO).popen(
            [{}, 'sh'], 'r', chdir: '.', in: File::NULL, err: [:child, :out]
          ) { StringIO.new("out and err\n") }
        end

        it('joins err into out') do
          expect(captured.first).to eq "out and err\n"
        end
        it('returns the status') { expect(captured.last).to be status }
      end

      context 'when the program is not there' do
        let(:program) { 'no_such_program' }

        before do
          mock(IO).popen(
            [{}, program], 'r',
            chdir: '.', in: File::NULL, err: [:child, :out]
          ) { raise Errno::ENOENT }
        end

        it('gives nil') { expect(described_class.capture2e(program)).to be_nil }
      end
    end

    describe '.run' do
      before { mock(Kernel).system('sh', chdir: '.') { true } }

      subject(:ran) { described_class.run('sh') }

      it('runs on the terminal') { expect(ran).to be true }
    end

    describe '.launch' do
      context 'when the folder is given' do
        before { mock(Process).spawn('sh', chdir: '.') { 7 } }

        subject(:pid) { described_class.launch('sh', chdir: '.') }

        it('gives the pid') { expect(pid).to eq 7 }
      end

      context 'when it launches' do
        before { mock(Process).spawn('sh') { 7 } }

        it('passes launch on') { expect(described_class.launch('sh')).to eq 7 }
      end
    end

    describe '.launch_quiet' do
      let(:streams) { { in: File::NULL, out: File::NULL, err: File::NULL } }

      before { mock(Process).spawn('sh', **streams, pgroup: true) { 7 } }

      it('gives the pid, with the streams to null') do
        expect(described_class.launch_quiet('sh', pgroup: true)).to eq 7
      end
    end

    describe '.wait' do
      let(:status) { Object.new }

      before { mock(Process).wait2(7) { [7, status] } }

      it('gives the status') { expect(described_class.wait(7)).to be status }
    end

    describe '.kill' do
      before { mock(Process).kill('TERM', 7) }

      it('sends the signal') { described_class.kill('TERM', 7) }
    end

    describe '.alive?' do
      context 'when the pid is there' do
        before { mock(Process).kill(0, 7) }

        it('is true') { expect(described_class.alive?(7)).to be true }
      end

      context 'when the pid is gone' do
        before { mock(Process).kill(0, 7) { raise Errno::ESRCH } }

        it('is false') { expect(described_class.alive?(7)).to be false }
      end
    end

    describe '.leader?' do
      context 'when the pid leads its group' do
        before { mock(Process).getpgid(7) { 7 } }

        it('is true') { expect(described_class.leader?(7)).to be true }
      end

      context 'when the pid is gone' do
        before { mock(Process).getpgid(7) { raise Errno::ESRCH } }

        it('is false') { expect(described_class.leader?(7)).to be false }
      end
    end

    describe '.set_group' do
      before { mock(Process).setpgrp }

      it('puts the process in its own group') { described_class.set_group }
    end

    describe '.signal_group' do
      before { mock(Process).kill('TERM', -7) }

      it('sends the signal to the group') do
        described_class.signal_group('TERM', 7)
      end
    end

    describe '.signal_group when the group is gone' do
      before { mock(Process).kill('KILL', -7) { raise Errno::ESRCH } }

      it('takes no error') do
        expect { described_class.signal_group('KILL', 7) }.not_to raise_error
      end
    end

    describe '.options' do
      it('has no err') do
        expect(described_class.options('.', nil).keys).to eq %i[chdir in]
      end
    end

    describe '.pid' do
      before { mock(Process).pid { 7 } }

      it('gives the pid') { expect(described_class.pid).to eq 7 }
    end

    describe '.group' do
      before { mock(Process).getpgrp { 8 } }

      it('gives the group') { expect(described_class.group).to eq 8 }
    end

    describe '.detach' do
      before { mock(Process).detach(7) { Thread.new {} } }

      it('detaches the pid') { described_class.detach(7) }
      subject(:thread) { described_class.detach(7) }

      it('gives the thread') { expect(thread).to be_a Thread }
    end

    describe '.trap' do
      before { mock(Signal).trap('TERM', 'IGNORE') }

      it('sets the handler') { described_class.trap('TERM', 'IGNORE') }
    end

    describe '.at_exit' do
      before { mock(Kernel).at_exit { nil } }

      it('gives the hook to Kernel') { described_class.at_exit { nil } }
    end

    describe '.stop' do
      context 'when the process is there' do
        before { mock(Process).kill('TERM', 7) }

        it('sends TERM') { described_class.stop(7) }
      end

      context 'when the pid ended before the signal' do
        before { mock(Process).kill('TERM', 7) { raise Errno::ESRCH } }

        subject(:stop) { described_class.stop(7) }

        it('takes no error') { expect { stop }.not_to raise_error }
        it('gives nil') { expect(described_class.stop(7)).to be_nil }
      end
    end

    describe '.background' do
      let(:reader) { StringIO.new }
      let(:writer) { StringIO.new }

      before do
        stub(Process).fork { 42 }
        mock(Process).detach(42)
        stub(IO).pipe { [reader, writer] }
        mock(writer).close.ordered
        mock(reader).read.ordered
      end

      it('detaches the process it forks') do
        described_class.background('name') { nil }
      end
      it('closes its end before it reads') do
        described_class.background('name') { nil }
      end
    end

    describe '.drain' do
      let(:io) { Object.new }
      let(:drain) { described_class.drain(io) }

      before do
        mock(io).read { raise Interrupt }
        mock(io).close
      end

      it('closes io on Interrupt') do
        expect { drain }.to raise_error(Interrupt)
      end
    end
  end
end
