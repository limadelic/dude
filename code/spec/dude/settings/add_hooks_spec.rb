require_relative '../../spec_helper'
require 'dude/settings/settings_record'

describe Dude::Settings::SettingsRecord, '#add_hooks' do
  include RR::DSL

  let(:sut) { described_class.new('/h/settings.json') }
  let(:file) { Object.new }
  let(:minion) { { 'command' => '/opt/tools/dude minion' } }
  let(:recap) { { 'command' => '/opt/tools/dude recap' } }
  let(:mine) { { 'hooks' => [{ 'command' => 'mine save' }] } }
  let(:tool) { { 'event' => 'PreToolUse', **minion } }

  before do
    stub(Dude::Settings::SettingsFile).new('/h/settings.json') { file }
    stub(file).read { {} }
    mock(file).write({ 'hooks' => lines })
  end

  def add(before, after)
    sut.add_hooks({ 'hooks' => before }, { 'hooks' => after })
  end

  context 'with a line aimed at the new path' do
    let(:old) { { 'command' => '/old/bin/dude minion dude' } }
    let(:group) { { 'matcher' => 'Bash|Edit|Write', 'hooks' => [old] } }
    let(:before) { { 'PreToolUse' => [group] } }
    let(:after) { { 'PreToolUse' => [{ 'hooks' => [minion] }] } }
    let(:lines) { [tool] }

    it('records only the new command') { add(before, after) }
  end

  context 'with a line of the user before and after' do
    let(:before) { { 'PreCompact' => [mine] } }
    let(:after) do
      {
        'PreCompact' => [mine, { 'hooks' => [recap] }],
        'PreToolUse' => [{ 'hooks' => [minion] }],
        'SessionStart' => [{ 'matcher' => 'compact', 'hooks' => [recap] }]
      }
    end
    let(:lines) do
      [
        { 'event' => 'PreCompact', **recap },
        tool,
        { 'event' => 'SessionStart', 'matcher' => 'compact', **recap }
      ]
    end

    it('records only ours') { add(before, after) }
  end
end
