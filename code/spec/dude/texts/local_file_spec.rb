require_relative '../../spec_helper'
require 'dude/texts/local_file'

describe Dude::Texts::LocalFile do
  include RR::DSL

  let(:input) { Object.new }
  let(:sut) { described_class.new(input) }
  let(:own) { Object.new }
  let!(:document) { Object.new }
  let(:file) { '/fixture/dude/CLAUDE.local.md' }
  let(:home_file) { '/fixture/home/lanes/walter/CLAUDE.local.md' }
  let(:hook) { '{"hook_event_name":"SessionStart","cwd":"/tmp"}' }
  let(:cwd_hook) { '{"cwd":"/tmp"}' }
  let(:event_hook) { '{"hook_event_name":"SessionStart"}' }
  let(:big_hook) { hook.chop + ',"pad":"' + ('x' * 200_000) + '"}' }
  let(:no_local) { 'failed: no local at ~/lanes/walter/CLAUDE.local.md' }
  let(:cannot_read) { 'failed: cannot read ~/lanes/walter/CLAUDE.local.md' }
  let(:no_file) { 'failed: no local at /fixture/dude/CLAUDE.local.md' }
  let(:cannot_file) { 'failed: cannot read /fixture/dude/CLAUDE.local.md' }
  let(:no_elsewhere) { 'failed: no local at /elsewhere/walter/CLAUDE.local.md' }
  let(:unread) { 'failed: cannot read /elsewhere/walter/CLAUDE.local.md' }
  let(:none) { "failed: run this in a dude's session, with ! in front" }
  let(:unnamed) { 'failed: No local for dude: ask dude to add your row.' }

  before do
    stub(Dude::Helpers).registry { :registry }
    stub(Dude::Helpers::CallerLocal).new(:registry) { own }
    stub(Dir).home { '/fixture/home' }
  end

  def run_with(words) = expect { sut.run(words) }

  def runs(words, from = sut) = from.run(words)

  def exits(words, msg) = run_with(words).to raise_error(SystemExit, msg)

  let(:bar) { described_class.new }

  context 'with a session local' do
    before do
      stub(own).name { 'dude' }
      stub(own).path { file }
      dont_allow(Dude::Grammar::SectionName).default
      dont_allow(Dude::Local::Resolver).path_of
    end

    context 'with hook JSON on input and no words' do
      before do
        stub(input).read { hook }
        dont_allow(Dude::Texts::Document).new
        mock(Dude::Helpers::Notes::RecapCommand).recap(hook)
      end

      it('does the recap for hook JSON') { runs([]) }
    end

    context 'with large hook JSON on input and no words' do
      before do
        stub(input).read { big_hook }
        dont_allow(Dude::Texts::Document).new
        mock(Dude::Helpers::Notes::RecapCommand).recap(big_hook)
      end

      it('does the recap for large hook JSON') { runs([]) }
    end

    context 'with hook JSON that has only cwd' do
      before do
        stub(input).read { cwd_hook }
        dont_allow(Dude::Texts::Document).new
        mock(Dude::Helpers::Notes::RecapCommand).recap(cwd_hook)
      end

      it('does the recap for hook JSON with only cwd') { runs([]) }
    end

    context 'with hook JSON that has only hook_event_name' do
      before do
        stub(input).read { event_hook }
        dont_allow(Dude::Texts::Document).new
        mock(Dude::Helpers::Notes::RecapCommand).recap(event_hook)
      end

      it('does the recap for hook JSON with only the event') { runs([]) }
    end

    context 'with text on input that is not hook JSON' do
      before do
        stub(input).read { 'not json' }
        dont_allow(Dude::Helpers::Notes::RecapCommand).recap
        mock(Dude::Texts::Document).new(file, no_file, cannot_file) { document }
        mock(document).run([])
      end

      it('prints the local when input is not hook JSON') { runs([]) }
    end

    context 'with a JSON number on input and no words' do
      before do
        stub(input).read { '42' }
        dont_allow(Dude::Helpers::Notes::RecapCommand).recap
        mock(Dude::Texts::Document).new(file, no_file, cannot_file) { document }
        mock(document).run([])
      end

      it('prints the local when input is a number') { runs([]) }
    end

    context 'with a JSON list on input and no words' do
      before do
        stub(input).read { '[1]' }
        dont_allow(Dude::Helpers::Notes::RecapCommand).recap
        mock(Dude::Texts::Document).new(file, no_file, cannot_file) { document }
        mock(document).run([])
      end

      it('prints the local when input is a list') { runs([]) }
    end

    context 'with no text on input' do
      before do
        stub(input).read { '' }
        dont_allow(Dude::Helpers::Notes::RecapCommand).recap
        mock(Dude::Texts::Document).new(file, no_file, cannot_file) { document }
        mock(document).run([])
      end

      it('prints the local when input gives nothing') { runs([]) }
    end

    context 'with words' do
      before do
        dont_allow(input).read
        mock(Dude::Texts::Document).new(file, no_file, cannot_file) { document }
        mock(document).run(['riley'])
      end

      it('prints the session local with no input read') { runs(%w[riley]) }
    end

    context 'with no input given' do
      before do
        mock(Dude::Bar::Input).new { input }
        mock(input).read { '' }
        mock(Dude::Texts::Document).new(file, no_file, cannot_file) { document }
        mock(document).run([])
      end

      it('reads the bar input by default') { runs([], bar) }
    end
  end

  context 'with no session name' do
    before do
      stub(own).name { nil }
      stub(input).read { '' }
      dont_allow(Dude::Grammar::SectionName).default
      dont_allow(Dude::Local::Resolver).path_of
    end

    it('exits') { exits([], none) }
  end

  context 'with a name that has no local' do
    before do
      stub(own).name { nil }
      stub(Dude::Grammar::SectionName).default { 'dude' }
      stub(Dude::Local::Resolver).path_of('dude') { nil }
      dont_allow(input).read
    end

    it('exits with the row message') { exits(%w[riley], unnamed) }
  end

  context 'with a local under the home that does not exist' do
    let(:file) { home_file }

    before do
      stub(own).name { nil }
      stub(Dude::Grammar::SectionName).default { 'dude' }
      stub(Dude::Local::Resolver).path_of('dude') { file }
      dont_allow(input).read
      mock(Dude::Texts::Document).new(file, no_local, cannot_read) { document }
      mock(document).run(['riley'])
    end

    it('names the missing local with the home as ~') { runs(%w[riley]) }
  end

  context 'with a local under the home that cannot be read' do
    let(:file) { home_file }

    before do
      stub(own).name { nil }
      stub(Dude::Grammar::SectionName).default { 'dude' }
      stub(Dude::Local::Resolver).path_of('dude') { file }
      dont_allow(input).read
      mock(Dude::Texts::Document).new(file, no_local, cannot_read) { document }
      mock(document).run(['riley'])
    end

    it('names the unreadable local with the home as ~') { runs(%w[riley]) }
  end

  context 'with a local outside the home that does not exist' do
    let(:file) { '/elsewhere/walter/CLAUDE.local.md' }

    before do
      stub(own).name { nil }
      stub(Dude::Grammar::SectionName).default { 'dude' }
      stub(Dude::Local::Resolver).path_of('dude') { file }
      dont_allow(input).read
      mock(Dude::Texts::Document).new(file, no_elsewhere, unread) { document }
      mock(document).run(['riley'])
    end

    it('names the missing local with its whole path') { runs(%w[riley]) }
  end
end
