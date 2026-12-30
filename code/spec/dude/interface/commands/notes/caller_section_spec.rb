require_relative '../../../../spec_helper'
require 'dude/interface/commands/notes/caller_section'

module Dude
  module Interface
    module Commands
      module Notes
        describe CallerSection do
          let(:sut) { described_class.new(%w[todo], registry) }
          let(:registry) { Object.new }
          let(:selection) { Object.new }
          let(:reader) { Object.new }
          let(:body) { Object.new }
          let(:session) { Object.new }
          let(:caller_name) { 'wren ⑂ sprig' }
          let(:named) { %w[@ wren ⑂ sprig todo] }
          let(:jobs) { [] }
          let(:painted) do
            "\e[38;2;0;0;0;48;2;22;163;74mwren ⑂ sprig\e[0m\n1  call\n"
          end
          let(:roster) do
            { 'wren ⑂ sprig' => { 'parent' => 'wren', 'fork' => 'sprig' } }
          end

          before do
            stub(Claude::Session).current { session }
            stub(session).name { caller_name }
            stub(registry).roster { roster }
            stub(Claude::Job::Reader).new { reader }
            stub(reader).call { jobs }
            stub(Target::Selection).new(named, registry) { selection }
            stub(selection).dude_names { ['wren ⑂ sprig'] }
            stub(Local::Resolver).path_of('wren ⑂ sprig') do
              'wren ⑂ sprig.md'
            end
            stub(Local::Body).new('wren ⑂ sprig.md', 'todo') { body }
            stub(body).lines { ["- call\n"] }
          end

          describe '#call' do
            context 'with no color' do
              before { mock(Terminal).puts("wren ⑂ sprig\n1  call\n") }

              it('prints the caller and its section lines') { sut.call }
            end

            context 'when the caller has a color' do
              let(:jobs) { [{ sessionId: 'sid', color: 'green' }] }

              before do
                stub(Env).session { 'sid' }
                mock(Terminal).puts(painted)
              end

              it('paints the name line in the caller color') { sut.call }
            end

            context 'when there is no session and no local above' do
              let(:caller_name) { nil }
              let(:none) { Object.new }
              let(:part) { Object.new }
              let(:start) do
                "no local here or above, start one with: dude set KEY WORDS\n"
              end

              before do
                stub(Env).here { '/fixture/plum' }
                stub(Files).file?(anything) { false }
                stub(Local::Body).new(nil, 'todo') { none }
                stub(none).lines { [] }
                stub(Local::Section::GlobalPart).new(
                  ['todo'], [], anything
                ) { part }
                stub(part).lines { [] }
              end

              it('aborts with the command that starts one') do
                expect_abort(start) { sut.call }
              end
            end

            context 'when the caller has no row and a local above' do
              let(:caller_name) { 'moth' }
              let(:plum) { '/fixture/plum/CLAUDE.local.md' }

              before do
                stub(Env).here { '/fixture/plum/figs' }
                stub(Files).file?(anything) { |file| file == plum }
                stub(Local::Body).new(plum, 'todo') { body }
                mock(Terminal).puts(plum)
                mock(Terminal).puts("1  call\n")
              end

              it('prints the path, then the section lines') { sut.call }
            end
          end
        end
      end
    end
  end
end
