require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/usage/disk/launcher'

module Dude
  module Usage
    module Disk
      describe Launcher do
        let(:lock) { Object.new }
        let(:launcher) { described_class.new(lock) }
        let(:file) do
          File.expand_path(
            '../../../../lib/dude/usage/disk/measure.rb', __dir__
          )
        end
        let(:command) do
          [
            'nice', '-n', '10', RbConfig.ruby, '-EUTF-8',
            '-r', file, '-e', 'Dude::Usage::Disk::Measure.new.call'
          ]
        end

        context 'when the lock lets it' do
          before do
            stub(lock).start.yields
            mock(Shell).launch_quiet(*command, pgroup: true) { 7 }
            mock(Shell).detach(7)
          end

          it('starts one in the background') { launcher.start }
        end

        context 'when the lock says no' do
          before do
            stub(lock).start
            dont_allow(Shell).launch_quiet
          end

          it('starts none') { launcher.start }
        end
      end
    end
  end
end
