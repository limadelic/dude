require_relative '../../spec_helper'
require_relative '../../../lib/dude/disk/lock'

describe Dude::Disk::Lock do
  include RR::DSL

  let(:lock) { described_class.new('/dew/disk.lock') }
  let(:now) { Time.at(10_000) }

  describe 'start' do
    let(:age) { 3600 }

    before do
      stub(clock).now { now }
      stub(Dude::Files).mtime('/dew/disk.lock') { now - age }
      stub(Dude::Files).mkdir_p('/dew')
      stub(Dude::Files).write('/dew/disk.lock', '')
    end

    it('goes after an hour') { expect(lock.start { :on }).to eq(:on) }

    context 'under an hour' do
      let(:age) { 3599 }

      it('waits') { expect(lock.start { :on }).to be_nil }
    end

    context 'with no lock' do
      before do
        stub(Dude::Files).mtime('/dew/disk.lock') { raise Errno::ENOENT }
      end

      it('goes') { expect(lock.start { :on }).to eq(:on) }
    end
  end

  describe 'hold' do
    let(:file) { Object.new }
    let(:free) { 0 }
    let(:flags) { File::RDWR | File::CREAT }

    before do
      stub(Dude::Files).open('/dew/disk.lock', flags) do |*, &block|
        block.call(file)
      end
      stub(file).flock(File::LOCK_EX | File::LOCK_NB) { free }
    end

    it('runs alone') { expect(lock.hold { :on }).to eq(:on) }

    context 'when held' do
      let(:free) { false }

      it('does not run') { expect(lock.hold { :on }).to be_nil }
    end
  end
end
