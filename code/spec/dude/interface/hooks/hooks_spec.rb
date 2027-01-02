require_relative '../../../spec_helper'
require 'dude/interface/hooks'

module Dude
  module Interface
    describe Hooks do
      let(:sut) do
        described_class.new(groups: groups, file: file, lines: lines)
      end
      let(:groups) { Object.new }
      let(:file) { Object.new }
      let(:lines) { Object.new }
      let(:data) { { 'theme' => 'dark' } }
      let(:other) { { 'theme' => 'dark', 'hooks' => {} } }
      let(:usage) { 'Usage: dude hooks [on|off]' }
      let(:broken) do
        '~/.claude/settings.json is not valid JSON, ' \
          'repair it and type the command again'
      end

      before do
        stub(file).read { data }
        stub(file).hold { |&block| block.call }
      end

      def run(*words) = sut.run(words)

      it 'prints the usage for any other word' do
        expect_abort(usage) { run('nope') }
      end

      it 'prints the usage with no word' do
        expect_abort(usage) { run }
      end

      it 'prints the usage with two words' do
        expect_abort(usage) { run('on', 'off') }
      end

      describe 'on' do
        before { stub(groups).place(data) { placed } }

        context 'with hooks to add' do
          let(:placed) { other }

          before do
            mock(file).write(other).ordered
            mock(lines).add(data, other).ordered
            mock(Terminal).puts('hooks are on')
          end

          it 'writes them, records them and says on' do
            run('on')
          end

          context 'with the defaults' do
            let(:sut) { described_class.new }

            before do
              stub(Env).bin { '/x/dude' }
              stub(Env).claude { '/h' }
              stub(Hooks::Groups).new('/x/dude') { groups }
              stub(Claude::Settings::SettingsFile)
                .new('/h/settings.json') { file }
              stub(Hooks::Lines).new { lines }
            end

            it 'writes the settings of the home' do
              run('on')
            end
          end
        end

        context 'with the hooks there' do
          let(:placed) { data }

          before do
            dont_allow(file).write
            dont_allow(lines).add
            mock(Terminal).puts('hooks are on already')
          end

          it 'writes nothing and says on already' do
            run('on')
          end
        end

        context 'with a manual group of ours in the hooks' do
          let(:recap) { { 'type' => 'command', 'command' => 'dude recap' } }
          let(:manual) { { 'matcher' => 'manual', 'hooks' => [recap] } }
          let(:data) { { 'hooks' => { 'PreCompact' => [manual] } } }
          let(:placed) { data }

          before do
            dont_allow(file).write
            dont_allow(lines).add
            mock(Terminal).puts('hooks are on already')
          end

          it 'changes no byte and says on already' do
            run('on')
          end
        end
      end

      describe 'off' do
        before { stub(groups).clear(data) { left } }

        context 'with hooks to take out' do
          let(:left) { other }

          before do
            mock(file).write(other).ordered
            mock(lines).forget.ordered
            mock(Terminal).puts('hooks are off')
          end

          it 'writes the rest, forgets the record and says off' do
            run('off')
          end
        end

        context 'with no hooks' do
          let(:left) { data }

          before do
            mock(lines).forget
            mock(Terminal).puts('hooks are off already')
          end

          it 'writes nothing, forgets the record and says off already' do
            run('off')
          end

          context 'with empty settings' do
            let(:data) { {} }

            before { dont_allow(file).write }

            it 'makes no file and says off already' do
              run('off')
            end
          end

          context 'with an empty hooks map' do
            let(:data) { { 'hooks' => {} } }

            before { dont_allow(file).write }

            it 'changes no byte and says off already' do
              run('off')
            end
          end
        end
      end

      describe 'the hold' do
        let(:placed) { data }

        before do
          stub(groups).place(data) { placed }
          mock(file).hold { |&block| block.call }
          mock(Terminal).puts('hooks are on already')
        end

        it('holds the file for on') { run('on') }
      end

      describe '#on?' do
        before do
          stub(groups).place(data) { placed }
          dont_allow(file).write
        end

        context 'with the hooks there' do
          let(:placed) { data }

          it('is true') { expect(sut.on?).to be(true) }
        end

        context 'with hooks to add' do
          let(:placed) { other }

          it('is false') { expect(sut.on?).to be(false) }

          context 'with empty settings' do
            let(:data) { {} }

            it('is false and makes no file') { expect(sut.on?).to be(false) }
          end
        end
      end

      context 'with settings that are not valid JSON' do
        let(:data) { nil }

        before do
          dont_allow(file).write
          dont_allow(lines).add
        end

        it 'stops on' do
          expect_abort(broken) { run('on') }
        end

        it 'stops off' do
          expect_abort(broken) { run('off') }
        end

        it 'stops on?' do
          expect_abort(broken) { sut.on? }
        end
      end
    end
  end
end
