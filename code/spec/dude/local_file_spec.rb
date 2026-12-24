require_relative '../spec_helper'
require 'dude/local_file'
require 'tmpdir'

describe Dude::LocalFile do
  let(:sut) { described_class.new }
  let(:hook) { '{"hook_event_name":"SessionStart","cwd":"/tmp"}' }

  def stdin(text)
    allow($stdin).to receive(:tty?).and_return(false)
    allow($stdin).to receive(:read).and_return(text)
  end

  it 'does the recap for hook JSON on stdin with no words' do
    stdin(hook)
    expect(Dude::Helpers::RecapCommand).to receive(:recap).with(hook)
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

  it 'prints the local when stdin is not hook JSON' do
    stdin('not json')
    Dir.mktmpdir do |dir|
      file = File.join(dir, 'CLAUDE.local.md')
      File.write(file, "# Local\n")
      allow(sut).to receive(:path).and_return(file)
      expect { sut.run([]) }.to output("# Local\n").to_stdout
    end
  end
end
