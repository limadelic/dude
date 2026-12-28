require_relative '../spec_helper'
require_relative '../../lib/dude/shell'

describe Dude::Shell do
  include RR::DSL

  let(:sut) { described_class }

  describe '.folder?' do
    it('knows a folder') { expect(sut.folder?(__dir__)).to be true }
    it('knows a file') { expect(sut.folder?(__FILE__)).to be false }
  end

  describe '.capture3' do
    let(:status) { Object.new }
    let(:captured) { sut.capture3(*argv, chdir: chdir) }
    let(:argv) { ['sh'] }
    let(:chdir) { '.' }

    before { stub(Process).last_status { status } }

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

      it('raises ENOENT') { expect { captured }.to raise_error(Errno::ENOENT) }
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

  describe '.capture2e' do
    let(:status) { Object.new }
    let(:captured) { sut.capture2e('sh') }

    before do
      stub(Process).last_status { status }
      mock(IO).popen(
        [{}, 'sh'], 'r', chdir: '.', in: File::NULL, err: [:child, :out]
      ) { StringIO.new("out and err\n") }
    end

    it('joins err into out') { expect(captured.first).to eq "out and err\n" }
    it('returns the status') { expect(captured.last).to be status }
  end

  describe '.run' do
    before { mock(Kernel).system('sh', chdir: '.') { true } }

    it('runs on the terminal') { expect(sut.run('sh')).to be true }
  end

  describe 'include Shell' do
    let(:object) { Object.new.extend(described_class) }

    before { mock(Kernel).system('sh', chdir: '.') { true } }

    it('passes run on to Shell') { expect(object.send(:run, 'sh')).to be true }
  end

  describe '.drain' do
    let(:io) { Object.new }
    let(:drain) { sut.drain(io) }

    before do
      mock(io).read { raise Interrupt }
      mock(io).close
    end

    it('closes io on Interrupt') { expect { drain }.to raise_error(Interrupt) }
  end
end
