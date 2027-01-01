require_relative '../../../spec_helper'
require 'dude/claude/settings/settings_record'

module Dude
  module Claude
    module Settings
      describe SettingsRecord, 'with no path' do
        let(:file) { Object.new }
        let(:bar) { { 'command' => 'dude bar' } }

        before do
          stub(Env).claude { '/h' }
          stub(SettingsFile).new('/h/dude/settings.json') { file }
          stub(file).read { {} }
          stub(file).hold { |&block| block.call }
          mock(file).write({ 'statusLine' => bar })
        end

        it('writes in the dude folder') do
          described_class.new.put('statusLine', bar)
        end
      end
    end
  end
end
