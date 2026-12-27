require_relative '../../spec_helper'
require 'dude/settings/settings_record'

describe Dude::Settings::SettingsRecord, 'with no path' do
  include RR::DSL

  let(:file) { Object.new }
  let(:bar) { { 'command' => 'dude bar' } }

  before do
    stub(Dude::Local::Session).home { '/h' }
    stub(Dude::Settings::SettingsFile).new('/h/dude/settings.json') { file }
    stub(file).read { {} }
    mock(file).write({ 'statusLine' => bar })
  end

  it('writes in the dude folder') { described_class.new.statusline(bar) }
end
