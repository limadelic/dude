require_relative '../../spec_helper'
require 'dude/texts/local_file'
require 'dude/grammar/section_name'
require 'stringio'

describe Dude::Texts::LocalFile do
  include RR::DSL

  let(:sut) { described_class.new(input) }
  let(:input) { Object.new }
  let(:own) { Object.new }
  let(:document) { Object.new }
  let(:recap) { Dude::Helpers::Notes::RecapCommand }
  let(:typed) { '' }
  let(:hook) { '{"hook_event_name":"Stop"}' }
  let(:caller_name) { nil }
  let(:caller_path) { nil }
  let(:section) { 'dude' }
  let(:file) { '/fixture/dude/CLAUDE.local.md' }
  let(:missing) { 'failed: no local at ~/dude/CLAUDE.local.md' }
  let(:unreadable) { 'failed: cannot read ~/dude/CLAUDE.local.md' }
  let(:failed) { "failed: run this in a dude's session, with ! in front" }

  before do
    $stderr = StringIO.new
    stub(input).read { typed }
    stub(Dude::Helpers).registry { :registry }
    stub(Dude::Helpers::CallerLocal).new(:registry) { own }
    stub(own).name { caller_name }
    stub(own).path { caller_path }
    stub(Dude::Grammar::SectionName).default { section }
    stub(Dude::Homes).tilde(anything) { |path| path.sub('/fixture', '~') }
  end

  after { $stderr = STDERR }

  context 'with a session name' do
    let(:caller_name) { 'sprig' }
    let(:caller_path) { file }
    let(:file) { '/fixture/sprig/CLAUDE.local.md' }
    let(:missing) { 'failed: no local at ~/sprig/CLAUDE.local.md' }
    let(:unreadable) { 'failed: cannot read ~/sprig/CLAUDE.local.md' }

    before do
      dont_allow(Dude::Local::Resolver).path_of
      mock(Dude::Texts::Document).new(file, missing, unreadable) { document }
      stub(document).run(%w[todo]) { 'todo' }
    end

    it 'gives the todo to the document of the caller' do
      expect(sut.run(%w[todo])).to eq('todo')
    end

    context 'with a hook on the input' do
      let(:typed) { hook }

      before { dont_allow(recap).recap }

      it 'takes the words over the input' do
        expect(sut.run(%w[todo])).to eq('todo')
      end
    end
  end

  context 'with a session name and no local path' do
    let(:caller_name) { 'sprig' }
    let(:caller_path) { nil }
    let(:msg) { 'failed: No local for sprig: ask dude to add your row.' }
    let(:run) { sut.run(%w[todo]) }

    it('aborts at the block') { expect { run }.to raise_error(SystemExit, msg) }
  end

  context 'in a plain shell' do
    before do
      stub(Dude::Local::Resolver).path_of('dude') { file }
      mock(Dude::Texts::Document).new(file, missing, unreadable) { document }
      stub(document).run(%w[todo]) { 'todo' }
    end

    it 'gives the todo to the document of dude' do
      expect(sut.run(%w[todo])).to eq('todo')
    end
  end

  context 'in a plain shell of the moss section' do
    let(:section) { 'moss' }
    let(:file) { '/fixture/moss/CLAUDE.local.md' }
    let(:missing) { 'failed: no local at ~/moss/CLAUDE.local.md' }
    let(:unreadable) { 'failed: cannot read ~/moss/CLAUDE.local.md' }

    before do
      stub(Dude::Local::Resolver).path_of('moss') { file }
      mock(Dude::Texts::Document).new(file, missing, unreadable) { document }
      stub(document).run(%w[todo]) { 'todo' }
    end

    it 'gives the todo to the document of the section' do
      expect(sut.run(%w[todo])).to eq('todo')
    end
  end

  context 'in a plain shell with no local for dude' do
    let(:message) { 'failed: No local for dude: ask dude to add your row.' }

    before do
      stub(Dude::Local::Resolver).path_of('dude') { nil }
      dont_allow(Dude::Texts::Document).new
    end

    it 'aborts with no local for dude' do
      expect { sut.run(%w[todo]) }.to raise_error(SystemExit, message)
    end
  end

  context 'with no session and no default' do
    let(:section) { nil }

    before { dont_allow(Dude::Local::Resolver).path_of }

    it 'aborts with the session refusal' do
      expect { sut.run(%w[todo]) }.to raise_error(SystemExit, failed)
    end
  end

  describe '#run with no words' do
    before { dont_allow(Dude::Local::Resolver).path_of }

    it 'aborts with the session refusal in a plain shell' do
      expect { sut.run([]) }.to raise_error(SystemExit, failed)
    end

    context 'with a hook event name on the input' do
      let(:typed) { hook }

      before { mock(recap).recap(hook) { 'recapped' } }

      it 'recaps a hook event on the input' do
        expect(sut.run([])).to eq('recapped')
      end
    end

    context 'with a cwd on the input' do
      let(:typed) { '{"cwd":"/fixture"}' }

      before { mock(recap).recap(typed) { 'recapped' } }

      it 'recaps the payload with a cwd' do
        expect(sut.run([])).to eq('recapped')
      end
    end

    context 'with the input class left out' do
      let(:sut) { described_class.new }
      let(:typed) { hook }

      before do
        mock(Dude::Bar::Input).new { input }
        mock(recap).recap(hook) { 'recapped' }
      end

      it 'reads the input from the input class' do
        expect(sut.run([])).to eq('recapped')
      end
    end

    context 'with a json that is no hook' do
      let(:typed) { '{"name":"x"}' }

      before { dont_allow(recap).recap }

      it 'aborts with the session refusal on a json that is no hook' do
        expect { sut.run([]) }.to raise_error(SystemExit, failed)
      end
    end

    context 'with text that is no json' do
      let(:typed) { 'todo' }

      before { dont_allow(recap).recap }

      it 'aborts with the session refusal on text that is no json' do
        expect { sut.run([]) }.to raise_error(SystemExit, failed)
      end
    end
  end
end
