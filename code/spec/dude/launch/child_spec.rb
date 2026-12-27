require_relative '../../spec_helper'
require_relative '../../../lib/dude/launch/child'

describe Dude::Launch::Child do
  let(:sut) { described_class }

  describe '.folder?' do
    it('knows a folder') { expect(sut.folder?(__dir__)).to be true }
    it('knows a file') { expect(sut.folder?(__FILE__)).to be false }
  end

  describe '.capture3' do
    let(:chdir) { '.' }
    let(:code) { 0 }
    let(:argv) { ['sh', '-c', "echo out; echo err >&2; exit #{code}"] }
    let(:captured) { sut.capture3(*argv, chdir: chdir) }
    let(:result) { [*captured.first(2), captured.last.exitstatus] }

    it 'returns stdout, stderr and the status' do
      expect(result).to eq ["out\n", "err\n", 0]
    end

    context 'when the child exits with 3' do
      let(:code) { 3 }

      it 'returns stdout, stderr and the 3' do
        expect(result).to eq ["out\n", "err\n", 3]
      end
    end

    context 'when stderr has 200 KB' do
      let(:argv) { ['sh', '-c', 'head -c 204800 /dev/zero >&2'] }

      it 'returns it whole without blocking' do
        expect(result).to eq ['', "\0" * 204_800, 0]
      end
    end

    context 'when the program is not there' do
      let(:argv) { ['no_such_program_xyz'] }

      it 'raises Errno::ENOENT' do
        expect { result }.to raise_error(Errno::ENOENT)
      end
    end

    context 'when a folder is given' do
      let(:argv) { ['pwd', '-P'] }
      let(:chdir) { '/' }

      it('runs in it') { expect(result).to eq ["/\n", '', 0] }
    end

    context 'when dude has text on its stdin' do
      let(:argv) { ['cat'] }

      around do |example|
        stdin = $stdin.dup
        $stdin.reopen(__FILE__)
        example.run
        $stdin.reopen(stdin)
      end

      it('gets an empty stdin that ends') { expect(result).to eq ['', '', 0] }
    end
  end

  describe '.drain' do
    include RR::DSL

    let(:io) { Object.new }
    let(:drain) { sut.drain(io) }

    before do
      mock(io).read { raise Interrupt }
      mock(io).close
    end

    it('closes io on Interrupt') { expect { drain }.to raise_error(Interrupt) }
  end
end
