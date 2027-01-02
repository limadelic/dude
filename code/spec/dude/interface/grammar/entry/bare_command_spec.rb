require_relative '../../../../spec_helper'
require 'dude/interface/grammar/entry/bare_command'
require 'dude/interface/cli'

module Dude
  module Interface
    module Grammar
      module Entry
        describe BareCommand do
          let(:global) { Object.new }
          let(:unset) do
            described_class.new(
              sentence(%w[global shortcuts], ['@ dew'], 'message')
            )
          end
          let(:alone) do
            described_class.new(sentence(%w[global], ['@ dew'], 'message'))
          end

          def sentence(words, filters, command)
            double = Object.new
            stub(double).command { command }
            stub(double).filters { filters }
            stub(double).words { words }
            double
          end

          def bare(text, filters = ['@ dew'], command = Commands::MESSAGE)
            described_class.new(
              sentence(text.split, filters, command), global:
            )
          end

          def refused(text, filters = ['@ dew'], command = Commands::MESSAGE)
            bare(text, filters, command).refused?
          end

          def unknown(text) = bare(text).unknown_word?

          def word_alone(text) = bare(text, []).global_word?

          [
            ['refuses a section name', 'shortcuts', true],
            ['refuses a section word as typed', 'SHORT', true],
            ['sends a word that finds no section', 'warming', false]
          ].each do |name, word, found|
            context "when global is followed by #{word}" do
              before { mock(global).section?([word]) { found } }

              it(name) { expect(refused("global #{word}")).to be found }
            end
          end

          context 'when global is followed by more than one word' do
            before { dont_allow(global).section? }

            it('sends the words') do
              expect(refused('global plan mode')).to be false
            end
          end

          context 'when no global is given' do
            before do
              mock(Commands::Notes::Global).new { global }
              mock(global).section?(%w[shortcuts]) { true }
            end

            it('refuses with the default global') do
              expect(unset.refused?).to be true
            end
          end

          context 'when a word alone is a section of the global' do
            before { mock(global).section?(%w[git], whole: true) { true } }

            it('is a global word') { expect(word_alone('git')).to be true }
          end

          context 'when a word alone is a part of a section' do
            before { mock(global).section?(%w[rule], whole: true) { false } }

            it('is no section') { expect(word_alone('rule')).to be false }
          end

          context 'when a section word has a filter' do
            before { dont_allow(global).section? }

            it('sends it') { expect(bare('git').global_word?).to be false }
          end

          context 'when a word alone is a command' do
            before { dont_allow(global).section? }

            it('is not a section') { expect(word_alone('tcr')).to be false }
          end

          context 'when a section word has more words after it' do
            before { dont_allow(global).section? }

            it('needs no tail') { expect(word_alone('git now')).to be false }
          end

          context 'when no word comes' do
            before { dont_allow(global).section? }

            it('is not a section') { expect(word_alone('')).to be false }
          end

          context 'when a command other than a message takes the word' do
            before { dont_allow(global).section? }

            it('is no section') do
              expect(bare('git', [], 'new').global_word?).to be false
            end
          end

          context 'when a section word is run' do
            before { mock(global).run(%w[git]) }

            it('runs the word in the global') { bare('git', []).run_global }
          end
          context 'when no global is given and global comes alone' do
            it('refuses global alone') { expect(alone.refused?).to be true }
          end

          context 'when a command word stands alone after a name' do
            %w[tcr transcript hooks recap status_line].each do |word|
              it("refuses #{word}") { expect(refused(word)).to be true }
            end

            it('sends dom, a filter word') do
              expect(refused('dom')).to be false
            end
          end

          context 'when a command word takes exactly the words after it' do
            [
              'local rules', 'hooks on', 'hooks off', 'cat riley',
              'transcript scan', 'transcript scan now'
            ].each do |text|
              it("refuses #{text}") { expect(refused(text)).to be true }
            end

            it('scan is not unknown') do
              expect(unknown('transcript scan')).to be false
            end
          end

          context 'when local, cat or hooks takes its word' do
            ['local rules', 'cat riley', 'hooks on'].each do |text|
              it("is not unknown: #{text}") do
                expect(unknown(text)).to be false
              end
            end
          end

          context 'when pomo takes a minute setting' do
            it('is not unknown') { expect(unknown('pomo work')).to be false }
          end

          context 'when the sentence is a command other than a message' do
            it('sends a list') do
              expect(refused('tcr', ['@ dew'], 'list')).to be false
            end
          end

          context 'when a gone word comes' do
            ['dudes', 'dudes list', 'silos'].each do |text|
              it("is gone: #{text}") { expect(bare(text, []).gone?).to be true }
            end

            it('is not gone: tcr') { expect(bare('tcr', []).gone?).to be false }
          end

          context 'when no filter comes' do
            it('sends tcr dew') { expect(refused('tcr dew', [])).to be false }
          end

          context 'when a command word is followed by free text' do
            ['abide by the rules', 'recap the day', 'hello'].each do |text|
              it("sends #{text}") { expect(refused(text)).to be false }
            end

            it('recap is not unknown') do
              expect(unknown('recap the day')).to be false
            end
          end

          context 'when a set is followed by a command word alone' do
            it('refuses after a set') do
              expect(refused('recap', ['loops'])).to be true
            end
          end

          context(
            'when a command word is followed by one word it does not know'
          ) do
            [
              'eli rules', 'eli nonsense', 'todo x', 'bar nope',
              'hooks please', 'cat please', 'tcr this', 'version now'
            ].each do |text|
              it("refuses #{text}") { expect(refused(text)).to be true }

              it("is unknown: #{text}") { expect(unknown(text)).to be true }
            end
          end

          context 'when a known word follows bar' do
            it('bar brain is not unknown') do
              expect(unknown('bar brain')).to be false
            end
          end

          context 'when a command word has no help line' do
            %w[list message].each do |word|
              it("sends #{word}") do
                expect(refused("#{word} tasks")).to be false
              end
            end
          end

          context 'when message is followed by words' do
            it('sends them') { expect(refused('message hello')).to be false }
          end

          context 'when a command word is followed by more than one word' do
            [
              ['please stop now', ['@ dew', 'loops']],
              ['donny of', ['@ dew']],
              ['bar brain nope', ['@ dew']]
            ].each do |text, filters|
              it("sends #{text}") { expect(refused(text, filters)).to be false }
            end
          end
        end
      end
    end
  end
end
