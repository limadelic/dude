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
          let(:sections) do
            {
              ['wren.md', 'todo'] => ["- water\n"],
              ['wren ⑂ sprig.md', 'todo'] => ["- call\n"],
              ['oak.md', 'todo'] => ["- rake\n"]
            }
          end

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
            sections.each do |(path, verb), section|
              body = Object.new
              stub(body).lines { section }
              stub(Local::Body).new(path, verb) { body }
            end
          end

          describe '#call' do
            context 'with a solo, its fork and a core' do
              before do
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

              before { mock(Terminal).puts("wren ⑂ sprig\n1  call\n") }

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

              before { mock(Terminal).puts("wren\n1  water\n") }

              it(
                'prints the name line plain, with no escape codes'
              ) { sut.call }
            end

            context 'when the verb is rules' do
              let(:words) { %w[ls rules] }
              let(:names) { ['wren'] }
              let(:sections) { { ['wren.md', 'rules'] => ["- rule\n"] } }

              before { mock(Terminal).puts("wren\n1  rule\n") }

              it('prints the lines of the rules section') { sut.call }
            end

            context 'when the verb is riley' do
              let(:words) { %w[ls riley] }
              let(:names) { ['wren'] }
              let(:sections) { { ['wren.md', 'riley'] => ["- keep\n"] } }

              before { mock(Terminal).puts("wren\n- keep\n") }

              it('prints the riley lines as they are') { sut.call }
            end

            context 'when no dude has a section line' do
              let(:names) { ['wren'] }
              let(:sections) { { ['wren.md', 'todo'] => [] } }

              before { mock(Terminal).puts('no todos') }

              it('says no todos in one line') { sut.call }
            end

            context 'when a named dude has no section line' do
              let(:words) { %w[@ wren todo] }
              let(:names) { ['wren'] }
              let(:sections) { { ['wren.md', 'todo'] => [] } }

              before { mock(Terminal).puts("wren\nno todos") }

              it('prints the name above no todos') { sut.call }
            end

            context 'when the rules section is empty' do
              let(:words) { %w[ls rules] }
              let(:names) { ['wren'] }
              let(:sections) { { ['wren.md', 'rules'] => [] } }

              before { mock(Terminal).puts('no rules') }

              it('says no rules in one line') { sut.call }
            end

            context 'when no dude is named' do
              let(:words) { %w[todo] }
              let(:roster) do
                { 'wren ⑂ sprig' => { 'parent' => 'wren', 'fork' => 'sprig' } }
              end

              before do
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
        end
      end
    end
  end
end
