require_relative '../../../../spec_helper'
require 'dude/interface/commands/acts/message_command'
require_relative '../../../../../lib/dude/terminal'

module Dude
  module Interface
    module Commands
      module Acts
        describe MessageCommand do
          let(:sut) { described_class.new(words, registry) }
          let(:words) { %w[dom elm please push your work] }
          let(:text) { 'please push your work' }
          let(:registry) { Object.new }
          let(:targets) { Object.new }
          let(:agents) { Object.new }
          let(:fern) { Object.new }
          let(:reed) { Object.new }
          let(:live) { [{ 'name' => 'elm.fern' }, { 'name' => 'elm.reed' }] }
          let(:dudes) do
            [
              Dudes::Moves::MoveTarget.new('elm.fern', 'f1', 'elm'),
              Dudes::Moves::MoveTarget.new('elm.reed', 'r1', 'elm')
            ]
          end
          let(:fern_sent) { '“please push your work” → sent to elm.fern' }
          let(:reed_sent) { '“please push your work” → sent to elm.reed' }
          let(:fern_held) { '“please push your work” → held by elm.fern' }
          let(:fern_off) { 'elm.fern is off' }
          let(:reed_off) { 'elm.reed is off' }
          let(:fern_failed) { 'elm.fern: no answer' }
          let(:quit) {
            an_object_having_attributes(class: SystemExit, status: 1)
          }
          let(:zero_exit) { raise_error(quit) }
          let(:none_exit) { raise_error(quit) }
          let(:failed_exit) { raise_error(quit) }
          let(:refused_exit) { raise_error(quit) }
          let(:silent_exit) { raise_error(SystemExit) }
          let(:wide) { "that means more than one dude: name one\n" }
          let(:usage_exit) { raise_error(quit) }

          def run = expect { sut.call }

          def quiet
            sut.call
          rescue SystemExit => e
            e
          end

          before do
            stub(Target::Targets)
              .new(words, registry, leave_out: true) do
              targets
            end
            stub(targets).call { dudes }
            stub(Claude::Agents).new { agents }
            stub(agents).rows.with_no_args { live }
            stub(fern).call { :sent }
            stub(reed).call { :sent }
            stub(Dudes::Talk::Message).new('elm.fern', text) { fern }
            stub(Dudes::Talk::Message).new('elm.reed', text) { reed }
            stub(Dudes::Talk::Gate).check.with_any_args { nil }
          end

          describe '#call' do
            context 'when both dudes are live' do
              before do
                mock(Dudes::Talk::Message).new('elm.fern', text) {
                  fern
                }.ordered
                mock(Terminal).puts(fern_sent).ordered
                mock(Dudes::Talk::Message).new('elm.reed', text) {
                  reed
                }.ordered
                mock(Terminal).puts(reed_sent).ordered
              end

              it('sends the text to each dude in order') do
                expect(quiet).to be_nil
              end

              it('says each dude that got it') { expect(quiet).to be_nil }
            end

            context 'when a command is sent to a dude' do
              let(:words) { %w[dom finch run CronDelete with id a1b2c3] }
              let(:text) { 'run CronDelete with id a1b2c3' }
              let(:finch) { Dudes::Moves::MoveTarget.new('finch', 'f1', 'dom') }
              let(:dudes) { [finch] }
              let(:live) { [{ 'name' => 'finch' }] }

              before do
                stub(Terminal).puts
                mock(Dudes::Talk::Message).new('finch', text) { fern }
              end

              it('sends it with the default name') { expect(quiet).to be_nil }
            end

            context 'when a dude is not live' do
              let(:live) { [{ 'name' => 'elm.reed' }] }

              before do
                dont_allow(Dudes::Talk::Message).new('elm.fern', text)
                mock(Dudes::Talk::Message).new('elm.reed', text) { reed }
                mock(Terminal).puts(fern_off).ordered
                mock(Terminal).puts(reed_sent).ordered
              end

              it('says it is off, sends the rest') { expect(quiet).to be_nil }
            end

            context 'when a dude is held' do
              before do
                stub(fern).call { :held }
                mock(Terminal).puts(fern_held).ordered
                mock(Terminal).puts(reed_sent).ordered
              end

              it('says held by and exits 0') { expect(quiet).to be_nil }
            end

            context 'when a dude waits on a permission prompt' do
              let(:live) { [fern_prompt, { 'name' => 'elm.reed' }] }
              let(:fern_attach) do
                'elm.fern waits on a prompt, attach to answer'
              end
              let(:fern_prompt) do
                {
                  'name' => 'elm.fern', 'status' => 'waiting',
                  'waitingFor' => 'permission prompt'
                }
              end

              before do
                dont_allow(Dudes::Talk::Message).new('elm.fern', text)
                mock(Terminal).puts(fern_attach).ordered
                mock(Terminal).puts(reed_sent).ordered
                mock(Terminal).exit(1) { raise SystemExit.new(1) }
              end

              it('does not send to it, sends the rest') { run.to refused_exit }
            end

            context 'when a dude waits for input' do
              let(:live) { [fern_input, { 'name' => 'elm.reed' }] }
              let(:fern_input) do
                {
                  'name' => 'elm.fern', 'status' => 'waiting',
                  'waitingFor' => 'input needed'
                }
              end

              before do
                mock(Dudes::Talk::Message).new('elm.fern', text) {
                  fern
                }.ordered
                mock(Terminal).puts(fern_sent).ordered
                mock(Dudes::Talk::Message).new('elm.reed', text) {
                  reed
                }.ordered
                mock(Terminal).puts(reed_sent).ordered
              end

              it('sends the words to it') { expect(quiet).to be_nil }
            end

            context 'when the gate refuses a dude' do
              let(:reason) { 'only elm talks to fern' }

              before do
                stub(Dudes::Talk::Gate)
                  .check('elm.fern', text, registry) { reason }
                dont_allow(Dudes::Talk::Message).new('elm.fern', text)
                mock(Terminal).puts(reason).ordered
                mock(Terminal).puts(reed_sent).ordered
                mock(Terminal).exit(1) { raise SystemExit.new(1) }
              end

              it('says why, sends the rest and exits 1') { run.to refused_exit }
            end

            context 'when no dude is live' do
              let(:live) { [] }

              before do
                dont_allow(Dudes::Talk::Message).new
                mock(Terminal).puts(fern_off).ordered
                mock(Terminal).puts(reed_off).ordered
                mock(Terminal).exit(1) { raise SystemExit.new(1) }
              end

              it('says each is off and exits 1') { run.to none_exit }
            end

            context 'when the set is empty' do
              let(:words) { %w[dom elm hi] }
              let(:dudes) { [] }

              before do
                mock(Terminal).puts('0 dudes')
                mock(Terminal).exit(1) { raise SystemExit.new(1) }
              end

              it('prints 0 dudes and exits 1') { run.to zero_exit }
            end

            context 'when the words are a loops filter and nobody is found' do
              let(:words) { %w[loops how are you] }
              let(:dudes) { [] }

              before do
                mock(Terminal).puts('0 dudes')
                mock(Terminal).exit(1) { raise SystemExit.new(1) }
              end

              it('prints 0 dudes and exits 1') { run.to zero_exit }
            end

            context 'when the words are a nags filter and nobody is found' do
              let(:words) { %w[nags how are you] }
              let(:dudes) { [] }

              before do
                mock(Terminal).puts('0 dudes')
                mock(Terminal).exit(1) { raise SystemExit.new(1) }
              end

              it('prints 0 dudes and exits 1') { run.to zero_exit }
            end

            context 'when a dude does not get the message' do
              before do
                stub(fern).call { raise Claude::Failure::Failed, 'no answer' }
                mock(Dudes::Talk::Message).new('elm.fern', text) { fern }
                mock(Dudes::Talk::Message).new('elm.reed', text) { reed }
                mock(Terminal).puts(fern_failed).ordered
                mock(Terminal).puts(reed_sent).ordered
                mock(Terminal).exit(1) { raise SystemExit.new(1) }
              end

              it('prints the failure and the rest, exits 1') do
                run.to failed_exit
              end
            end

            context 'when the filter is a ls word with a minus color' do
              let(:words) { %w[ls -color hi] }
              let(:dudes) { [] }

              before do
                mock(Terminal).puts('0 dudes')
                mock(Terminal).exit(1) { raise SystemExit.new(1) }
              end

              it('is a message to the set') { run.to zero_exit }
            end

            context 'when a ls word is taken out of the set' do
              let(:words) { %w[ls -ls hi] }
              let(:dudes) { [] }

              before do
                mock(Terminal).puts('0 dudes')
                mock(Terminal).exit(1) { raise SystemExit.new(1) }
              end

              it('is a message to the empty set') { run.to zero_exit }
            end

            context 'when the dude is unknown' do
              let(:words) { %w[@ gecko hi] }

              before do
                dont_allow(Dudes::Talk::Message).new
                dont_allow(Terminal).puts
                stub(targets).call { raise Refusal, 'no dude named gecko' }
              end

              it('prints nothing and sends nothing') { run.to silent_exit }

              it('names the unknown dude on stderr and exits 1') do
                must_refuse("no dude named gecko\n") { sut.call }
              end
            end

            context 'when every filter is ls' do
              let(:words) { %w[ls ls hi there] }

              before { dont_allow(Dudes::Talk::Message).new }

              it('refuses too wide, sends nothing') do
                must_refuse(wide) { sut.call }
              end
            end

            context 'when there is no filter' do
              let(:words) { %w[hi there] }

              before do
                dont_allow(Dudes::Talk::Message).new
                mock(Terminal).warn(Usage::TEXT)
                mock(Terminal).exit(1) { raise SystemExit.new(1) }
              end

              it('prints the usage and exits 1') { run.to usage_exit }
            end
          end
        end
      end
    end
  end
end
