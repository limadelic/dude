require_relative '../../spec_helper'
require_relative '../../../lib/dude/minion'
require 'English'
require 'timeout'

describe Dude::Minion do
  include RR::DSL

  before { stub(IO).select { [[STDIN], [], []] } }

  def quiet(text)
    stub(STDIN).read { text }
    expect { described_class.new('dune.sage').run }.not_to output.to_stdout
    expect { described_class.new('dune.sage').run }.not_to output.to_stderr
  end

  it 'is quiet when stdin is a pipe that never sends' do
    reader, writer = IO.pipe
    out_r, out_w = IO.pipe
    lib = File.expand_path('../../../lib', __dir__)
    code = "require 'dude/minion'; Dude::Minion.new('dune.sage').run"
    cmd = [RbConfig.ruby, '-I', lib, '-e', code]
    pid = Process.spawn(*cmd, in: reader, out: out_w)
    [reader, out_w].each(&:close)
    Timeout.timeout(5) { Process.wait(pid) }
    expect(out_r.read).to eq('')
    expect($CHILD_STATUS.exitstatus).to eq(0)
  ensure
    [writer, out_r].each { |io| io&.close }
  end

  it 'is quiet when the input is broken JSON' do
    quiet('{')
  end

  it 'is quiet when the input is empty' do
    quiet('')
  end

  it 'is quiet when the input is a JSON array' do
    quiet('[]')
  end

  it 'is quiet when the input cannot be read' do
    stub(STDIN).read { raise IOError }
    expect { described_class.new('dune.sage').run }
      .not_to output.to_stderr
  end
end
