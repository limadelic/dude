require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/interface/grammar/names/switch_name'
require_relative '../../../../../lib/dude/claude/cli'

module Dude
  module Interface
    module Grammar
      describe Names::SwitchName do
        let(:roster) do
          {
            'kiwi' => {}, 'heron ⑂ pear' => {}, 'date' => { 'dom' => 'plum' },
            'lime.birch' => {}, 'fig.maple' => {}, 'pear.maple' => {}
          }
        end

        let(:registry) { Object.new }
        let(:known) { Object.new }
        let(:known_pool) { roster.keys }
        let(:removed) { {} }
        let(:trashed) { [] }
        let(:commands) { %w[abide yolo tell] }
        let(:switches) { [] }
        let(:typed) { commands }

        before do
          stub(Dudes::Lists::Known).new(registry) { known }
          stub(known).pool { known_pool }
          stub(known).live { [] }
          stub(registry).roster { roster }
          stub(registry).removed { removed.keys }
          stub(registry).removed_rows { removed }
          stub(registry).trashed { trashed }
          stub(registry).restorable { removed.keys + trashed }
        end

        def rewrite(args)
          described_class.rewrite(args, registry, commands, typed, switches)
        rescue SystemExit => e
          e.message
        end

        context 'reads on and off as the name sentence' do
          {
            ['kiwi', 'on'] => %w[@ kiwi on],
            ['on', 'kiwi'] => %w[@ kiwi on],
            ['heron ⑂ pear', 'on'] => ['@', 'heron', '⑂', 'pear', 'on'],
            ['heron', 'pear', 'on'] => ['@', 'heron', '⑂', 'pear', 'on'],
            ['birch', 'on'] => %w[@ lime.birch on],
            ['silo', 'date', 'on'] => ['silo', 'date', 'on'],
            ['tell', 'ash', 'on'] => ['tell', 'ash', 'on'],
            ['off', 'kiwi'] => %w[@ kiwi off],
            ['birch', 'off'] => %w[@ lime.birch off],
            ['silo', 'gecko', 'off'] => ['silo', 'gecko', 'off'],
            ['@kiwi', 'off', 'off'] => %w[@ kiwi off off],
            ['@kiwi'] => %w[@ kiwi],
            ['@kiwi', 'off'] => %w[@ kiwi off],
            ['kiwi on'] => %w[@ kiwi on],
            ['kiwi on hello'] => ['@', 'kiwi', 'on hello']
          }.each do |args, expected|
            it(args.join(' ')) { expect(rewrite(args)).to eq(expected) }
          end
        end

        context 'reads rm and mv as the name sentence' do
          {
            ['kiwi', 'rm'] => %w[@ kiwi rm],
            ['rm', 'kiwi'] => %w[@ kiwi rm],
            ['birch', 'rm'] => %w[@ lime.birch rm],
            ['heron', 'pear', 'rm'] => ['@', 'heron', '⑂', 'pear', 'rm'],
            ['birch', 'mv', 'sage'] => %w[@ lime.birch mv sage],
            ['birch', 'mv', 'date', '⑂', 'fog'] =>
              ['@', 'lime.birch', 'mv', 'date', '⑂', 'fog'],
            ['date', 'mv', 'dom', 'fig'] => ['@', 'date', 'mv', 'dom', 'fig'],
            ['mv', '3', 'dom', 'fig'] => %w[dom fig mv 3],
            ['mv', 'color', 'dom', 'x'] => %w[mv color dom x],
            ['rm', '1', '3'] => %w[rm 1 3],
            ['rm', '1'] => %w[rm 1],
            ['mv', 'sage'] => %w[mv sage],
            ['mv', 'kiwi'] => %w[mv kiwi],
            ['mv', 'kiwi', 'fig'] => %w[@ kiwi mv fig],
            ['mv', 'zed', 'dom', 'fig'] => 'no dude named zed',
            ['birch', 'mv', 'fig', 'dom', 'fog'] =>
              ['@', 'lime.birch', 'mv', 'fig', 'dom', 'fog'],
            ['kiwi', 'rm', 'the', 'file'] => %w[kiwi rm the file],
            ['dom', 'plum', 'rm'] => %w[dom plum rm],
            ['nags', 'rm'] => %w[nags rm],
            ['birch', 'mv', 'new', 'name'] => %w[birch mv new name],
            ['birch', 'mv'] => %w[birch mv],
            ['birch', 'mv', 'dom'] => %w[birch mv dom],
            ['birch', 'mv', 'date', 'fog'] => %w[birch mv date fog],
            ['birch', 'mv', 'date', '⑂', 'fog', 'x'] =>
              %w[birch mv date ⑂ fog x],
            ['birch', 'mv', 'dom', 'fig', 'x'] => %w[birch mv dom fig x],
            ['mv kiwi'] => ['mv kiwi'],
            ['mv kiwi a b'] => ['mv kiwi a b']
          }.each do |args, expected|
            it(args.join(' ')) { expect(rewrite(args)).to eq(expected) }
          end
        end

        context 'when a removed dude is also live' do
          let(:removed) { { 'heron ⑂ pear' => {} } }
          let(:args) { %w[pear on] }
          let(:text) do
            'more than one dude named pear: heron ⑂ pear, heron ⑂ pear'
          end

          it('aborts with more than') { expect(rewrite(args)).to eq(text) }
        end

        context 'when a switch names a dude' do
          let(:switches) { %w[kiwi] }

          it('leaves it on') { expect(rewrite(%w[kiwi on])).to eq(%w[kiwi on]) }
        end

        context 'when a dude is named new in a dom' do
          let(:roster) { super().merge('lime.new' => {}) }
          let(:args) { %w[@new on] }
          let(:expected) { ['@', 'lime.new', 'on'] }

          it('wakes lime.new') { expect(rewrite(args)).to eq(expected) }
        end

        context 'reads a key named like a move after set' do
          {
            ['set', 'mv', 'off'] => %w[set mv off],
            ['set', 'mv', 'dom', 'fig'] => %w[set mv dom fig],
            ['set', 'mv', 'sage'] => %w[set mv sage],
            ['@walter', 'set', 'task', 'off'] =>
              ['@', 'walter', 'set', 'task', 'off'],
            ['@walter', 'set', 'color', 'green'] =>
              ['@', 'walter', 'set', 'color', 'green']
          }.each do |args, expected|
            it(args.join(' ')) { expect(rewrite(args)).to eq(expected) }
          end
        end

        context 'reads color as the name sentence' do
          {
            ['kiwi', 'color', 'green'] => %w[@ kiwi color green],
            ['color', 'kiwi', 'green'] => %w[@ kiwi color green],
            ['color', 'kiwi'] => %w[@ kiwi color],
            ['color', 'green'] => %w[color green],
            ['kiwi', 'color'] => %w[@ kiwi color],
            ['color', 'kiwi', 'x'] => %w[color kiwi x],
            ['kiwi', 'color', 'x'] => %w[kiwi color x],
            ['kiwi', 'color', 'green', 'red'] => %w[kiwi color green red],
            ['color', 'kiwi', 'green', 'red'] => %w[color kiwi green red],
            ['color', 'kiwi', '-rm'] => %w[color kiwi -rm]
          }.each do |args, expected|
            it(args.join(' ')) { expect(rewrite(args)).to eq(expected) }
          end
        end

        context 'reads timeout as the name sentence' do
          {
            ['kiwi', 'timeout', '5'] => %w[@ kiwi timeout 5],
            ['timeout', 'kiwi', '5'] => %w[@ kiwi timeout 5],
            ['timeout', 'kiwi'] => %w[@ kiwi timeout],
            ['timeout', '5'] => %w[timeout 5],
            ['kiwi', 'timeout'] => %w[@ kiwi timeout],
            ['timeout', 'kiwi', 'x'] => %w[timeout kiwi x],
            ['kiwi', 'timeout', 'x'] => %w[kiwi timeout x],
            ['kiwi', 'timeout', '5', '6'] => %w[kiwi timeout 5 6]
          }.each do |args, expected|
            it(args.join(' ')) { expect(rewrite(args)).to eq(expected) }
          end
        end

        context 'when -rm names a removed dude' do
          let(:removed) { { 'wren.egret' => {}, 'Maple attic' => {} } }

          {
            'finds it among the removed dudes' =>
              [%w[egret -rm], %w[@ wren.egret -rm]],
            'does not find a kept dude' =>
              [%w[kiwi -rm], 'no dude named kiwi'],
            'names a removed dude with a word' =>
              [%w[egret on], %w[@ wren.egret on]],
            'keeps a name with spaces as one word' =>
              [['Maple attic', '-rm'], ['@', 'Maple attic', '-rm']]
          }.each do |name, (args, expected)|
            it(name) { expect(rewrite(args)).to eq(expected) }
          end
        end

        context 'when -rm names a live dude' do
          let(:args) { %w[kiwi -rm] }
          let(:out) { ['@', 'kiwi', '-rm'] }
          before { stub(known).live { ['kiwi'] } }

          it('finds it among live dudes') { expect(rewrite(args)).to eq(out) }
        end

        context 'when -rm names a removed fork that a live fork shares' do
          let(:removed) { { 'otter ⑂ kit' => {} } }
          let(:known_pool) { ['pip ⑂ kit'] }
          before { stub(known).live { ['pip ⑂ kit'] } }

          let(:expected) { ['@', 'otter ⑂ kit', '-rm'] }

          it('finds it') { expect(rewrite(%w[@kit -rm])).to eq(expected) }
        end

        context 'when -rm names a trashed dude' do
          let(:trashed) { ['otter'] }

          it('finds it in the trash') do
            expect(rewrite(%w[otter -rm])).to eq(%w[@ otter -rm])
          end
        end

        context 'when -rm names a trashed dude and live dudes are not asked' do
          let(:trashed) { ['otter'] }
          let(:args) { %w[otter -rm] }

          before { dont_allow(known).live }

          it('finds it') { expect(rewrite(args)).to eq(%w[@ otter -rm]) }
        end

        context 'when -rm names a live fork by its short name' do
          let(:known_pool) { roster.keys + ['otter ⑂ kit'] }
          let(:fork) { ['@', 'otter ⑂ kit', '-rm'] }

          before { stub(known).live { ['otter ⑂ kit'] } }

          it('finds the fork') { expect(rewrite(%w[@kit -rm])).to eq(fork) }
        end

        context 'when -rm names a removed dude with command words' do
          let(:removed) { { 'Fix color of bar' => {} } }

          {
            'keeps the words as one name' =>
              [['Fix color of bar', '-rm'], ['@', 'Fix color of bar', '-rm']],
            'keeps split words as one name' =>
              [%w[Fix color of bar -rm], ['@', 'Fix color of bar', '-rm']]
          }.each do |name, (args, expected)|
            it(name) { expect(rewrite(args)).to eq(expected) }
          end
        end

        {
          'one role is more than one dude' => [
            %w[maple on],
            'more than one dude named maple: fig.maple, pear.maple'
          ],
          'no dude has the name' => [%w[gecko on], 'no dude named gecko'],
          'the mv word is a command' =>
            [%w[mv mv], 'mv is a command, use @mv']
        }.each do |name, (args, text)|
          it("aborts when #{name}") { expect(rewrite(args)).to eq(text) }
        end

        it('leaves yolo on as is') do
          expect(rewrite(%w[yolo on])).to eq(%w[yolo on])
        end

        context 'when the first word is a command and a dude full name' do
          before { roster['abide'] = {} }

          it('wakes the dude') do
            expect(rewrite(%w[abide on])).to eq(%w[@ abide on])
          end
        end

        context 'when a sentence command is a dude full name' do
          before { roster['eli'] = {} }

          {
            %w[eli color purple] => %w[@ eli color purple],
            %w[eli mv zed] => %w[@ eli mv zed],
            %w[eli rm] => %w[@ eli rm],
            %w[eli on] => %w[@ eli on]
          }.each do |args, expected|
            it(args.join(' ')) { expect(rewrite(args)).to eq(expected) }
          end
        end

        context 'when a dude named eli is also the lint command' do
          let(:commands) { %w[abide yolo tell eli] }

          before { roster['eli'] = {} }

          ['eli', 'eli local', 'eli global'].each do |args|
            it(args) { expect(rewrite(args.split)).to eq(args.split) }
          end
        end

        context 'when the dude eli is removed' do
          let(:removed) { { 'eli' => {} } }
          let(:commands) { %w[abide yolo tell eli] }
          let(:args) { %w[eli -rm] }

          it('leaves the command eli') { expect(rewrite(args)).to eq(args) }
        end

        context 'when a dude is named like a command word' do
          let(:commands) { %w[abide yolo tell loops] }

          before { roster['loops'] = {} }

          it('wakes loops on') do
            expect(rewrite(%w[loops on])).to eq(%w[@ loops on])
          end
        end

        {
          'a bare color is the head' => [%w[color], %w[color]],
          'dom is no name after mv' => [%w[mv dom @-x], %w[mv dom @-x]],
          'a wildcard before mv is no dude' =>
            [%w[* mv dom fig], %w[* mv dom fig]],
          'a bad mark after mv is usage' => [%w[birch mv @-x], %w[usage]],
          'a dom filter with a dude is kept' =>
            [%w[dom @kiwi on], %w[dom @kiwi on]],
          'a dom filter with a plain word is kept' =>
            [%w[dom plum x], %w[dom plum x]],
          'a dom filter with a bad word is usage' =>
            [%w[dom @kiwi x on], %w[usage]],
          'a marked name with two words is usage' =>
            [%w[@kiwi x on], %w[usage]],
          'a bad marked name is usage' => [%w[@-x on], %w[usage]],
          'a bad mark after a command is usage' =>
            [%w[abide @-x off], %w[usage]],
          'a dom filter with a dom name is kept' =>
            [%w[dom @plum on], %w[dom @plum on]],
          'a dom filter with a dom name and a list is kept' =>
            [%w[dom @plum ls on], %w[dom @plum ls on]],
          'a dom filter with a full name is kept' =>
            [%w[dom @lime.birch on], %w[dom @lime.birch on]],
          'a dom filter with a name part is kept' =>
            [%w[dom @lime on], %w[dom @lime on]],
          'a command with a marked name is the name' =>
            [%w[abide @kiwi], %w[abide kiwi]]
        }.each do |name, (args, expected)|
          it(name) { expect(rewrite(args)).to eq(expected) }
        end

        context 'when no switches are given' do
          let(:on_off) { Object.new }
          let(:args) { %w[kiwi on] }
          let(:wake) { rewrite(args) }
          let(:at) { Object.new }

          before do
            stub(Names::AtName).new(args, commands) { at }
            stub(at).special { nil }
            stub(at).name_of('kiwi') { 'kiwi' }
            stub(at).mv_rest('on', []) { [] }
            stub(at).strip(%w[kiwi]) { %w[kiwi] }
            stub(at).marked?(%w[kiwi]) { false }
            mock(OnOffDude).new(registry, switches, at) { on_off }
            mock(on_off).taken?(%w[kiwi], 'on', []) { false }
          end

          it('wakes kiwi') { expect(wake).to eq(%w[@ kiwi on]) }
        end

        context 'when rm is a command word' do
          let(:commands) { %w[abide yolo tell rm] }

          it('reads rm kiwi') do
            expect(rewrite(%w[rm kiwi])).to eq(%w[@ kiwi rm])
          end
        end

        context 'when a typed alias is no command' do
          let(:typed) { %w[abide yolo tell status_line] }
          let(:roster) { super().merge('status_line' => {}) }
          let(:args) { %w[status_line on hello] }

          it('leaves the alias sentence') { expect(rewrite(args)).to eq(args) }
        end

        context 'when a removed dude has a live role' do
          let(:removed) { { 'lime.birch' => {} } }
          let(:args) { %w[birch on] }
          let(:text) do
            'more than one dude named birch: lime.birch, lime.birch'
          end

          it('aborts with more than') { expect(rewrite(args)).to eq(text) }
        end

        context 'when a dude is named like a colour' do
          let(:roster) { super().merge('green' => {}) }
          let(:args) { %w[color green] }

          it('keeps color green for the color') do
            expect(rewrite(args)).to eq(args)
          end
        end

        context 'when claude is not on PATH' do
          let(:known_pool) { raise Claude::Failure::Missing }
          let(:args) { %w[kiwi on] }

          before { stub(registry).known { roster.keys } }

          it('raises Missing') do
            expect { rewrite(args) }.to raise_error(Claude::Failure::Missing)
          end
          it('reads a name') { expect(rewrite(%w[kiwi])).to eq(%w[@ kiwi]) }
        end

        context 'when a command word is also a dude name' do
          let(:roster) { super().merge('abide' => {}) }
          let(:args) { %w[abide] }

          it('keeps the abide command') { expect(rewrite(args)).to eq(args) }
        end
      end
    end
  end
end
