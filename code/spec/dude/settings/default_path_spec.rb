require_relative '../../spec_helper'
require 'dude/settings/settings_record'

module Dude
  module Settings
    describe SettingsRecord, 'with no path' do
      let(:file) { Object.new }
      let(:bar) { { 'command' => 'dude bar' } }

      let(:session) { Object.new }

      before do
        stub(Local).the_session { session }
        stub(session).home { '/h' }
        stub(SettingsFile).new('/h/dude/settings.json') { file }
        stub(file).read { {} }
        mock(file).write({ 'statusLine' => bar })
      end

      it('writes in the dude folder') { described_class.new.statusline(bar) }
    end
  end
end
