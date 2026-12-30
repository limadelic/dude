require_relative '../../../spec_helper'
require 'dude/interface/cli'

module Dude
  module Interface
    module Help
      describe Cli, '.help' do
        let(:shell) { Object.new }
        let(:book_shell) { Object.new }

        before { stub(shell).say }

        def missing(list, klass)
          lacks(list, klass.all_commands.reject { |_, c| c.hidden? }.keys)
        end

        def lacks(list, names)
          names.reject do |name|
            list.any? { |row| row.first.split.include?(name) }
          end
        end

        describe 'the wrapped shell' do
          before do
            mock(BookShell).new(shell) { book_shell }
            mock(WholeShell).new(book_shell) { shell }
            stub(shell).print_table
          end

          it('wraps the shell in a whole one') { described_class.help(shell) }
        end

        describe 'the help without a subcommand' do
          before do
            mock(BookShell).new(shell) { book_shell }
            mock(WholeShell).new(book_shell) { shell }
            mock(shell).print_table(
              satisfy do |list|
                list.none? { |row| row.first.split.include?('cli') }
              end,
              indent: 2, truncate: true
            )
          end

          it 'prints no cli prefix' do described_class.help(shell) end
        end

        describe 'the help with a subcommand' do
          before do
            mock(BookShell).new(shell) { book_shell }
            mock(WholeShell).new(book_shell) { shell }
            mock(shell).print_table(
              satisfy do |list|
                list.any? { |row| row.first.split.include?('cli') }
              end,
              indent: 2, truncate: true
            )
          end

          it 'prints the cli prefix' do described_class.help(shell, true) end
        end

        describe 'the help of dude' do
          before do
            mock(BookShell).new(shell) { book_shell }
            mock(WholeShell).new(book_shell) { shell }
            mock(shell).print_table(
              satisfy { |list| missing(list, described_class) == [] },
              indent: 2, truncate: true
            )
          end

          it 'lists every command of dude' do described_class.help(shell) end
        end

        describe Commands::TranscriptCommand, '.namespace' do
          let(:spaced) { described_class.namespace }

          it 'drops _command' do
            expect(spaced).to eq('dude:interface:commands:transcript')
          end
        end

        describe 'the namespace of cli' do
          let(:spaced) { described_class.namespace }

          it 'keeps the name of cli' do
            expect(spaced).to eq('dude:interface:cli')
          end
        end

        describe 'the route of transcript help' do
          let(:transcript) { Commands::TranscriptCommand }

          before { mock(transcript).help(shell, true) }

          it 'routes transcript help to help' do
            described_class.start(%w[transcript help], shell: shell)
          end
        end

        describe Commands::TranscriptCommand, '.help' do
          describe 'the rows of transcript' do
            before do
              mock(shell).print_table(
                satisfy do |list|
                  list.none? { |r| r.first.include?('_command') }
                end,
                indent: 2, truncate: false
              )
            end

            it 'prints no _command of transcript' do
              described_class.help(shell, true)
            end
          end

          describe 'the cut of transcript' do
            let(:descriptions) do
              [
                '# Describe subcommands or one specific subcommand',
                '# Scan transcripts and update usage cache',
                '# Print a tree of all available commands'
              ]
            end

            before do
              mock(shell).print_table(
                satisfy { |list| list.map(&:last) == descriptions },
                indent: 2, truncate: false
              )
            end

            it 'asks for whole transcript lines' do
              described_class.help(shell, true)
            end
          end

          describe 'the commands of transcript' do
            before do
              mock(shell).print_table(
                satisfy { |list| lacks(list, %w[help tree scan]).empty? },
                indent: 2, truncate: false
              )
            end

            it 'names transcript commands' do
              described_class.help(shell, true)
            end
          end
        end
      end
    end

    module Commands
      module Notes
        describe RecapCommand, '.help' do
          let(:shell) { Object.new }

          before { stub(shell).say }

          def lacks(list, names)
            names.reject do |name|
              list.any? { |row| row.first.split.include?(name) }
            end
          end

          describe 'the rows of recap' do
            before do
              mock(shell).print_table(
                satisfy do |list|
                  list.none? { |r| r.first.include?('_command') }
                end,
                indent: 2, truncate: false
              )
            end

            it 'prints no _command of recap' do
              described_class.help(shell, true)
            end
          end

          describe 'the cut of recap' do
            let(:descriptions) do
              [
                '# Describe subcommands or one specific subcommand',
                '# Print a tree of all available commands'
              ]
            end

            before do
              mock(shell).print_table(
                satisfy { |list| list.map(&:last) == descriptions },
                indent: 2, truncate: false
              )
            end

            it 'asks for whole recap lines' do
              described_class.help(shell, true)
            end
          end

          describe 'the commands of recap' do
            before do
              mock(shell).print_table(
                satisfy { |list| lacks(list, %w[help tree]).empty? },
                indent: 2, truncate: false
              )
            end

            it 'names recap commands' do
              described_class.help(shell, true)
            end
          end
        end
      end
    end
  end
end
