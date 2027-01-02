require_relative '../../../spec_helper'
require 'dude/interface/hooks'

module Dude
  module Interface
    describe Hooks::Groups do
      let(:bin) { '/opt/tools/dude' }
      let(:sut) { described_class.new(bin) }
      let(:minion) { { 'type' => 'command', 'command' => "#{bin} minion" } }
      let(:recap) { { 'type' => 'command', 'command' => "#{bin} recap" } }
      let(:user) { { 'type' => 'command', 'command' => 'mine save' } }
      let(:old_bin) { { 'type' => 'command', 'command' => '/old/dude minion' } }
      let(:old_minion) do
        { 'type' => 'command', 'command' => 'dude minion dude' }
      end
      let(:old_line) do
        old_minion.merge('command' => '/old/bin/dude minion dude')
      end
      let(:minion_group) { { 'hooks' => [minion] } }
      let(:user_group) { { 'matcher' => 'Read', 'hooks' => [user] } }
      let(:null_group) { { 'matcher' => 'Read', 'hooks' => nil } }
      let(:old_group) do
        {
          'matcher' => 'Bash|Edit|Write',
          'timeout' => 5,
          'hooks' => [old_line]
        }
      end
      let(:events) do
        %w[
          PreToolUse PermissionRequest PreCompact SessionStart
          UserPromptSubmit
        ]
      end
      let(:bare) { { 'hooks' => [recap] } }
      let(:compact) { { 'matcher' => 'compact', 'hooks' => [recap] } }
      let(:clear) { { 'matcher' => 'clear', 'hooks' => [recap] } }
      let(:placed) do
        all_hooks(
          [minion_group], [minion_group], [bare], [compact, clear], [bare]
        )
      end

      def all_hooks(*lists) = { 'hooks' => events.zip(lists).to_h }

      def place(event, *list)
        sut.place('hooks' => { event => list })['hooks'][event]
      end

      describe '#place' do
        let(:user_data) { { 'hooks' => { 'PreToolUse' => [user_group] } } }
        let(:bin_data) do
          { 'hooks' => { 'PreToolUse' => [{ 'hooks' => [old_bin] }] } }
        end
        let(:star_old) { { 'matcher' => '*', 'hooks' => [old_bin] } }
        let(:star_new) { { 'matcher' => '*', 'hooks' => [minion] } }
        let(:star_data) { { 'hooks' => { 'PreToolUse' => [star_old] } } }
        let(:starred) do
          { 'hooks' => placed['hooks'].merge('PreToolUse' => [star_new]) }
        end
        let(:old_data) { { 'hooks' => { 'PreToolUse' => [old_group] } } }
        let(:null_data) { { 'hooks' => { 'PreToolUse' => [null_group] } } }
        let(:old_settings) do
          {
            'theme' => 'dark',
            'hooks' => {
              'PreToolUse' => [
                {
                  'matcher' => 'Bash|Edit|Write',
                  'hooks' => [
                    { 'type' => 'command', 'command' => 'dude minion dude' }
                  ]
                }
              ]
            }
          }
        end
        let(:old_placed) do
          {
            'theme' => 'dark',
            'hooks' => {
              'PreToolUse' => [
                {
                  'hooks' => [
                    {
                      'type' => 'command',
                      'command' => '/opt/tools/dude minion'
                    }
                  ]
                }
              ],
              'PermissionRequest' => [
                {
                  'hooks' => [
                    {
                      'type' => 'command',
                      'command' => '/opt/tools/dude minion'
                    }
                  ]
                }
              ],
              'PreCompact' => [
                {
                  'hooks' => [
                    {
                      'type' => 'command',
                      'command' => '/opt/tools/dude recap'
                    }
                  ]
                }
              ],
              'SessionStart' => [
                {
                  'matcher' => 'compact',
                  'hooks' => [
                    {
                      'type' => 'command',
                      'command' => '/opt/tools/dude recap'
                    }
                  ]
                },
                {
                  'matcher' => 'clear',
                  'hooks' => [
                    {
                      'type' => 'command',
                      'command' => '/opt/tools/dude recap'
                    }
                  ]
                }
              ],
              'UserPromptSubmit' => [
                {
                  'hooks' => [
                    {
                      'type' => 'command',
                      'command' => '/opt/tools/dude recap'
                    }
                  ]
                }
              ]
            }
          }
        end
        let(:result) { sut.place(old_settings) }

        def pre_tool(data) = sut.place(data).dig('hooks', 'PreToolUse')

        it 'places the hooks in empty settings' do
          expect(sut.place({})).to eq(placed)
        end

        it 'places them in order' do
          expect(sut.place({})['hooks'].keys).to eq(events)
        end

        it 'keeps the user hooks and adds the minion beside them' do
          expect(pre_tool(user_data)).to eq([user_group, minion_group])
        end

        it 'adds no second copy when the hooks are there already' do
          expect(sut.place(placed)).to eq(placed)
        end

        it 'changes nothing with a star on the current path' do
          expect(sut.place(starred)).to eq(starred)
        end

        it 'aims an old bin path at the new bin' do
          expect(pre_tool(bin_data)).to eq([minion_group])
        end

        it 'aims an old bin path under a star at the new bin' do
          expect(pre_tool(star_data)).to eq([star_new])
        end

        it 'drops the old minion group' do
          expect(pre_tool(old_data)).to eq([minion_group])
        end

        it('takes the old line out') { expect(result).to eq(old_placed) }

        it 'keeps a group with null hooks beside the minion' do
          expect(pre_tool(null_data)).to eq([null_group, minion_group])
        end

        it 'does not change its input' do
          expect { sut.place(bin_data) }.not_to change { bin_data.to_s }
        end
      end

      describe '#place on a recap that is there already' do
        let(:old) { { 'type' => 'command', 'command' => 'dude recap' } }
        let(:slow) { old.merge('timeout' => 300) }
        let(:wide) { { 'matcher' => 'startup|resume|compact' } }
        let(:wide_old) { wide.merge('hooks' => [old]) }
        let(:wide_new) { wide.merge('hooks' => [recap]) }
        let(:exact) { { 'matcher' => 'compact', 'hooks' => [old] } }
        let(:shared) { { 'matcher' => 'compact', 'hooks' => [user, old] } }
        let(:rest) { { 'matcher' => 'compact', 'hooks' => [user] } }
        let(:startup) { { 'matcher' => 'startup', 'hooks' => [old] } }
        let(:slow_startup) { { 'matcher' => 'startup', 'hooks' => [slow] } }
        let(:auto) { { 'matcher' => 'auto|manual', 'hooks' => [slow] } }
        let(:slow_new) { [{ 'hooks' => [recap.merge('timeout' => 300)] }] }
        let(:once) do
          sut.place('hooks' => { 'SessionStart' => [wide_old, exact] })
        end

        def start(*list) = place('SessionStart', *list)

        def pre_compact(*list) = place('PreCompact', *list)

        it('aims an old line') do
          expect(start(wide_old)).to eq([wide_new, clear])
        end

        it 'keeps the first line of a pair' do
          expect(start(wide_old, exact)).to eq([wide_new, clear])
        end

        it 'keeps the line of the user' do
          expect(start(wide_old, shared)).to eq([wide_new, rest, clear])
        end

        it 'keeps a line that does not cover the event' do
          expect(start(startup)).to eq([startup, compact, clear])
        end

        it 'does not take the timeout of a startup recap' do
          expect(start(slow_startup)).to eq([slow_startup, compact, clear])
        end

        it('changes nothing again') { expect(sut.place(once)).to eq(once) }

        it 'keeps the timeout of a pair' do
          expect(pre_compact(auto, { 'hooks' => [old] })).to eq(slow_new)
        end

        it('keeps the timeout') { expect(pre_compact(auto)).to eq(slow_new) }
      end

      describe '#place beside other groups' do
        let(:mine) { { 'hooks' => [user] } }
        let(:both) { [old_group, minion_group] }
        let(:edits) { { 'matcher' => 'Bash|Edit|Write' } }
        let(:null) { edits.merge('hooks' => nil) }
        let(:empty) { edits.merge('hooks' => []) }
        let(:manual) { { 'matcher' => 'manual', 'hooks' => [recap] } }
        let(:auto) { { 'matcher' => 'auto', 'hooks' => [recap] } }
        let(:star) { { 'matcher' => '*', 'hooks' => [recap] } }
        let(:star_old) { { 'matcher' => '*', 'hooks' => [old_minion] } }
        let(:bash_old) { { 'matcher' => 'Bash', 'hooks' => [old_minion] } }
        let(:other) do
          { 'type' => 'command', 'command' => 'dude minion other' }
        end
        let(:others) { { 'matcher' => 'Bash|Edit|Write', 'hooks' => [other] } }

        it 'keeps null hooks under the edit matcher' do
          expect(place('PreToolUse', null)).to eq([null, minion_group])
        end

        it 'keeps an empty group under the edit matcher' do
          expect(place('PreToolUse', empty)).to eq([empty, minion_group])
        end

        it 'adds the minion after the line of the user' do
          expect(place('PreToolUse', mine)).to eq([mine, minion_group])
        end

        it 'adds the recap after the line of the user' do
          expect(place('PreCompact', mine)).to eq([mine, bare])
        end

        it 'adds the prompt recap after the line of the user' do
          expect(place('UserPromptSubmit', mine)).to eq([mine, bare])
        end

        it 'adds the compact recap after the line of the user' do
          expect(place('SessionStart', mine)).to eq([mine, compact, clear])
        end

        it 'makes a manual recap bare' do
          expect(place('PreCompact', manual)).to eq([bare])
        end

        it 'keeps the bare recap beside a manual one' do
          expect(place('PreCompact', bare, manual)).to eq([bare])
        end

        it 'keeps the bare recap beside an auto one' do
          expect(place('PreCompact', bare, auto)).to eq([bare])
        end

        it 'adds no recap to a star' do
          expect(place('SessionStart', star)).to eq([star])
        end

        it 'keeps an old minion under Bash' do
          expect(place('PreToolUse', bash_old)).to eq([bash_old, minion_group])
        end

        it 'keeps an old minion under a star' do
          expect(place('PreToolUse', star_old)).to eq([star_old, minion_group])
        end

        it 'keeps the minion of another name first' do
          expect(place('PreToolUse', others)).to eq([others, minion_group])
        end

        it 'keeps one minion of the old and the new' do
          expect(place('PreToolUse', *both)).to eq([minion_group])
        end
      end

      describe '#place on a null' do
        it 'places the hooks when there are none' do
          expect(sut.place('hooks' => nil)).to eq(placed)
        end

        it 'places the recap when PreCompact is null' do
          expect(sut.place('hooks' => { 'PreCompact' => nil })).to eq(placed)
        end

        it 'places the recap when SessionStart is null' do
          expect(sut.place('hooks' => { 'SessionStart' => nil })).to eq(placed)
        end
      end

      describe '#clear after #place' do
        let(:plain) { { 'theme' => 'dark', 'env' => { 'CLAUDE_X' => '1' } } }
        let(:walter) do
          { 'type' => 'command', 'command' => 'dude minion walter' }
        end
        let(:walters) { { 'hooks' => [walter] } }
        let(:other) { { 'matcher' => 'Bash|Edit|Write', 'hooks' => [walter] } }
        let(:star) { { 'matcher' => '*', 'hooks' => [old_minion] } }

        def trip(data) = sut.clear(sut.place(data))

        def tools(group) = plain.merge('hooks' => { 'PreToolUse' => [group] })

        it('gives back the settings') { expect(trip(plain)).to eq(plain) }

        it 'gives back the line of the user' do
          expect(trip(tools(user_group))).to eq(tools(user_group))
        end

        it 'gives back the minion of another name' do
          expect(trip(tools(walters))).to eq(tools(walters))
        end

        it 'gives back another name under the old matcher' do
          expect(trip(tools(other))).to eq(tools(other))
        end

        it 'gives back an old minion under a star' do
          expect(trip(tools(star))).to eq(tools(star))
        end
      end

      describe '#clear' do
        let(:pair) do
          { 'hooks' => { 'PreToolUse' => [old_group, minion_group] } }
        end
        let(:user_only) do
          {
            'hooks' => {
              'PreToolUse' => [{ 'hooks' => [user] }],
              'PermissionRequest' => [{ 'hooks' => [user] }]
            }
          }
        end
        let(:null_data) do
          { 'hooks' => { 'PreToolUse' => [null_group], 'PreCompact' => nil } }
        end
        let(:mixed) { { 'hooks' => [minion, user] } }
        let(:data) { all_hooks([mixed], [mixed], [bare], [compact], [bare]) }
        def prompt(*lines)
          { 'hooks' => { 'UserPromptSubmit' => [{ 'hooks' => lines }] } }
        end

        it 'takes out only ours and keeps the user hooks' do
          expect(sut.clear(data)).to eq(user_only)
        end

        it 'keeps settings with no hooks' do
          expect(sut.clear('theme' => 'dark')).to eq('theme' => 'dark')
        end

        it 'keeps empty hooks' do
          expect(sut.clear('hooks' => {})).to eq('hooks' => {})
        end

        it 'keeps null hooks' do
          expect(sut.clear('hooks' => nil)).to eq('hooks' => nil)
        end

        it 'takes out the old and the new minion' do
          expect(sut.clear(pair)).to eq({})
        end

        it 'keeps null groups as they are' do
          expect(sut.clear(null_data)).to eq(null_data)
        end

        it('takes out all of ours') { expect(sut.clear(placed)).to eq({}) }

        it('keeps the user hook of the prompt') do
          expect(sut.clear(prompt(user, recap))).to eq(prompt(user))
        end

        it 'does not change its input' do
          expect { sut.clear(data) }.not_to change { data.to_s }
        end
      end

      describe '#clear under any matcher' do
        let(:shared) { rest.merge('hooks' => [user, old_minion]) }
        let(:rest) { { 'matcher' => 'Bash|Edit|Write', 'hooks' => [user] } }
        let(:other) { { 'type' => 'command', 'command' => '/bin/mine recap' } }
        let(:others) { { 'hooks' => [other] } }

        def start(matcher, *lines)
          clear('SessionStart', 'matcher' => matcher, 'hooks' => lines)
        end

        def tool(matcher, *lines)
          clear('PreToolUse', 'matcher' => matcher, 'hooks' => lines)
        end

        def clear(event, group)
          sut.clear('hooks' => { event => [group] }).dig('hooks', event)
        end

        def wide(*lines)
          { 'matcher' => 'startup|resume|compact', 'hooks' => lines }
        end

        it 'keeps the line of the user beside an old minion' do
          expect(clear('PreToolUse', shared)).to eq([rest])
        end

        it 'keeps a recap that is not of dude' do
          expect(clear('PreCompact', others)).to eq([others])
        end

        it 'takes out a recap under a wider matcher' do
          expect(start('startup|resume|compact', recap)).to be_nil
        end

        it 'takes out a recap under a matcher with no compact' do
          expect(start('startup', recap)).to be_nil
        end

        it('takes out a star minion') { expect(tool('*', minion)).to be_nil }

        it('takes out a Bash minion') do
          expect(tool('Bash', old_bin)).to be_nil
        end

        it 'keeps the line of the user in the group' do
          expect(tool('*', minion, user).first['hooks']).to eq([user])
        end

        it 'keeps the line of the user under a wide matcher' do
          expect(clear('SessionStart', wide(recap, user))).to eq([wide(user)])
        end

        it 'keeps a wide matcher with only the line of the user' do
          expect(clear('SessionStart', wide(user))).to eq([wide(user)])
        end
      end
    end
  end
end
