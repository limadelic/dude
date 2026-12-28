require_relative '../../spec_helper'
require_relative '../../../lib/dude/dudes/hush'

describe Dude::Dudes::Hush do
  include RR::DSL

  let(:hush) { described_class }

  describe '.run' do
    def run_failing = hush.run { raise 'x' }

    context 'when the old handlers are DEFAULT' do
      before do
        mock(Dude::Shell).trap('HUP') { 'DEFAULT' }
        mock(Dude::Shell).trap('TERM') { 'DEFAULT' }
        mock(Dude::Shell).trap('INT') { 'DEFAULT' }
        mock(Dude::Shell).trap('HUP', 'DEFAULT')
        mock(Dude::Shell).trap('TERM', 'DEFAULT')
        mock(Dude::Shell).trap('INT', 'DEFAULT')
      end

      it('returns the value of the block') { expect(hush.run { 1 }).to eq(1) }
      it('lets the error out') { expect { run_failing }.to raise_error('x') }
    end

    context 'when the old handlers are procs' do
      let(:handler) { :upcase.to_proc }

      before do
        mock(Dude::Shell).trap('HUP') { handler }
        mock(Dude::Shell).trap('TERM') { handler }
        mock(Dude::Shell).trap('INT') { handler }
        mock(Dude::Shell).trap('HUP', handler)
        mock(Dude::Shell).trap('TERM', handler)
        mock(Dude::Shell).trap('INT', handler)
      end

      it('gives back the same proc') { hush.run {} }
    end

    context 'when the old handlers are IGNORE' do
      before do
        mock(Dude::Shell).trap('HUP') { 'IGNORE' }
        mock(Dude::Shell).trap('TERM') { 'IGNORE' }
        mock(Dude::Shell).trap('INT') { 'IGNORE' }
        mock(Dude::Shell).trap('HUP', 'IGNORE').times(2)
        mock(Dude::Shell).trap('TERM', 'IGNORE').times(2)
        mock(Dude::Shell).trap('INT', 'IGNORE').times(2)
      end

      it('keeps IGNORE after the run') { hush.run {} }
    end
  end

  describe '.set' do
    before do
      mock(Dude::Shell).trap('HUP') { 'IGNORE' }
      mock(Dude::Shell).trap('HUP', 'IGNORE')
    end

    it('ignored stays ignored') { expect(hush.set('HUP')).to eq('IGNORE') }
  end

  describe '.set handler' do
    context 'when INT comes' do
      before do
        mock(Dude::Shell).trap('INT') { |&handler| handler.call }
        mock(Dude::Shell).trap('HUP') {}
        mock(Dude::Shell).trap('TERM') {}
        mock(Dude::Shell).trap('INT') {}
      end

      it('fires its own INT as Interrupt') do
        expect { hush.set('INT') }.to raise_error(Interrupt, 'INT')
      end
    end

    context 'when TERM comes' do
      before do
        mock(Dude::Shell).trap('TERM') { |&handler| handler.call }
        mock(Dude::Shell).trap('HUP') {}
        mock(Dude::Shell).trap('TERM') {}
        mock(Dude::Shell).trap('INT') {}
      end

      it('fires its own TERM, not INT') do
        expect { hush.set('TERM') }.to raise_error(SignalException, 'SIGTERM')
      end
    end

    context 'when HUP comes' do
      before do
        mock(Dude::Shell).trap('HUP') { |&handler| handler.call }
        mock(Dude::Shell).trap('TERM') {}
        mock(Dude::Shell).trap('INT') {}
        mock(Dude::Shell).trap('HUP') {}
      end

      it('fires its own HUP, not TERM') do
        expect { hush.set('HUP') }.to raise_error(SignalException, 'SIGHUP')
      end
    end
  end

  describe '.quiet' do
    before do
      mock(Dude::Shell).trap('HUP') { |&handler| handler.call }
      mock(Dude::Shell).trap('TERM') {}
      mock(Dude::Shell).trap('INT') {}
    end

    it('ignores a second signal') { expect(hush.quiet).to eq(%w[HUP TERM INT]) }
  end

  describe '.fire' do
    before do
      mock(Dude::Shell).trap('HUP') {}
      mock(Dude::Shell).trap('TERM') {}
      mock(Dude::Shell).trap('INT') {}
    end

    def int_fire = hush.fire('INT')
    def term_fire = hush.fire('TERM')

    it('raises Interrupt') { expect { int_fire }.to raise_error(Interrupt) }
    it('raises TERM') { expect { term_fire }.to raise_error('SIGTERM') }
  end

  describe '.each' do
    let(:first) { Object.new }
    let(:last) { Object.new }

    before do
      mock(first).drop { raise IOError }
      mock(last).drop { raise Errno::EACCES }
    end

    def drop_all = hush.each([first, last], &:drop)

    it('raises the first error') { expect { drop_all }.to raise_error(IOError) }
  end

  describe '.each without a failure' do
    let(:ok) { Object.new }

    before { mock(ok).drop { 'done' } }

    it('raises nothing') { expect(hush.each([ok], &:drop)).to be_nil }
  end
end
