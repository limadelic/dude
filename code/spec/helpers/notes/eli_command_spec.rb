require_relative '../../spec_helper'
require_relative '../../../lib/dude/helpers/notes/eli_command'

describe Dude::Helpers::Notes::EliCommand do
  include RR::DSL

  let(:sut) { described_class.new(words, registry) }
  let(:words) { %w[ls eli] }
  let(:registry) { Object.new }
  let(:selection) { Object.new }
  let(:blocks) { [['🦋 moth', [['moth.wasp', '  moth.wasp']]]] }
  let(:check) { Object.new }
  let(:roster) { { 'moth.wasp' => { 'dom' => 'moth', 'type' => 'solo' } } }
  let(:lines) do
    ['🦋 moth', '  moth.wasp', '    local/x has a date', '1 of 2 fail']
  end

  before do
    stub(Dude::Helpers::Selection).new(words, registry) { selection }
    stub(selection).blocks { blocks }
    stub(registry).roster { roster }
    stub(Dude::Dudes::Checks::EliCheck).new(blocks, roster) { check }
    stub(check).lines { lines }
  end

  describe '#call' do
    context 'when a dude fails' do
      before { stub(check).failed? { true } }

      it 'prints the lines and exits 1' do
        expect do
          expect { sut.call }.to raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        end.to output("#{lines.join("\n")}\n").to_stdout
      end
    end

    context 'when no dude fails' do
      let(:lines) { ['0 of 1 fail'] }

      before { stub(check).failed? { false } }

      it 'prints the count and exits 0' do
        expect { sut.call }.to output("0 of 1 fail\n").to_stdout
      end
    end

    context 'when color is a filter of eli' do
      let(:words) { %w[color eli] }
      let(:lines) { ['0 of 1 fail'] }

      before { stub(check).failed? { false } }

      it 'checks the colored dudes' do
        expect { sut.call }.to output("0 of 1 fail\n").to_stdout
      end
    end

    context 'when the word is global' do
      let(:words) { %w[eli global] }
      let(:native) { Object.new }

      before do
        stub(Dude::Helpers::Notes::EliNative).new('global') { native }
        stub(native).call { 0 }
      end

      it 'runs the native check and exits with its code' do
        expect { sut.call }.to raise_error(SystemExit) do |error|
          expect(error.status).to eq(0)
        end
      end
    end

    context 'when a filter comes before the word global' do
      let(:words) { %w[ls eli global] }

      it 'shows the usage and exits 1' do
        expect do
          expect { sut.call }.to raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        end.to output(/Usage: dude FILTERS/).to_stderr
      end
    end

    context 'when a filter comes before the word local' do
      let(:words) { %w[ls eli local] }

      it 'shows the usage and exits 1' do
        expect do
          expect { sut.call }.to raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        end.to output(/Usage: dude FILTERS/).to_stderr
      end
    end

    context 'when the word is local' do
      let(:words) { %w[eli local] }
      let(:session) { Struct.new(:name).new('moth.wasp') }
      let(:path) { '/fixture/wasp/CLAUDE.local.md' }
      let(:argv) { ['local', path] }
      let(:eli_argv) { Object.new }

      before do
        stub(Dude::Local::Session).current { session }
        stub(Dude::Local::Resolver).path_of('moth.wasp') { path }
        stub(Dude::Dudes::Checks::EliArgv).new(roster) { eli_argv }
        stub(eli_argv).call('moth.wasp', path) { argv }
        stub(File).exist?(path) { true }
      end

      context 'when the local is clean' do
        before { stub(Dude::Eli).local(argv) { 0 } }

        it 'prints nothing and exits 0' do
          expect do
            expect { sut.call }.to raise_error(SystemExit) do |error|
              expect(error.status).to eq(0)
            end
          end.to output('').to_stdout
        end
      end

      context 'when the local has hits' do
        before { stub(Dude::Eli).local(argv) { puts "local/shape is wrong"; 1 } }

        it 'prints the hits and exits 1' do
          expect do
            expect { sut.call }.to raise_error(SystemExit) do |error|
              expect(error.status).to eq(1)
            end
          end.to output("local/shape is wrong\n").to_stdout
        end
      end

      context 'when the local file is missing' do
        before { stub(File).exist?(path) { false } }

        it 'aborts with the path of the missing local' do
          message = 'no local at /fixture/wasp/CLAUDE.local.md'
          expect { sut.call }.to raise_error(SystemExit, message) do |error|
            expect(error.status).to eq(1)
          end
        end
      end

      context 'when the session has no roster row' do
        let(:session) { Struct.new(:name).new('moth.wasp') }
        let(:path) { nil }

        before { stub(Dude::Local::Resolver).path_of('moth.wasp') { nil } }

        it 'aborts with the ask for a row' do
          message = 'No local for moth.wasp: ask dude to add your row.'
          expect { sut.call }.to raise_error(SystemExit, message) do |error|
            expect(error.status).to eq(1)
          end
        end
      end

      context 'when the session has no name' do
        let(:session) { Struct.new(:name).new(nil) }

        before do
          stub(Dude::Local::Resolver).path_of('dude') { path }
          stub(Dude::Dudes::Checks::EliArgv).new(roster) { eli_argv }
          stub(eli_argv).call('dude', path) { argv }
          stub(Dude::Eli).local(argv) { 0 }
        end

        it 'checks the local of dude' do
          expect { sut.call }.to raise_error(SystemExit)
        end

        context 'when the local file is missing under the home' do
          let(:path) { File.join(Dir.home, 'fig/CLAUDE.local.md') }

          before { stub(File).exist?(path) { false } }

          it 'aborts with the path printed as a tilde' do
            message = 'no local at ~/fig/CLAUDE.local.md'
            expect { sut.call }.to raise_error(SystemExit, message) do |error|
              expect(error.status).to eq(1)
            end
          end
        end

        context 'when the dude has no roster row' do
          let(:path) { nil }

          it 'aborts with no dude named dude' do
            message = 'no dude named dude'
            expect { sut.call }.to raise_error(SystemExit, message) do |error|
              expect(error.status).to eq(1)
            end
          end
        end
      end
    end
  end
end
