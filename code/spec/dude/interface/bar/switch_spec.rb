require_relative '../../../spec_helper'
require 'dude/interface/bar'

module Dude
  module Interface
    describe Bar::Switch do
      let(:command) { '/opt/tools/dude bar' }
      let(:state) { Object.new }
      let(:file) { Object.new }
      let(:record) { Object.new }
      let(:sut) do
        described_class.new(state, command: command, file: file, record: record)
      end
      let(:ours) do
        { 'type' => 'command', 'command' => command, 'padding' => 0 }
      end
      let(:old) { ours.merge('command' => '/old/dude status_line') }
      let(:other) { ours.merge('command' => '/usr/bin/tool status_line') }
      let(:bare) { { 'theme' => 'dark', 'env' => { 'A' => '1' } } }
      let(:settings) { bare }

      before do
        stub(file).read { settings }
        stub(file).hold { |&block| block.call }
        dont_allow(state).set
        dont_allow(state).sort
        dont_allow(Bar::State).new
      end

      def halt
        yield
      rescue SystemExit => e
        e.message
      end

      describe '#on' do
        let(:turn) { halt { sut.on } }

        context 'with no status line' do
          before do
            mock(file).write(bare.merge('statusLine' => ours))
            mock(record).put('statusLine', ours)
            mock(Terminal).puts('bar is on')
          end

          it('adds it') { turn }
        end

        context 'with our status line at another path' do
          let(:settings) { { 'statusLine' => old, 'theme' => 'dark' } }

          before do
            mock(file).write({ 'statusLine' => ours, 'theme' => 'dark' })
            mock(record).put('statusLine', ours)
            mock(Terminal).puts('bar is on')
          end

          it('aims it') { turn }
        end

        context 'with our status line at this path' do
          let(:settings) { { 'statusLine' => ours } }

          before do
            dont_allow(file).write
            dont_allow(record).put
            mock(Terminal).puts('bar is on already')
          end

          it('writes nothing') { turn }
        end
      end

      describe '#off' do
        let(:turn) { halt { sut.off } }

        context 'with a bar to forget' do
          before do
            mock(state).forget
            mock(record).put('statusLine', nil)
          end

          context 'with our status line' do
            let(:settings) do
              { 'theme' => 'dark', 'statusLine' => ours, 'a' => 1 }
            end

            before do
              mock(file).write({ 'theme' => 'dark', 'a' => 1 })
              mock(Terminal).puts('bar is off')
            end

            it('takes it out') { turn }
          end

          context 'with our status line at another path' do
            let(:settings) { { 'statusLine' => old } }

            before do
              mock(file).write({})
              mock(Terminal).puts('bar is off')
            end

            it('takes it out') { turn }
          end

          context 'with no status line' do
            before do
              dont_allow(file).write
              mock(Terminal).puts('bar is off already')
            end

            it('writes nothing') { turn }
          end
        end
      end

      context 'with settings that it must not change' do
        before do
          dont_allow(file).write
          dont_allow(state).forget
          dont_allow(record).put
        end

        context 'with another status line' do
          let(:settings) { { 'statusLine' => other } }
          let(:refusal) { 'another status line is there' }
          let(:on_refusal) do
            'another status line is in ~/.claude/settings.json, ' \
              'take it out and type: dude bar on'
          end

          it('does not go on') { expect_abort(on_refusal) { sut.on } }
          it('does not go off') { expect_abort(refusal) { sut.off } }
          it('is off') { expect(sut.word).to eq 'off' }
        end

        context 'with settings that are not valid' do
          let(:settings) { nil }
          let(:refusal) do
            '~/.claude/settings.json is not valid JSON, ' \
              'repair it and type the command again'
          end

          it('does not go on') { expect_abort(refusal) { sut.on } }
          it('does not go off') { expect_abort(refusal) { sut.off } }
          it('has no word') { expect_abort(refusal) { sut.word } }
        end
      end

      describe 'the hold' do
        context 'when the hold does not yield' do
          before do
            stub(file).hold
            dont_allow(file).read
            dont_allow(file).write
          end

          it('holds the file for on') { sut.on }
          it('holds the file for off') { sut.off }
        end
      end

      describe '#on?' do
        context 'with our status line' do
          let(:settings) { { 'statusLine' => ours } }

          it('is true') { expect(sut.on?).to be true }
        end

        context 'with no status line' do
          it('is false') { expect(sut.on?).to be false }
        end
      end

      describe '#word' do
        context 'with our status line' do
          let(:settings) { { 'statusLine' => old } }

          it('is on') { expect(sut.word).to eq 'on' }
        end

        context 'with no status line' do
          it('is off') { expect(sut.word).to eq 'off' }
        end
      end

      context 'with the default file' do
        let(:sut) do
          described_class.new(state, command: command, record: record)
        end

        before do
          mock(Env).claude { '/made/up/.claude' }
          mock(Claude::Settings::SettingsFile)
            .new('/made/up/.claude/settings.json') do
            file
          end
        end

        it('reads the settings of home') { expect(sut.word).to eq 'off' }
      end

      context 'with the default command' do
        let(:sut) { described_class.new(state, file: file, record: record) }
        let(:settings) { { 'statusLine' => ours } }

        before do
          mock(Env).bin { '/opt/tools/dude' }
          dont_allow(file).write
          mock(Terminal).puts('bar is on already')
        end

        it('is on already') { halt { sut.on } }
      end

      context 'with no command' do
        let(:sut) { described_class.new(state, file: file, record: record) }
        let(:line) { ours.merge('command' => '/opt/tools/dude bar') }

        before do
          mock(Env).bin { '/opt/tools/dude' }
          mock(file).write(bare.merge('statusLine' => line))
          mock(record).put('statusLine', line)
          mock(Terminal).puts('bar is on')
        end

        it('writes the bin with bar as the command') { halt { sut.on } }
      end

      context 'with the default record' do
        let(:sut) { described_class.new(state, command: command, file: file) }
        let(:turn) { halt { sut.on } }

        before do
          mock(Claude::Settings::SettingsRecord).new { record }
          mock(file).write(bare.merge('statusLine' => ours))
          mock(record).put('statusLine', ours)
          mock(Terminal).puts('bar is on')
        end

        it('adds it') { turn }
      end
    end
  end
end
