require_relative '../../spec_helper'
require 'dude/texts/local_file'
require 'tmpdir'
require 'timeout'

describe Dude::Texts::LocalFile do
  let(:sut) { described_class.new }
  let(:hook) { '{"hook_event_name":"SessionStart","cwd":"/tmp"}' }
  let(:big_hook) { hook.chop + ',"pad":"' + ('x' * 200_000) + '"}' }

  def stdin(text)
    allow($stdin).to receive(:tty?).and_return(false)
    allow($stdin).to receive(:read).and_return(text)
    allow(IO).to receive(:select).and_return([[$stdin], [], []])
  end

  def with_pipe_stdin(reader)
    original = $stdin
    $stdin = reader
    yield
  ensure
    $stdin = original
  end

  def stub_local(dir)
    file = File.join(dir, 'CLAUDE.local.md')
    File.write(file, "# Local\n")
    allow(sut).to receive(:path).and_return(file)
  end

  it 'does the recap for hook JSON on stdin with no words' do
    stdin(hook)
    expect(Dude::Helpers::Notes::RecapCommand).to receive(:recap).with(hook)
    sut.run([])
  end

  it 'never reads stdin when given words' do
    stdin(hook)
    allow(sut).to receive(:path).and_return('/no/such/local.md')
    expect($stdin).not_to receive(:read)
    expect { sut.run(['riley']) }.to raise_error(SystemExit)
  end

  it 'never waits on a terminal stdin' do
    allow($stdin).to receive(:tty?).and_return(true)
    expect($stdin).not_to receive(:read)
    allow(sut).to receive(:path).and_return('/no/such/local.md')
    expect { sut.run([]) }.to raise_error(SystemExit)
  end

  it 'says no local with the home as ~' do
    allow(Dir).to receive(:home).and_return('/fixture/home')
    allow(sut).to receive(:path).and_return(
      '/fixture/home/lanes/walter/CLAUDE.local.md'
    )
    expect { sut.run(['riley']) }
      .to raise_error(
        SystemExit, 'no local at ~/lanes/walter/CLAUDE.local.md'
      )
  end

  it 'says cannot read with the home as ~' do
    allow(Dir).to receive(:home).and_return('/fixture/home')
    allow(sut).to receive(:path).and_return(
      '/fixture/home/lanes/walter/CLAUDE.local.md'
    )
    allow(File).to receive(:file?).and_return(true)
    allow(File).to receive(:binread).and_raise(Errno::EACCES)
    expect { sut.run(['riley']) }
      .to raise_error(
        SystemExit, 'cannot read ~/lanes/walter/CLAUDE.local.md'
      )
  end

  it 'says no local with a path outside the home whole' do
    allow(Dir).to receive(:home).and_return('/fixture/home')
    allow(sut).to receive(:path).and_return('/elsewhere/walter/CLAUDE.local.md')
    expect { sut.run(['riley']) }
      .to raise_error(
        SystemExit, 'no local at /elsewhere/walter/CLAUDE.local.md'
      )
  end

  it 'prints the local when stdin is not hook JSON' do
    stdin('not json')
    Dir.mktmpdir do |dir|
      stub_local(dir)
      expect { sut.run([]) }.to output("# Local\n").to_stdout
      expect(File.read(File.join(dir, 'CLAUDE.local.md'))).to eq("# Local\n")
    end
  end

  it 'prints the local when stdin is a pipe that never sends' do
    reader, writer = IO.pipe
    Dir.mktmpdir do |dir|
      stub_local(dir)
      with_pipe_stdin(reader) do
        expect { Timeout.timeout(5) { sut.run([]) } }
          .to output("# Local\n").to_stdout
      end
    end
  ensure
    writer&.close
    reader&.close
  end

  it 'does the recap for hook JSON written to a pipe 0.2 seconds late' do
    reader, writer = IO.pipe
    sender = Thread.new { sleep 0.2 and writer.write(hook) and writer.close }
    expect(Dude::Helpers::Notes::RecapCommand).to receive(:recap).with(hook)
    with_pipe_stdin(reader) { sut.run([]) }
    sender.join
  ensure
    writer&.close
    reader&.close
  end

  it 'does the recap for large hook JSON on a pipe' do
    reader, writer = IO.pipe
    sender = Thread.new { writer.write(big_hook) and writer.close }
    expect(Dude::Helpers::Notes::RecapCommand).to receive(:recap).with(big_hook)
    with_pipe_stdin(reader) { sut.run([]) }
    sender.join
  ensure
    writer&.close
    reader&.close
  end
end
