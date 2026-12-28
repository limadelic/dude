require_relative '../../spec_helper'
require_relative '../../../lib/dude/disk/launcher'

describe Dude::Disk::Launcher do
  include RR::DSL

  let(:lock) { Object.new }
  let(:launcher) { described_class.new(lock) }
  let(:file) { File.expand_path('../../../lib/dude/disk/measure.rb', __dir__) }
  let(:command) do
    [
      'nice', '-n', '10', RbConfig.ruby, '-EUTF-8',
      '-r', file, '-e', 'Dude::Disk::Measure.new.call'
    ]
  end
  let(:null) { '/dev/null' }
  let(:options) { { in: null, out: null, err: null, pgroup: true } }

  context 'when the lock lets it' do
    before do
      stub(lock).start.yields
      mock(Dude::Shell).launch(*command, **options) { 7 }
      mock(Dude::Shell).detach(7)
    end

    it('starts one in the background') { launcher.start }
  end

  context 'when the lock says no' do
    before do
      stub(lock).start
      dont_allow(Dude::Shell).launch
    end

    it('starts none') { launcher.start }
  end
end
