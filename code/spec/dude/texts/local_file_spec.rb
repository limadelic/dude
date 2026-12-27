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
  let(:no_local) { 'no local at ~/lanes/walter/CLAUDE.local.md' }
  let(:cannot_read) { 'cannot read ~/lanes/walter/CLAUDE.local.md' }
  let(:no_elsewhere) { 'no local at /elsewhere/walter/CLAUDE.local.md' }
  let(:none) { 'failed: no session' }

  before do
    stub(Dude::Helpers).registry { :registry }
    stub(Dude::Helpers::CallerLocal).new(:registry) { own }
    stub(Dir).home { '/fixture/home' }
  end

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

      it('does the recap for hook JSON') { sut.run([]) }
    end

    context 'with large hook JSON on input and no words' do
      before do
        stub(input).read { big_hook }
        dont_allow(Dude::Texts::Document).new
        mock(Dude::Helpers::Notes::RecapCommand).recap(big_hook)
      end

      it('does the recap for large hook JSON') { sut.run([]) }
    end

    context 'with hook JSON that has only cwd' do
      before do
        stub(input).read { cwd_hook }
        dont_allow(Dude::Texts::Document).new
        mock(Dude::Helpers::Notes::RecapCommand).recap(cwd_hook)
      end

      it('does the recap for hook JSON with only cwd') { sut.run([]) }
    end

    context 'with hook JSON that has only hook_event_name' do
      before do
        stub(input).read { event_hook }
        dont_allow(Dude::Texts::Document).new
        mock(Dude::Helpers::Notes::RecapCommand).recap(event_hook)
      end

      it('does the recap for hook JSON with only the event') { sut.run([]) }
    end

    context 'with text on input that is not hook JSON' do
      before do
        stub(input).read { 'not json' }
        dont_allow(Dude::Helpers::Notes::RecapCommand).recap
        mock(Dude::Texts::Document).new(file, anything, anything) { document }
        mock(document).run([])
      end

      it('prints the local when input is not hook JSON') { sut.run([]) }
    end

    context 'with no text on input' do
      before do
        stub(input).read { '' }
        dont_allow(Dude::Helpers::Notes::RecapCommand).recap
        mock(Dude::Texts::Document).new(file, anything, anything) { document }
        mock(document).run([])
      end

      it('prints the local when input gives nothing') { sut.run([]) }
    end

    context 'with words' do
      before do
        dont_allow(input).read
        mock(Dude::Texts::Document).new(file, anything, anything) { document }
        mock(document).run(['riley'])
      end

      it('prints the session local with no input read') { sut.run(['riley']) }
    end
  end

  context 'with no session name' do
    before do
      stub(own).name { nil }
      stub(input).read { '' }
      dont_allow(Dude::Grammar::SectionName).default
      dont_allow(Dude::Local::Resolver).path_of
    end

    it('exits') { expect { sut.run([]) }.to raise_error(SystemExit, none) }
  end

  context 'with a local under the home that does not exist' do
    let(:file) { home_file }

    before do
      stub(own).name { nil }
      stub(Dude::Grammar::SectionName).default { 'dude' }
      stub(Dude::Local::Resolver).path_of('dude') { file }
      dont_allow(input).read
      mock(Dude::Texts::Document).new(file, no_local, anything) { document }
      mock(document).run(['riley'])
    end

    it('names the missing local with the home as ~') { sut.run(['riley']) }
  end

  context 'with a local under the home that cannot be read' do
    let(:file) { home_file }

    before do
      stub(own).name { nil }
      stub(Dude::Grammar::SectionName).default { 'dude' }
      stub(Dude::Local::Resolver).path_of('dude') { file }
      dont_allow(input).read
      mock(Dude::Texts::Document).new(file, anything, cannot_read) { document }
      mock(document).run(['riley'])
    end

    it('names the unreadable local with the home as ~') { sut.run(['riley']) }
  end

  context 'with a local outside the home that does not exist' do
    let(:file) { '/elsewhere/walter/CLAUDE.local.md' }

    before do
      stub(own).name { nil }
      stub(Dude::Grammar::SectionName).default { 'dude' }
      stub(Dude::Local::Resolver).path_of('dude') { file }
      dont_allow(input).read
      mock(Dude::Texts::Document).new(file, no_elsewhere, anything) { document }
      mock(document).run(['riley'])
    end

    it('names the missing local with its whole path') { sut.run(['riley']) }
  end
end
