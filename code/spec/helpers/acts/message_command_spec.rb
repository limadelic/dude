require_relative '../../spec_helper'
require_relative '../../../lib/dude/helpers/acts/message_command'

describe Dude::Helpers::Acts::MessageCommand do
  include RR::DSL

  let(:sut) { described_class.new(words, registry) }
  let(:words) { %w[dom elm please push your work] }
  let(:text) { 'please push your work' }
  let(:registry) { Object.new }
  let(:targets) { Object.new }
  let(:agents) { Object.new }
  let(:fern) { Object.new }
  let(:reed) { Object.new }
  let(:gate) { Dude::Dudes::Talk::Gate }
  let(:live) { [{ 'name' => 'elm.fern' }, { 'name' => 'elm.reed' }] }
  let(:dudes) do
    [
      Dude::Helpers::Target::MoveTarget.new('elm.fern', 'f1', 'elm'),
      Dude::Helpers::Target::MoveTarget.new('elm.reed', 'r1', 'elm')
    ]
  end
  let(:fern_sent) { "“please push your work” → sent to elm.fern\n" }
  let(:reed_sent) { "“please push your work” → sent to elm.reed\n" }
  let(:fern_held) { "“please push your work” → held by elm.fern\n" }
  let(:fern_off) { "elm.fern is off\n" }
  let(:fern_failed) { "failed: elm.fern: no answer\n" }
  let(:both_sent) { "#{fern_sent}#{reed_sent}" }
  let(:off_sent) { "#{fern_off}#{reed_sent}" }
  let(:held_sent) { "#{fern_held}#{reed_sent}" }
  let(:failed_sent) { "#{fern_failed}#{reed_sent}" }
  let(:none_off) { "elm.fern is off\nelm.reed is off\n" }
  let(:zero) { "0 dudes\n" }
  let(:zero_exit) { raise_error(quit).and output(zero).to_stdout }
  let(:quit) { an_object_having_attributes(class: SystemExit, status: 1) }
  let(:none_exit) { raise_error(quit).and output(none_off).to_stdout }
  let(:failed_exit) { raise_error(quit).and output(failed_sent).to_stdout }
  let(:silent_exit) { raise_error(SystemExit).and output('').to_stdout }
  let(:wide) { "failed: that means more than one dude: name one\n" }
  let(:usage) { "Usage: dude FILTERS [COMMAND]\n" }
  let(:usage_exit) { raise_error(quit).and output(usage).to_stderr }

  def run = expect { sut.call }

  def quiet
    sut.call
  rescue SystemExit => e
    e
  end

  def says(text)
    expect { expect(quiet).to be_nil }.to output(text).to_stdout
  end

  before do
    stub(Dude::Helpers::Target::Targets).new(words, registry) { targets }
    stub(targets).call { dudes }
    stub(Dude::Loops::Agents).new { agents }
    stub(agents).rows.with_no_args { live }
    stub(fern).call { :sent }
    stub(reed).call { :sent }
    stub(Dude::Dudes::Talk::Message).new('elm.fern', text) { fern }
    stub(Dude::Dudes::Talk::Message).new('elm.reed', text) { reed }
    stub(gate).check.with_any_args { nil }
  end

  describe '#call' do
    context 'when both dudes are live' do
      before do
        mock(Dude::Dudes::Talk::Message).new('elm.fern', text) { fern }.ordered
        mock(Dude::Dudes::Talk::Message).new('elm.reed', text) { reed }.ordered
      end

      it('sends the text to each dude in order') { expect(quiet).to be_nil }

      it('says each dude that got it') { says(both_sent) }
    end

    context 'when a dude is not live' do
      let(:live) { [{ 'name' => 'elm.reed' }] }

      before do
        dont_allow(Dude::Dudes::Talk::Message).new('elm.fern', text)
        mock(Dude::Dudes::Talk::Message).new('elm.reed', text) { reed }
      end

      it('says it is off, sends the rest') { says(off_sent) }
    end

    context 'when a dude is held' do
      before { stub(fern).call { :held } }

      it('says held by and exits 0') { says(held_sent) }
    end

    context 'when the gate refuses a dude' do
      let(:reason) { 'only elm talks to fern' }
      let(:refused) { "failed: #{reason}\n" }
      let(:refused_exit) do
        raise_error(quit).and output("#{refused}#{reed_sent}").to_stdout
      end

      before do
        stub(gate).check('elm.fern', text, registry) { reason }
        dont_allow(Dude::Dudes::Talk::Message).new('elm.fern', text)
      end

      it('says why, sends the rest and exits 1') { run.to refused_exit }
    end

    context 'when no dude is live' do
      let(:live) { [] }

      before { dont_allow(Dude::Dudes::Talk::Message).new }

      it('says each is off and exits 1') { run.to none_exit }
    end

    context 'when the set is empty' do
      let(:words) { %w[dom elm hi] }
      let(:dudes) { [] }

      it('prints 0 dudes and exits 1') { run.to zero_exit }
    end

    context 'when the words are a loops filter and nobody is found' do
      let(:words) { %w[loops how are you] }
      let(:dudes) { [] }

      it('prints 0 dudes and exits 1') { run.to zero_exit }
    end

    context 'when the words are a nags filter and nobody is found' do
      let(:words) { %w[nags how are you] }
      let(:dudes) { [] }

      it('prints 0 dudes and exits 1') { run.to zero_exit }
    end

    context 'when a dude does not get the message' do
      before do
        stub(fern).call { raise Dude::Dudes::Claude::Failed, 'no answer' }
        mock(Dude::Dudes::Talk::Message).new('elm.fern', text) { fern }
        mock(Dude::Dudes::Talk::Message).new('elm.reed', text) { reed }
      end

      it('prints the failure and the rest, exits 1') { run.to failed_exit }
    end

    context 'when the filter is a ls word with a minus color' do
      let(:words) { %w[ls -color hi] }
      let(:dudes) { [] }

      it('is a message to the set') { run.to zero_exit }
    end

    context 'when a ls word is taken out of the set' do
      let(:words) { %w[ls -ls hi] }
      let(:dudes) { [] }

      it('is a message to the empty set') { run.to zero_exit }
    end

    context 'when the dude is unknown' do
      let(:words) { %w[@ gecko hi] }

      before do
        dont_allow(Dude::Dudes::Talk::Message).new
        stub(targets).call { raise Dude::Refusal, 'no dude named gecko' }
      end

      it('prints nothing and sends nothing') { run.to silent_exit }

      it('names the unknown dude on stderr and exits 1') do
        must_refuse("failed: no dude named gecko\n") { sut.call }
      end
    end

    context 'when every filter is ls' do
      let(:words) { %w[ls ls hi there] }

      before { dont_allow(Dude::Dudes::Talk::Message).new }

      it('refuses too wide, sends nothing') { must_refuse(wide) { sut.call } }
    end

    context 'when there is no filter' do
      let(:words) { %w[hi there] }

      before { dont_allow(Dude::Dudes::Talk::Message).new }

      it('prints the usage and exits 1') { run.to usage_exit }
    end
  end
end
