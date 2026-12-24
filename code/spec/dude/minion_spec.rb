require_relative '../spec_helper'
require_relative '../../lib/dude/minion'
require 'English'
require 'fileutils'
require 'json'
require 'timeout'
require 'tmpdir'

describe Dude::Minion do
  include RR::DSL

  around do |example|
    Dir.mktmpdir do |home|
      @home = home
      sessions = File.join(home, '.claude', 'sessions')
      FileUtils.mkdir_p(File.join(sessions, 'bad.json'))
      row = '{"sessionId":"sid-dune-sage","name":"dune.sage"}'
      File.write(File.join(sessions, '1.json'), row)
      stub(IO).select { [[STDIN], [], []] }
      example.run
    end
  end

  def main(id = 'sid-dune-sage')
    JSON.generate('session_id' => id, 'tool_name' => 'Bash', 'tool_input' => {})
  end

  def quiet(text, name = 'dune.sage')
    stub(STDIN).read { text }
    expect { described_class.new(name, @home).run }.not_to output.to_stdout
    expect { described_class.new(name, @home).run }.not_to output.to_stderr
  end

  it 'is quiet when stdin is a pipe that never sends' do
    reader, writer = IO.pipe
    out_r, out_w = IO.pipe
    lib = File.expand_path('../../lib', __dir__)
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
    expect { described_class.new('dune.sage', @home).run }
      .not_to output.to_stderr
  end

  it 'is quiet when no session holds the id' do
    quiet(main('sid-nope'))
  end

  it 'is quiet when the session file is a directory' do
    quiet(main('sid-bad'))
  end

  it 'is quiet when there is no name' do
    quiet(main('sid-nope'), nil)
  end
end
