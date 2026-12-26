require_relative '../../spec_helper'
require_relative '../../../lib/dude/local/lock'
require 'tmpdir'

describe Dude::Local::Lock do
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
end
