require_relative '../../spec_helper'
require 'dude/settings/settings_record'

module Dude
  module Settings
    describe SettingsRecord, '#add_hooks' do
      let(:sut) { described_class.new('/h/settings.json') }
      let(:file) { Object.new }
      let(:minion) { { 'command' => '/opt/tools/dude minion' } }
      let(:recap) { { 'command' => '/opt/tools/dude recap' } }
      let(:bare) { { 'hooks' => [recap] } }
      let(:mine) { { 'hooks' => [{ 'command' => 'mine save' }] } }
      let(:tool) { { 'event' => 'PreToolUse', **minion } }

      before do
        stub(SettingsFile).new('/h/settings.json') { file }
        stub(file).read { {} }
        mock(file).write({ 'hooks' => lines })
      end

      def add(old, new)
        sut.add_hooks({ 'hooks' => old }, { 'hooks' => new })
      end

      context 'with a line aimed at the new path' do
        let(:old) { { 'command' => '/old/bin/dude minion dude' } }
        let(:group) { { 'matcher' => 'Bash|Edit|Write', 'hooks' => [old] } }
        let(:was) { { 'PreToolUse' => [group] } }
        let(:now) { { 'PreToolUse' => [{ 'hooks' => [minion] }] } }
        let(:lines) { [tool] }

        it('records only the new command') { add(was, now) }
      end

      context 'with a line of the user before and after' do
        let(:compact) { { 'matcher' => 'compact' } }
        let(:start) { [{ **compact, 'hooks' => [recap] }] }
        let(:tools) { [{ 'hooks' => [minion] }] }
        let(:was) { { 'PreCompact' => [mine] } }
        let(:now) { { 'PreCompact' => [mine, bare], **others } }
        let(:others) { { 'PreToolUse' => tools, 'SessionStart' => start } }
        let(:started) { { 'event' => 'SessionStart', **compact, **recap } }
        let(:lines) { [{ 'event' => 'PreCompact', **recap }, tool, started] }

        it('records only ours') { add(was, now) }
      end

      context 'with a null group of the user' do
        let(:was) { { 'Stop' => [{ 'hooks' => nil }] } }
        let(:now) { { **was, 'PreCompact' => [bare] } }
        let(:lines) { [{ 'event' => 'PreCompact', **recap }] }

        it('records only ours') { add(was, now) }
      end
    end
  end
end
