require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/interface/commands/notes/local_set'

module Dude
  module Interface
    module Commands
      module Notes
        describe LocalSet do
          let(:sut) { described_class.new(words, registry, own: own) }
          let(:run) { sut.call }
          let(:registry) { Object.new }
          let(:own) { Object.new }
          let(:selection) { Object.new }
          let(:write) { Object.new }
          let(:path) { '/fig/ox/CLAUDE.local.md' }
          let(:fig) { '/fig/fig/CLAUDE.local.md' }
          let(:cut_riley) do
            'the riley is not cut, change it with: dude set riley WORDS'
          end
          let(:own_only) { "you can only write your own local: #{path}" }
          let(:unknown) { 'no dude named ghost' }
          let(:start) do
            'no local here or above, start one with: dude set KEY WORDS'
          end

          context 'when the key is the riley' do
            before do
              stub(own).name { 'ox' }
              stub(Local::Resolver).path_of('ox') { path }
              stub(Files).exist?(path) { true }
            end

            context 'with words' do
              let(:words) { %w[set riley is down] }

              before do
                mock(Local::Key::KeySet).new(path, 'riley', 'is down') { write }
                mock(write).call
              end

              it('writes the riley') { run }
            end

            context 'in capitals with words' do
              let(:words) { %w[set Riley is down] }

              before do
                mock(Local::Key::KeySet).new(path, 'riley', 'is down') { write }
                mock(write).call
              end

              it('writes the riley') { run }
            end

            context 'when it is cut' do
              let(:words) { %w[set riley off] }

              before { dont_allow(Local::Key::KeySet).new }

              it('refuses the cut') do
                expect { run }.to raise_error(Refusal, cut_riley)
              end
            end

            context 'in capitals when it is cut' do
              let(:words) { %w[set Riley off] }

              before { dont_allow(Local::Key::KeySet).new }

              it('refuses the cut') do
                expect { run }.to raise_error(Refusal, cut_riley)
              end
            end
          end

          context 'when the key ends with a colon' do
            let(:words) { %w[set task: write it] }

            before do
              stub(own).name { 'ox' }
              stub(Local::Resolver).path_of('ox') { path }
              stub(Files).exist?(path) { true }
              mock(Local::Key::KeySet).new(path, 'task', 'write it') { write }
              mock(write).call
            end

            it('drops the colon') { run }
          end

          context 'when the caller writes its own local with no name' do
            let(:words) { %w[set role nest] }

            before do
              stub(own).name { 'ox' }
              stub(Local::Resolver).path_of('ox') { path }
              stub(Files).exist?(path) { true }
              mock(Local::Key::KeySet).new(path, 'role', 'nest') { write }
              mock(write).call
            end

            it('writes the line') { expect { run }.not_to output.to_stdout }
          end

          context 'when the caller cuts a key of its own local' do
            let(:words) { %w[set role off] }
            let(:shown) { "1  role: old\n" }

            before do
              stub(own).name { 'ox' }
              stub(Local::Resolver).path_of('ox') { path }
              stub(Files).exist?(path) { true }
              mock(Local::Key::KeySet).new(path, 'role', nil) { write }
              mock(write).call { shown.chomp }
            end

            it('prints the row') { expect { run }.to output(shown).to_stdout }
          end

          context 'when the caller names itself' do
            let(:words) { %w[@ ox set role nest] }

            before do
              stub(Target::Selection)
                .new(words, registry) { selection }
              stub(selection).dude_names { ['ox'] }
              stub(own).name { 'ox' }
              stub(Local::Resolver).path_of('ox') { path }
              stub(Files).exist?(path) { true }
              mock(Local::Key::KeySet).new(path, 'role', 'nest') { write }
              mock(write).call
            end

            it('writes the line') { run }
          end

          context 'when a caller names another dude' do
            let(:words) { %w[@ fig set role nest] }

            before do
              stub(Target::Selection)
                .new(words, registry) { selection }
              stub(selection).dude_names { ['fig'] }
              stub(own).name { 'ox' }
              stub(own).path { path }
              dont_allow(Local::Key::KeySet).new
            end

            it('refuses') { expect { run }.to raise_error(Refusal, own_only) }
          end

          context 'when a plain shell names another dude' do
            let(:words) { %w[@ fig set role nest] }

            before do
              stub(Target::Selection)
                .new(words, registry) { selection }
              stub(selection).dude_names { ['fig'] }
              stub(own).name { nil }
              stub(Local::Resolver).path_of('fig') { fig }
              stub(Files).exist?(fig) { true }
              mock(Local::Key::KeySet).new(fig, 'role', 'nest') { write }
              mock(write).call
            end

            it('writes the line') { run }
          end

          context 'when the named dude has no local file' do
            let(:words) { %w[@ fig set role nest] }

            before do
              stub(Target::Selection)
                .new(words, registry) { selection }
              stub(selection).dude_names { ['fig'] }
              stub(own).name { nil }
              stub(Local::Resolver).path_of('fig') { fig }
              stub(Files).exist?(fig) { false }
              stub(Files).mkdir_p('/fig/fig') { nil }
              mock(Files).write(fig, '')
              mock(Local::Key::KeySet).new(fig, 'role', 'nest') { write }
              mock(write).call
            end

            it('makes the local of fig') { run }
          end

          context 'when the name has no path' do
            let(:words) { %w[@ fig set role nest] }

            before do
              stub(Target::Selection)
                .new(words, registry) { selection }
              stub(selection).dude_names { ['fig'] }
              stub(own).name { nil }
              stub(Local::Resolver).path_of('fig') { nil }
              dont_allow(Files).exist?
              dont_allow(Local::Key::KeySet).new
            end

            let(:refusal) { [Dudes::NoDude, 'fig has no local'] }

            it('says no local') { expect { run }.to raise_error(*refusal) }
          end

          context 'when the named dude is unknown' do
            let(:words) { %w[@ ghost set role nest] }

            before do
              stub(Target::Selection)
                .new(words, registry) { selection }
              stub(selection).dude_names { [] }
              dont_allow(Local::Key::KeySet).new
            end

            it('refuses ghost') do
              expect { run }.to raise_error(Refusal, unknown)
            end
          end

          context 'when a plain shell has a local above' do
            let(:words) { %w[set role nest] }

            before do
              stub(own).name { nil }
              stub(own).path { path }
              stub(Files).exist?(path) { true }
              mock(Terminal).puts(path)
              mock(Local::Key::KeySet).new(path, 'role', 'nest') { write }
              mock(write).call
            end

            it('prints the path and writes') { run }
          end

          context 'when a plain shell has no local above' do
            let(:words) { %w[set role nest] }

            before do
              stub(own).name { nil }
              stub(own).path { nil }
              stub(Env).here { '/fig/ox' }
              stub(Files).exist?(path) { false }
              stub(Files).mkdir_p('/fig/ox') { nil }
              mock(Files).write(path, '')
              mock(Terminal).puts(path)
              mock(Local::Key::KeySet).new(path, 'role', 'nest') { write }
              mock(write).call
            end

            it('makes the local here') { run }
          end

          context 'when a plain shell cuts a key with no local above' do
            let(:words) { %w[set role off] }

            before do
              stub(own).name { nil }
              stub(own).path { nil }
              stub(Env).here { '/fig/ox' }
              stub(Files).exist?(path) { false }
              dont_allow(Files).write
              dont_allow(Local::Key::KeySet).new
            end

            it('says how to start one') do
              expect { run }.to raise_error(Refusal, start)
            end
          end

          context 'when a set names two dudes' do
            let(:words) { %w[@ fig set role nest] }

            before do
              stub(Target::Selection)
                .new(words, registry) { selection }
              stub(selection).dude_names { %w[fig ox] }
              dont_allow(Local::Key::KeySet).new
            end

            it('refuses') do
              expect { run }.to raise_error(Refusal, Usage::MANY)
            end
          end

          context 'when a cut names two dudes' do
            let(:words) { %w[@ fig set role off] }

            before do
              stub(Target::Selection)
                .new(words, registry) { selection }
              stub(selection).dude_names { %w[fig ox] }
              dont_allow(Local::Key::KeySet).new
            end

            it('refuses') do
              expect { run }.to raise_error(Refusal, Usage::MANY)
            end
          end
        end
      end
    end
  end
end
