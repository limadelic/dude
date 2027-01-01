require_relative '../../../../spec_helper'
require 'dude/interface/commands/notes/section_command'
require 'dude/interface/commands/notes/caller_section'

module Dude
  module Interface
    module Commands
      module Notes
        describe SectionCommand do
          let(:sut) { described_class.new(words, registry) }
          let(:words) { %w[ls todo] }
          let(:registry) { Object.new }
          let(:selection) { Object.new }
          let(:session) { Object.new }
          let(:callee) { Object.new }
          let(:reader) { Object.new }
          let(:jobs) { [] }
          let(:roster) do
            {
              'wren' => { 'type' => 'solo' },
              'wren ⑂ sprig' => { 'parent' => 'wren', 'fork' => 'sprig' },
              'oak' => { 'type' => 'core' }
            }
          end
          let(:names) { roster.keys }

          before do
            stub(Claude::Job::Reader).new { reader }
            stub(reader).call { jobs }
            stub(registry).roster { roster }
            stub(Target::Selection).new(words, registry) { selection }
            stub(selection).dude_names { names }
            stub(Local::Resolver).path_of('wren') { 'wren.md' }
            stub(Local::Resolver).path_of('wren ⑂ sprig') do
              'wren ⑂ sprig.md'
            end
            stub(Local::Resolver).path_of('oak') { 'oak.md' }
          end

          describe '.heading' do
            it('is the bare name with no session color') do
              expect(described_class.heading('wren', nil)).to eq('wren')
            end
          end

          describe '#call' do
            context 'with a solo, its fork and a core' do
              before do
                water = Object.new
                stub(water).lines { ["- water\n"] }
                stub(Local::Body).new('wren.md', 'todo') { water }
                sprig = Object.new
                stub(sprig).lines { ["- call\n"] }
                stub(Local::Body).new('wren ⑂ sprig.md', 'todo') { sprig }
                oak = Object.new
                stub(oak).lines { ["- rake\n"] }
                stub(Local::Body).new('oak.md', 'todo') { oak }
                mock(Terminal).puts("wren\n1  water\n").ordered
                mock(Terminal).puts("wren ⑂ sprig\n1  call\n").ordered
                mock(Terminal).puts("oak\n1  rake\n").ordered
              end

              it('prints the name and the section lines of each dude') do
                sut.call
              end
            end

            context 'when a fork is named alone' do
              let(:words) { %w[@ wren ⑂ sprig todo] }
              let(:names) { ['wren ⑂ sprig'] }

              before do
                sprig = Object.new
                stub(sprig).lines { ["- call\n"] }
                stub(Local::Body).new('wren ⑂ sprig.md', 'todo') { sprig }
                mock(Terminal).puts("wren ⑂ sprig\n1  call\n")
              end

              it 'prints the name and the section lines of the fork itself' do
                sut.call
              end
            end

            context 'when the named dude has a color' do
              let(:words) { %w[@ wren todo] }
              let(:names) { ['wren'] }
              let(:roster) { { 'wren' => { 'type' => 'solo', 'id' => 'sid' } } }
              let(:jobs) { [{ sessionId: 'sid', color: 'green' }] }

              before do
                water = Object.new
                stub(water).lines { ["- water\n"] }
                stub(Local::Body).new('wren.md', 'todo') { water }
                mock(Terminal).puts(
                  "\e[38;2;0;0;0;48;2;22;163;74mwren\e[0m\n1  water\n"
                )
              end

              it('paints the name line in the color of that dude') { sut.call }
            end

            context 'when a named fork has a color' do
              let(:words) { %w[@ wren ⑂ sprig todo] }
              let(:names) { ['wren ⑂ sprig'] }
              let(:roster) do
                {
                  'wren ⑂ sprig' => {
                    'parent' => 'wren', 'fork' => 'sprig', 'id' => 'fid'
                  }
                }
              end
              let(:jobs) { [{ sessionId: 'fid', color: 'green' }] }

              before do
                sprig = Object.new
                stub(sprig).lines { ["- call\n"] }
                stub(Local::Body).new('wren ⑂ sprig.md', 'todo') { sprig }
                mock(Terminal).puts(
                  "\e[38;2;0;0;0;48;2;22;163;74mwren ⑂ sprig\e[0m\n1  call\n"
                )
              end

              it('paints the name line of the fork in its color') { sut.call }
            end

            context 'when the named dude has its color set to default' do
              let(:words) { %w[@ wren todo] }
              let(:names) { ['wren'] }
              let(:roster) { { 'wren' => { 'type' => 'solo', 'id' => 'sid' } } }
              let(:jobs) { [{ sessionId: 'sid', color: 'default' }] }

              before do
                water = Object.new
                stub(water).lines { ["- water\n"] }
                stub(Local::Body).new('wren.md', 'todo') { water }
                mock(Terminal).puts("wren\n1  water\n")
              end

              it(
                'prints the name line plain, with no escape codes'
              ) { sut.call }
            end

            context 'when the verb is rules' do
              let(:words) { %w[ls rules] }
              let(:names) { ['wren'] }

              before do
                rule = Object.new
                stub(rule).lines { ["- rule\n"] }
                stub(Local::Body).new('wren.md', 'rules') { rule }
                mock(Terminal).puts("wren\n1  rule\n")
              end

              it('prints the lines of the rules section') { sut.call }
            end

            context 'when the verb is riley' do
              let(:words) { %w[ls riley] }
              let(:names) { ['wren'] }

              before do
                keep = Object.new
                stub(keep).lines { ["- keep\n"] }
                stub(Local::Body).new('wren.md', 'riley') { keep }
                mock(Terminal).puts("wren\n- keep\n")
              end

              it('prints the riley lines as they are') { sut.call }
            end

            context 'when no dude has a section line' do
              let(:names) { ['wren'] }

              before do
                body = Object.new
                stub(body).lines { [] }
                stub(Local::Body).new('wren.md', 'todo') { body }
                mock(Terminal).puts('no todos')
              end

              it('says no todos in one line') { sut.call }
            end

            context 'when a named dude has no section line' do
              let(:words) { %w[@ wren todo] }
              let(:names) { ['wren'] }

              before do
                body = Object.new
                stub(body).lines { [] }
                stub(Local::Body).new('wren.md', 'todo') { body }
                mock(Terminal).puts("wren\nno todos")
              end

              it('prints the name above no todos') { sut.call }
            end

            context 'when the rules section is empty' do
              let(:words) { %w[ls rules] }
              let(:names) { ['wren'] }

              before do
                body = Object.new
                stub(body).lines { [] }
                stub(Local::Body).new('wren.md', 'rules') { body }
                mock(Terminal).puts('no rules')
              end

              it('says no rules in one line') { sut.call }
            end

            context 'when the section is cut or set' do
              let(:words) { %w[todo rm 1] }
              let(:edit) { Object.new }

              before do
                stub(ListEdit).new(words, registry) { edit }
                mock(edit).call
              end

              it('hands the edit to ListEdit') { sut.call }
            end

            context 'when no dude is named' do
              let(:words) { %w[todo] }
              let(:roster) do
                { 'wren ⑂ sprig' => { 'parent' => 'wren', 'fork' => 'sprig' } }
              end

              before do
                sprig = Object.new
                stub(sprig).lines { ["- call\n"] }
                stub(Local::Body).new('wren ⑂ sprig.md', 'todo') { sprig }
                stub(Claude::Session).current { session }
                stub(session).name { 'wren ⑂ sprig' }
                stub(CallerSection).new(
                  %w[@ wren ⑂ sprig todo], registry
                ) { callee }
                mock(callee).call
              end

              it(
                'hands the section of the caller to CallerSection'
              ) { sut.call }
            end
          end

          describe 'without a name' do
            let(:words) { %w[todo] }
            let(:own) { Object.new }
            let(:body) { Object.new }
            let(:global) { Object.new }
            let(:lines) { [] }
            let(:global_lines) { ["- keep: x\n"] }
            let(:path) { nil }

            before do
              stub(Local::CallerLocal).new(registry) { own }
              stub(own).name { nil }
              stub(own).path { path }
              stub(Local::Body).new(nil, 'todo') { body }
              stub(body).lines { lines }
              stub(Local::Section::GlobalPart).new(
                ['todo'], lines, anything
              ) { global }
              stub(global).lines { global_lines }
            end

            context 'when the local and the global have lines' do
              let(:path) { 'wren.md' }
              let(:lines) { ["- call\n"] }

              before do
                stub(Env).tilde('wren.md') { '~/wren.md' }
                stub(Local::Body).new('wren.md', 'todo') { body }
                mock(Terminal).puts('~/wren.md').ordered
                mock(Terminal).puts("1  call\n").ordered
                mock(Terminal).puts('global').ordered
                mock(Terminal).puts("- keep: x\n").ordered
              end

              it('prints the local lines, then the global part') { sut.call }
            end

            context 'when only the global has lines' do
              before do
                mock(Terminal).puts('global').ordered
                mock(Terminal).puts("- keep: x\n").ordered
              end

              it('prints only the global part') { sut.call }
            end

            context 'when the global has no lines either' do
              let(:global_lines) { [] }

              before do
                mock(Terminal).abort(SectionCommand::NO_FOLDER) do
                  raise 'aborted'
                end
              end

              it('aborts') { expect { sut.call }.to raise_error('aborted') }
            end

            context 'when the local and the global are empty' do
              let(:path) { 'wren.md' }
              let(:global_lines) { [] }

              before do
                stub(Local::Body).new('wren.md', 'todo') { body }
                mock(Terminal).puts('wren.md').ordered
                mock(Terminal).puts('no todos').ordered
              end

              it('says no todos under the local path') { sut.call }
            end
          end

          describe '#own_section' do
            let(:words) { %w[todo] }
            let(:own) { Object.new }
            let(:body) { Object.new }
            let(:global) { Object.new }
            let(:callee) { Object.new }
            let(:caller_words) { %w[@ wren ⑂ sprig todo] }
            let(:lines) { [] }
            let(:global_lines) { ["- keep: x\n"] }

            before do
              stub(Local::CallerLocal).new(registry) { own }
              stub(own).name { 'wren ⑂ sprig' }
              stub(own).path { 'wren ⑂ sprig.md' }
              stub(Local::Body).new('wren ⑂ sprig.md', 'todo') { body }
              stub(body).lines { lines }
              stub(Local::Section::GlobalPart).new(
                ['todo'], lines, anything
              ) { global }
              stub(global).lines { global_lines }
            end

            context 'when the local is empty and the global has lines' do
              before do
                mock(Terminal).puts('global')
                mock(Terminal).puts("- keep: x\n")
                dont_allow(CallerSection).new
              end

              it('prints only the global part') { sut.call }
            end

            context 'when the verb is an alias' do
              let(:words) { %w[todos] }

              before do
                stub(Local::Body).new('wren ⑂ sprig.md', 'todos') { body }
                mock(Terminal).puts('global')
                mock(Terminal).puts("- keep: x\n")
                dont_allow(CallerSection).new
              end

              it('finds the global part of the section') { sut.call }
            end

            context 'when the local is empty and the global has none' do
              let(:global_lines) { [] }

              before do
                stub(CallerSection).new(caller_words, registry) { callee }
                mock(callee).call
              end

              it('hands the empty section to CallerSection') { sut.call }
            end

            context 'when the local has lines and the global has lines' do
              let(:lines) { ["- call\n"] }

              before do
                stub(CallerSection).new(caller_words, registry) { callee }
                mock(callee).call
                mock(Terminal).puts('global')
                mock(Terminal).puts("- keep: x\n")
              end

              it('prints the global part after the local') { sut.call }
            end

            context 'when the local has lines and the global has none' do
              let(:lines) { ["- call\n"] }
              let(:global_lines) { [] }

              before do
                stub(CallerSection).new(caller_words, registry) { callee }
                mock(callee).call
              end

              it('prints only the local') { sut.call }
            end

            context 'when the caller has no local file' do
              before do
                stub(own).path { nil }
                mock(Terminal).abort(anything) { raise 'aborted' }
              end

              it { expect { sut.call }.to raise_error('aborted') }
            end
          end
        end
      end
    end
  end
end
