require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/helpers/notes/local_edit'

module Dude
  module Helpers
    module Notes
      describe LocalEdit do
        let(:sut) { described_class.new(words, registry, own: own) }
        let(:run) { sut.call }
        let(:registry) { Object.new }
        let(:own) { Object.new }
        let(:selection) { Object.new }
        let(:write) { Object.new }
        let(:path) { '/fig/ox/CLAUDE.local.md' }
        let(:fig) { '/fig/fig/CLAUDE.local.md' }
        let(:riley) { 'only the human writes the riley' }
        let(:own_only) { "you can only write your own local: #{path}" }
        let(:missing) { 'No local for fig: ask dude to add your row.' }
        let(:unknown) { 'no dude named ghost' }
        let(:session) { "run this in a dude's session, with ! in front" }

        context 'when the key is the riley' do
          before do
            stub(own).name { 'ox' }
            dont_allow(Local::Key::KeyEdit).new
          end

          context 'as riley' do
            let(:words) { %w[edit riley is down] }

            it('refuses riley') do
              expect { run }.to raise_error(Refusal, riley)
            end
          end

          context 'with a colon' do
            let(:words) { %w[edit riley: is down] }

            it('refuses riley:') do
              expect { run }.to raise_error(Refusal, riley)
            end
          end

          context 'in capitals' do
            let(:words) { %w[edit Riley: is down] }

            it('refuses Riley:') do
              expect { run }.to raise_error(Refusal, riley)
            end
          end

          context 'when it is cut' do
            let(:words) { %w[edit riley off] }

            it('refuses the cut') do
              expect { run }.to raise_error(Refusal, riley)
            end
          end
        end

        context 'when the key ends with a colon' do
          let(:words) { %w[edit task: write it] }

          before do
            stub(own).name { 'ox' }
            stub(Local::Resolver).path_of('ox') { path }
            stub(Files).exist?(path) { true }
            mock(Local::Key::KeyEdit).new(path, 'task', 'write it') { write }
            mock(write).call
          end

          it('drops the colon') { run }
        end

        context 'when the caller writes its own local with no name' do
          let(:words) { %w[edit role nest] }

          before do
            stub(own).name { 'ox' }
            stub(Local::Resolver).path_of('ox') { path }
            stub(Files).exist?(path) { true }
            mock(Local::Key::KeyEdit).new(path, 'role', 'nest') { write }
            mock(write).call
          end

          it('writes the line') { expect { run }.not_to output.to_stdout }
        end

        context 'when the caller cuts a key of its own local' do
          let(:words) { %w[edit role off] }

          before do
            stub(own).name { 'ox' }
            stub(Local::Resolver).path_of('ox') { path }
            stub(Files).exist?(path) { true }
            mock(Local::Key::KeyEdit).new(path, 'role', nil) { write }
            mock(write).call
          end

          it('cuts the line') { expect { run }.not_to output.to_stdout }
        end

        context 'when the caller names itself' do
          let(:words) { %w[@ ox edit role nest] }

          before do
            stub(Selection).new(words, registry) { selection }
            stub(selection).dude_names { ['ox'] }
            stub(own).name { 'ox' }
            stub(Local::Resolver).path_of('ox') { path }
            stub(Files).exist?(path) { true }
            mock(Local::Key::KeyEdit).new(path, 'role', 'nest') { write }
            mock(write).call
          end

          it('writes the line') { run }
        end

        context 'when a caller names another dude' do
          let(:words) { %w[@ fig edit role nest] }

          before do
            stub(Selection).new(words, registry) { selection }
            stub(selection).dude_names { ['fig'] }
            stub(own).name { 'ox' }
            stub(own).path { path }
            dont_allow(Local::Key::KeyEdit).new
          end

          it('refuses') { expect { run }.to raise_error(Refusal, own_only) }
        end

        context 'when a plain shell names another dude' do
          let(:words) { %w[@ fig edit role nest] }

          before do
            stub(Selection).new(words, registry) { selection }
            stub(selection).dude_names { ['fig'] }
            stub(own).name { nil }
            stub(Local::Resolver).path_of('fig') { fig }
            stub(Files).exist?(fig) { true }
            mock(Local::Key::KeyEdit).new(fig, 'role', 'nest') { write }
            mock(write).call
          end

          it('writes the line') { run }
        end

        context 'when the named dude has no local file' do
          let(:words) { %w[@ fig edit role nest] }

          before do
            stub(Selection).new(words, registry) { selection }
            stub(selection).dude_names { ['fig'] }
            stub(own).name { nil }
            stub(Local::Resolver).path_of('fig') { fig }
            stub(Files).exist?(fig) { false }
            dont_allow(Local::Key::KeyEdit).new
          end

          it('says missing') { expect { run }.to raise_error(Refusal, missing) }
        end

        context 'when the name has no path' do
          let(:words) { %w[@ fig edit role nest] }

          before do
            stub(Selection).new(words, registry) { selection }
            stub(selection).dude_names { ['fig'] }
            stub(own).name { nil }
            stub(Local::Resolver).path_of('fig') { nil }
            dont_allow(Files).exist?
            dont_allow(Local::Key::KeyEdit).new
          end

          it('says missing') { expect { run }.to raise_error(Refusal, missing) }
        end

        context 'when the named dude is unknown' do
          let(:words) { %w[@ ghost edit role nest] }

          before do
            stub(Selection).new(words, registry) { selection }
            stub(selection).dude_names { [] }
            dont_allow(Local::Key::KeyEdit).new
          end

          it('refuses ghost') do
            expect { run }.to raise_error(Refusal, unknown)
          end
        end

        context 'when a plain shell has no name' do
          let(:words) { %w[edit role nest] }

          before do
            stub(own).name { nil }
            dont_allow(Local::Key::KeyEdit).new
          end

          it 'needs a session' do
            expect { run }.to raise_error(Dudes::NoDude, session)
          end
        end
      end
    end
  end
end
