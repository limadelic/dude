require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/local/recap/lock'
require 'tmpdir'

describe Dude::Local::Recap::Lock do
  around do |example|
    Dir.mktmpdir do |dir|
      @tmp = File.realpath(dir)
      example.run
    end
  end

  let(:tmp) { @tmp }
  let(:path) { "#{tmp}/session.clean.lock" }
  let(:held) { Queue.new }
  let(:release) { Queue.new }

  it 'holds a second caller of the same path until the first is done' do
    first = Thread.new do
      described_class.new(path).call do
        held.push(:held)
        release.pop
      end
    end
    held.pop
    second = Thread.new { described_class.new(path).call { :second } }
    expect(second.join(0.5)).to be_nil
    release.push(:go)
    first.join
    expect(second.value).to eq(:second)
  end

  it 'makes the folder of the path when it is not there' do
    nested = "#{tmp}/new/session.clean.lock"
    expect(described_class.new(nested).call { :made }).to eq(:made)
    expect(File.exist?(nested)).to be(true)
  end

  it 'does not hold a caller of another path' do
    first = Thread.new do
      described_class.new(path).call do
        held.push(:held)
        release.pop
      end
    end
    held.pop
    other = Thread.new do
      described_class.new("#{tmp}/other.clean.lock").call { :other }
    end
    expect(other.join(5)).not_to be_nil
    release.push(:go)
    first.join
  end

  it 'runs the block when the lock file cannot be opened' do
    File.write("#{tmp}/file", 'not a folder')
    expect(described_class.new("#{tmp}/file/x.lock").call { :ran }).to eq(:ran)
  end

  it 'gives up on a path another holder keeps past the limit' do
    first = Thread.new do
      described_class.new(path).call do
        held.push(:held)
        release.pop
      end
    end
    held.pop
    expect(described_class.new(path, 0.2).call { :gave_up }).to eq(:gave_up)
    release.push(:go)
    first.join
  end

  it 'runs the block when flock raises ENOLCK' do
    allow_any_instance_of(File).to receive(:flock).and_raise(Errno::ENOLCK)
    expect(described_class.new(path).call { :ran }).to eq(:ran)
  end

  it 'runs the block when flock raises EOPNOTSUPP' do
    allow_any_instance_of(File).to receive(:flock)
      .and_raise(Errno::EOPNOTSUPP)
    expect(described_class.new(path).call { :ran }).to eq(:ran)
  end

  it 'keys a path that realpath cannot read' do
    File.write(path, '')
    allow(File).to receive(:realpath).and_raise(Errno::EACCES)
    expect(described_class.key(path)).to end_with('.lock')
  end

  it 'runs the block once when the block itself raises' do
    calls = 0
    block = proc do
      calls += 1
      raise Errno::EIO
    end
    expect { described_class.new(path).call(&block) }.to raise_error(Errno::EIO)
    expect(calls).to eq(1)
  end

  it 'gives one key to a symlink and its target' do
    link = "#{tmp}/link.clean.lock"
    File.write(path, '')
    File.symlink(path, link)
    expect(described_class.key(link)).to eq(described_class.key(path))
  end

  it 'gives one key to a relative path and its absolute one' do
    File.write(path, '')
    relative = Dir.chdir(tmp) { described_class.key('session.clean.lock') }
    expect(relative).to eq(described_class.key(path))
  end
end
