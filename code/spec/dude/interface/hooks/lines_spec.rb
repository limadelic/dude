require_relative '../../../spec_helper'
require 'dude/interface/hooks/lines'

module Dude
  module Interface
    describe Hooks::Lines do
      let(:record) { Object.new }
      let(:sut) { described_class.new(record) }
      let(:minion) { { 'command' => '/opt/tools/dude minion' } }
      let(:recap_hook) { { 'command' => '/opt/dude recap' } }
      let(:recap) { { 'event' => 'PreCompact', **recap_hook } }
      let(:tool) { { 'event' => 'PreToolUse', **minion } }
      let(:gone) { { 'event' => 'PreToolUse', 'command' => '/old/minion' } }
      let(:mine) { { 'hooks' => [{ 'command' => 'mine save' }] } }
      let(:bare) { { 'hooks' => [recap_hook] } }
      let(:after) { { 'hooks' => { 'PreCompact' => [bare] } } }
      let(:recorded) { [] }

      def add(was, now) = sut.add({ 'hooks' => was }, { 'hooks' => now })

      before { stub(record).part('hooks') { recorded } }

      describe '.of' do
        [
          ['no hooks', {}],
          ['null hooks', { 'hooks' => nil }],
          ['a null event', { 'hooks' => { 'PreCompact' => nil } }],
          ['a group with no hooks', { 'hooks' => { 'PreCompact' => [{}] } }]
        ].each do |name, settings|
          context "with #{name}" do
            it('is empty') { expect(described_class.of(settings)).to eq([]) }
          end
        end

        it('has a line per command') do
          expect(described_class.of(after)).to eq([recap])
        end
      end

      describe '#add' do
        context 'with no record' do
          let(:recorded) { nil }

          before { mock(record).put('hooks', [recap]) }

          it('records the lines that are new') { sut.add({}, after) }
        end

        context 'with null hooks in the record' do
          let(:recorded) { nil }

          before { mock(record).put('hooks', [recap]) }

          it('records the new line over the null') { sut.add({}, after) }
        end

        context 'when the line was there before' do
          before { mock(record).put('hooks', []) }

          it('records no line that was there') { sut.add(after, after) }
        end

        context 'with a recorded line that is still there' do
          let(:recorded) { [recap] }

          before { mock(record).put('hooks', [recap]) }

          it('keeps it') { sut.add(after, after) }
        end

        context 'with a recorded line that is also new' do
          let(:recorded) { [recap] }

          before { mock(record).put('hooks', [recap]) }

          it('records a line once when kept and new') { sut.add({}, after) }
        end

        context 'when a recorded line is gone' do
          let(:recorded) { [gone] }

          before { mock(record).put('hooks', [recap]) }

          it('drops it and records the new line') { sut.add({}, after) }
        end

        context 'when the only recorded line is gone' do
          let(:recorded) { [gone] }

          before { mock(record).put('hooks', []) }

          it('records nothing') { sut.add({}, {}) }
        end

        context 'with a line aimed at the new path' do
          let(:old) { { 'command' => '/old/bin/dude minion dude' } }
          let(:group) { { 'matcher' => 'Bash|Edit|Write', 'hooks' => [old] } }
          let(:was) { { 'PreToolUse' => [group] } }
          let(:now) { { 'PreToolUse' => [{ 'hooks' => [minion] }] } }

          before { mock(record).put('hooks', [tool]) }

          it('records only the new command') { add(was, now) }
        end

        context 'with a line of the user before and after' do
          let(:started) do
            { 'event' => 'SessionStart', 'matcher' => 'compact', **recap_hook }
          end
          let(:was) { { 'PreCompact' => [mine] } }
          let(:now) do
            {
              'PreCompact' => [mine, bare],
              'PreToolUse' => [{ 'hooks' => [minion] }],
              'SessionStart' => [{ 'matcher' => 'compact', **bare }]
            }
          end

          before { mock(record).put('hooks', [recap, tool, started]) }

          it('records only ours') { add(was, now) }
        end

        context 'with a null group of the user' do
          let(:was) { { 'Stop' => [{ 'hooks' => nil }] } }
          let(:now) { { **was, 'PreCompact' => [bare] } }

          before { mock(record).put('hooks', [recap]) }

          it('records only ours') { add(was, now) }
        end
      end

      describe '#forget' do
        it('removes the hooks') { mock(record).put('hooks', nil); sut.forget }
      end
    end
  end
end
