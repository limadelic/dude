require_relative '../../spec_helper'
require_relative '../../../lib/dude/launch/child'
require 'open3'
require 'tmpdir'

describe Dude::Launch::Child do
  include RR::DSL

  let(:sut) { described_class }

  def ran(*argv, **options)
    out, err, status = sut.capture3(*argv, **options)
    [out, err, status.exitstatus]
  end

  def open3(*argv, **options)
    out, err, status = Open3.capture3(*argv, **options)
    [out, err, status.exitstatus]
  end

  describe '.folder?' do
    it('knows a folder') { expect(sut.folder?(__dir__)).to be true }
    it('knows a file') { expect(sut.folder?(__FILE__)).to be false }
  end

  describe '.capture3' do
    it 'returns stdout, stderr and status as Open3 on exit 0' do
      argv = ['sh', '-c', 'echo out; echo err >&2']

      expect(ran(*argv)).to eq(["out\n", "err\n", 0])
      expect(ran(*argv)).to eq(open3(*argv))
    end

    it 'returns stdout, stderr and status as Open3 on exit 3' do
      argv = ['sh', '-c', 'echo out; echo err >&2; exit 3']

      expect(ran(*argv)).to eq(["out\n", "err\n", 3])
      expect(ran(*argv)).to eq(open3(*argv))
    end

    it 'returns 200 KB of stderr whole without blocking' do
      argv = ['sh', '-c', 'head -c 204800 /dev/zero >&2']
      result = ran(*argv)

      expect(result[1].bytesize).to eq(204_800)
      expect(result).to eq(open3(*argv))
    end

    it 'raises Errno::ENOENT for a program that is not there' do
      expect { sut.capture3('no_such_program_xyz') }
        .to raise_error(Errno::ENOENT)
    end

    it 'runs in the folder given as chdir' do
      Dir.mktmpdir do |dir|
        expect(ran('sh', '-c', 'pwd -P', chdir: dir))
          .to eq(["#{File.realpath(dir)}\n", '', 0])
      end
    end

    it 'gives the child an empty stdin that ends' do
      expect(ran('cat')).to eq(['', '', 0])
      expect(ran('cat')).to eq(open3('cat'))
    end
  end
end
