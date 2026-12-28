require_relative '../../spec_helper'
require 'dude/settings/swap'

module Dude
  module Settings
    describe Swap do
      let(:sut) { described_class.new }
      let(:file) { Object.new }

      context 'with the folder and the temp file' do
        before do
          mock(files).mkdir_p('/h').ordered
          mock(files).tempfile(%w[.settings .tmp], '/h').yields(file).ordered
          stub(file).path { '/h/temp' }
          stub(file).chmod
          stub(file).binmode
          stub(file).write
          stub(file).close
          stub(files).rename
        end

        it('makes the folder first') { sut.write('/h/a.json', '{}', 0o600) }
      end

      context 'with the body staged and renamed' do
        before do
          stub(files).mkdir_p
          stub(files).tempfile(%w[.settings .tmp], '/h').yields(file)
          stub(file).path { '/h/temp' }
          mock(file).chmod(0o600).ordered
          mock(file).binmode.ordered
          mock(file).write('{}').ordered
          mock(file).close.ordered
          mock(files).rename('/h/temp', '/h/a.json').ordered
        end

        it('stages, then renames') { sut.write('/h/a.json', '{}', 0o600) }
      end
    end
  end
end
