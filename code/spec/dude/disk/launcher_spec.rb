require_relative '../../spec_helper'
require_relative '../../../lib/dude/disk/launcher'

describe Dude::Disk::Launcher do
  include RR::DSL

  let(:lock) { Object.new }
  let(:launcher) { described_class.new(lock) }
  let(:command) { described_class::COMMAND }
  let(:options) { described_class::QUIET }

  context 'when the lock lets it' do
    before do
      stub(lock).start.yields
      mock(Process).spawn(*command, **options) { 7 }
      mock(Process).detach(7)
    end

    it('starts one in the background') { launcher.start }
  end

  context 'when the lock says no' do
    before do
      stub(lock).start
      dont_allow(Process).spawn
    end

    it('starts none') { launcher.start }
  end
end
